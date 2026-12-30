import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/pages/setting/widgets/normal_item.dart';
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/switch_item.dart';
import 'package:PiliPlus/pages/setting/widgets/list_editor_dialog.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide PopupMenuItemSelected;

@immutable
sealed class SettingsModel {
  final String? subtitle;
  final Widget? leading;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  String? get title;
  Widget get widget;
  String get effectiveTitle;
  String? get effectiveSubtitle;

  const SettingsModel({
    this.subtitle,
    this.leading,
    this.contentPadding,
    this.titleStyle,
  });
}

class WidgetModel extends SettingsModel {
  const WidgetModel({
    required this.child,
    this.searchTitle = '',
    this.searchSubtitle,
  });

  final Widget child;
  final String searchTitle;
  final String? searchSubtitle;

  @override
  String? get title => null;

  @override
  String get effectiveTitle => searchTitle;

  @override
  String? get effectiveSubtitle => searchSubtitle;

  @override
  Widget get widget => child;
}

class SplitModel extends SettingsModel {
  const SplitModel({
    super.contentPadding,
    super.titleStyle,
    required this.normalModel,
    required this.switchModel,
  });

  @override
  String? get effectiveSubtitle => normalModel.effectiveSubtitle;

  @override
  String get effectiveTitle => normalModel.effectiveTitle;

  @override
  String? get title => normalModel.title;

  final NormalModel normalModel;

  final SwitchModel switchModel;

  @override
  Widget get widget => SetSwitchItem(
    title: effectiveTitle,
    subtitle: effectiveSubtitle,
    setKey: switchModel.setKey,
    defaultVal: switchModel.defaultVal,
    onChanged: switchModel.onChanged,
    needReboot: switchModel.needReboot,
    leading: normalModel.leading,
    onTap: switchModel.onTap,
    contentPadding: contentPadding,
    titleStyle: titleStyle,
    isSplit: true,
  );
}

class PopupModel<T extends EnumWithLabel> extends SettingsModel {
  const PopupModel({
    required this.title,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    required this.value,
    required this.items,
    required this.onSelected,
  });

  @override
  String? get effectiveSubtitle => null;

  @override
  String get effectiveTitle => title;

  @override
  final String title;

  final ValueGetter<T> value;
  final Iterable<T> items;
  final PopupMenuItemSelected<T> onSelected;

  @override
  Widget get widget => PopupListTile<T>(
    safeArea: false,
    leading: leading,
    title: Text(uiTx(title)),
    value: () {
      final v = value();
      return (v, v.label);
    },
    itemBuilder: (_) => enumItemBuilder(items),
    onSelected: onSelected,
  );
}

class NormalModel extends SettingsModel {
  @override
  final String? title;
  final ValueGetter<String>? getTitle;
  final ValueGetter<String>? getSubtitle;
  final Widget Function(ThemeData theme)? getTrailing;
  final void Function(BuildContext context, VoidCallback setState)? onTap;

  const NormalModel({
    super.subtitle,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    this.title,
    this.getTitle,
    this.getSubtitle,
    this.getTrailing,
    this.onTap,
  }) : assert(title != null || getTitle != null);

  const NormalModel.split({
    super.subtitle,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    this.title,
    this.getTitle,
    this.getSubtitle,
    this.getTrailing,
  }) : onTap = null,
       assert(title != null || getTitle != null);

  @override
  String get effectiveTitle => title ?? getTitle!();
  @override
  String? get effectiveSubtitle => subtitle ?? getSubtitle?.call();

  @override
  Widget get widget => NormalItem(
    title: title,
    getTitle: getTitle,
    subtitle: subtitle,
    getSubtitle: getSubtitle,
    leading: leading,
    getTrailing: getTrailing,
    onTap: onTap,
    contentPadding: contentPadding,
    titleStyle: titleStyle,
  );
}

class SwitchModel extends SettingsModel {
  @override
  final String? title;
  final String setKey;
  final bool defaultVal;
  final ValueChanged<bool>? onChanged;
  final bool needReboot;
  final void Function(BuildContext context)? onTap;

  const SwitchModel({
    super.subtitle,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    required String this.title,
    required this.setKey,
    this.defaultVal = false,
    this.onChanged,
    this.needReboot = false,
    this.onTap,
  });

  const SwitchModel.split({
    required this.setKey,
    this.defaultVal = false,
    this.needReboot = false,
    this.onChanged,
    this.onTap,
  }) : title = null;

  @override
  String get effectiveTitle => title!;
  @override
  String? get effectiveSubtitle => subtitle;

  @override
  Widget get widget => SetSwitchItem(
    title: title!,
    subtitle: subtitle,
    setKey: setKey,
    defaultVal: defaultVal,
    onChanged: onChanged,
    needReboot: needReboot,
    leading: leading,
    onTap: onTap,
    contentPadding: contentPadding,
    titleStyle: titleStyle,
  );
}

/// 使用 getListBanWordModel 替代了上游的 getBanWordModel
///
/// 列表项逐个编译为独立正则（见 `Pref.compileBanWord`），不再拼接成一条
/// pattern，避免 `\N` 反向引用、具名组与非法项在列表项之间相互影响。
SettingsModel getListBanWordModel({
  required String title,
  required String key,
  required ValueChanged<List<RegExp>> onChanged,
  String? banScope,

}) {
  String banWord = GStorage.setting.get(key, defaultValue: '');

  return NormalModel(
    leading: const Icon(Icons.filter_alt_outlined),
    title: title,
    getSubtitle: () {
      if (banWord.isEmpty) return "点击添加";
      final items = Pref.parseBanWordItems(banWord);
      final subtitle = items.isEmpty
          ? uiTx('点击添加')
          : uiTxP('{0} 个关键词', [items.length]);
      // banScope 来自上游，用于在副标题里标注过滤作用域
      if (banScope == null) return subtitle;
      return '${uiTx('作用域')}: $banScope\n$subtitle';

    },
    onTap: (context, setState) async {
      final result = await showExpressiveDialog<List<String>>(
        context: context,
        builder: (context) {
          return ListEditorDialog(
            title: title,
            initialItems: Pref.parseBanWordItems(banWord),
            hintText: uiTx('输入关键词或正则表达式'),

            itemLabel: '关键词',
            // 每项都是独立正则，非法项在编译时会被跳过，在源头拦下
            validator: (value) =>
                Pref.isBanWordPatternValid(value) ? null : '无效的正则表达式',
            // 已存的历史项不经过 validator，打开时逐项标记
            patternValidator: Pref.isBanWordPatternValid,
          );
        },
      );

      if (result != null) {
        banWord = result.join('\n');
        setState();
        onChanged(Pref.compileBanWord(banWord));
        SmartDialog.showToast(uiTx('已保存'));

        GStorage.setting.put(key, banWord);
      }
    },
  );
}

/// Creates a list-based UID filter model with user names using ListEditorDialog
///
/// 支持显示用户名的 UID 过滤模型
SettingsModel getListUidWithNameModel({
  required String title,
  required Map<int, String> Function() getUidsMap,
  required void Function(Map<int, String>) setUidsMap,
  required void Function() onUpdate,
  Widget? leading,
  String emptySubtitle = '点击添加',
  String Function(int count)? countSubtitleBuilder,
}) {
  return NormalModel(
    leading: leading ?? const Icon(Icons.person_off_outlined),
    title: title,
    getSubtitle: () {
      final uidsMap = getUidsMap();
      if (uidsMap.isEmpty) return emptySubtitle;
      return countSubtitleBuilder?.call(uidsMap.length) ??
          uiTxP('已屏蔽 {0} 个用户', [uidsMap.length]);
    },
    onTap: (context, setState) async {
      final uidsMap = getUidsMap();
      // 将 Map 转换为显示格式："用户名 (UID)"
      final items = uidsMap.entries.map((e) {
        return '${e.value} (${e.key})';
      }).toList();

      final result = await showExpressiveDialog<List<String>>(
        context: context,
        builder: (context) {
          return ListEditorDialog(
            title: title,
            initialItems: items,
            hintText: uiTx('输入用户UID'),
            searchHint: uiTx('筛选用户名或 UID'),
            itemLabel: 'UID',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            allowEdit: false,
            validator: (value) {
              if (value.isEmpty) return uiTx('请输入UID');
              final uid = int.tryParse(value);
              if (uid == null) return uiTx('UID必须是数字');
              if (uid <= 0) return uiTx('UID必须大于0');
              return null;
            },
          );
        },
      );

      if (result != null) {
        final newMap = <int, String>{};

        for (final item in result) {
          // 解析格式 "用户名 (UID)" 或纯数字 "UID"
          final match = RegExp(r'(.+?)\s*\((\d+)\)$').firstMatch(item);
          if (match != null) {
            // 格式: "用户名 (UID)"
            final name = match.group(1)?.trim() ?? '';
            final uid = int.tryParse(match.group(2) ?? '');
            if (uid != null && uid > 0) {
              newMap[uid] = name;
            }
          } else {
            // 纯数字格式：新添加的UID
            final uid = int.tryParse(item);
            if (uid != null && uid > 0) {
              newMap[uid] = 'UID:$uid'; // 默认名称
            }
          }
        }

        setUidsMap(newMap);
        onUpdate();
        setState();
        SmartDialog.showToast(uiTx('已保存'));
      }
    },
  );
}

/// Creates a list-based UID filter model using ListEditorDialog
///
/// 使用 getListUidModel 替代了上游的 getUidModel
SettingsModel getListUidModel({
  required String title,
  required Set<int> Function() getUids,
  required void Function(Set<int>) setUids,
  required void Function() onUpdate,
}) {
  return NormalModel(
    leading: const Icon(Icons.person_off_outlined),
    title: title,
    getSubtitle: () {
      final uids = getUids();
      if (uids.isEmpty) return uiTx('点击添加');
      return uiTxP('已屏蔽 {0} 个用户', [uids.length]);
    },
    onTap: (context, setState) async {
      final uids = getUids();
      final items = uids.map((e) => e.toString()).toList();

      final result = await showExpressiveDialog<List<String>>(
        context: context,
        builder: (context) {
          return ListEditorDialog(
            title: title,
            initialItems: items,
            hintText: uiTx('输入用户UID'),
            itemLabel: 'UID',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            allowEdit: false,
            validator: (value) {
              if (value.isEmpty) return uiTx('请输入UID');
              final uid = int.tryParse(value);
              if (uid == null) return uiTx('UID必须是数字');
              if (uid <= 0) return uiTx('UID必须大于0');
              return null;
            },
          );
        },
      );

      if (result != null) {
        final newUids = result
            .map(int.tryParse)
            .where((e) => e != null)
            .cast<int>()
            .toSet();
        setUids(newUids);
        onUpdate();
        setState();
        SmartDialog.showToast(uiTx('已保存'));
      }
    },
  );
}

SettingsModel getVideoFilterSelectModel({
  required String title,
  String? subtitle,
  String? suffix,
  required String key,
  required List<int> values,
  int defaultValue = 0,
  bool isFilter = true,
  ValueChanged<int>? onChanged,
  ValueGetter<int>? getValue,
  Future<void> Function(int)? saveValue,
  String Function(int)? valueLabelBuilder,
  String Function(int)? subtitleBuilder,
  String? Function(int)? customValueValidator,
}) {
  assert(!isFilter || onChanged != null);
  assert(
    (getValue == null) == (saveValue == null),
    'getValue 和 saveValue 必须成对提供',
  );
  final persistValue =
      saveValue ?? (int value) => GStorage.setting.put(key, value);
  int value =
      getValue?.call() ?? GStorage.setting.get(key, defaultValue: defaultValue);
  return NormalModel(
    title: '$title${isFilter ? uiTx('过滤') : ''}',
    leading: const Icon(Icons.timelapse_outlined),
    subtitle: subtitle,
    getSubtitle: subtitle == null
        ? () {
            if (subtitleBuilder != null) return subtitleBuilder(value);
            return isFilter
                ? uiTxP('过滤掉{0}小于「{1}{2}」的视频', [title, value, suffix ?? ''])
                : uiTxP('当前{0}:「{1}{2}」', [title, value, suffix ?? '']);
          }
        : null,
    onTap: (context, setState) async {
      var result = await showExpressiveDialog<int>(
        context: context,
        builder: (context) => SelectDialog<int>(
          title: isFilter
              ? uiTxP('选择{0}（0即不过滤）', [uiTx(title)])
              : uiTxP('选择{0}', [uiTx(title)]),
          value: value,
          values:
              (List<int>.of(values)
                    ..addIf(!values.contains(value), value)
                    ..sort())
                  .map(
                    (e) => (
                      e,
                      valueLabelBuilder?.call(e) ??
                          (suffix == null ? e.toString() : '$e $suffix'),
                    ),
                  )
                  .toList()
                ..add((-1, uiTx('自定义'))),
        ),
      );
      if (result != null) {
        if (result == -1 && context.mounted) {
          String valueStr = '';
          await showExpressiveDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(uiTxP('自定义{0}', [uiTx(title)])),
              content: TextField(
                autofocus: true,
                onChanged: (value) => valueStr = value,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(suffixText: suffix),
              ),
              actions: [
                TextButton(
                  onPressed: Get.back,
                  child: Text(uiTx('取消'),
                    style: TextStyle(color: ColorScheme.of(context).outline),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    try {
                      final parsed = int.tryParse(valueStr);
                      if (parsed == null) {
                        SmartDialog.showToast(uiTx('请输入有效的整数'));
                        return;
                      }
                      final error = customValueValidator?.call(parsed);
                      if (error != null) {
                        SmartDialog.showToast(error);
                        return;
                      }
                      result = parsed;
                      Get.back();
                    } catch (e) {
                      SmartDialog.showToast(e.toString());
                    }
                  },
                  child: Text(uiTx('确定')),
                ),
              ],
            ),
          );
        }
        final selected = result;
        if (selected != null && selected != -1) {
          try {
            await persistValue(selected);
          } catch (e) {
            SmartDialog.showToast(uiTxP('保存失败：{0}', [e]));
            return;
          }
          value = selected;
          onChanged?.call(value);
          if (context.mounted) setState();
        }
      }
    },
  );
}
