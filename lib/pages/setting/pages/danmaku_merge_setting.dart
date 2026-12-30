import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';

class DanmakuMergeSettingPage extends StatefulWidget {
  const DanmakuMergeSettingPage({super.key});

  @override
  State<DanmakuMergeSettingPage> createState() =>
      _DanmakuMergeSettingPageState();
}

class _DanmakuMergeSettingPageState extends State<DanmakuMergeSettingPage> {
  static const List<_MergePreset> _distancePresets = <_MergePreset>[
    _MergePreset(value: 0, label: '禁用'),
    _MergePreset(value: 3, label: '轻微 (≤3)'),
    _MergePreset(value: 5, label: '中等 (≤5)'),
    _MergePreset(value: 8, label: '强力 (≤8)'),
  ];

  static const List<_MergePreset> _cosinePresets = <_MergePreset>[
    _MergePreset(value: 101, label: '禁用'),
    _MergePreset(value: 60, label: '轻微 (60%)'),
    _MergePreset(value: 45, label: '中等 (45%)'),
    _MergePreset(value: 30, label: '强力 (30%)'),
  ];

  late bool _mergeDanmaku;
  late double _windowSeconds;
  late int _maxDistance;
  late int _maxCosine;
  late double _representativePercent;
  late bool _usePinyin;
  late bool _crossMode;
  late bool _skipSubtitle;
  late bool _skipAdvanced;
  late bool _skipBottom;
  late int _markPosition;
  late double _markThreshold;
  late bool _enlarge;
  late double _enlargeThreshold;
  late double _enlargeLogBase;

  @override
  void initState() {
    super.initState();
    _mergeDanmaku = Pref.mergeDanmaku;
    _windowSeconds = Pref.mergeDanmakuWindowSeconds.toDouble();
    _maxDistance = _normalizePresetValue(
      Pref.mergeDanmakuMaxDistance,
      _distancePresets,
    );
    _maxCosine = _normalizePresetValue(
      Pref.mergeDanmakuMaxCosine,
      _cosinePresets,
    );
    _representativePercent =
        Pref.mergeDanmakuRepresentativePercent.toDouble();
    _usePinyin = Pref.mergeDanmakuUsePinyin;
    _crossMode = Pref.mergeDanmakuCrossMode;
    _skipSubtitle = Pref.mergeDanmakuSkipSubtitle;
    _skipAdvanced = Pref.mergeDanmakuSkipAdvanced;
    _skipBottom = Pref.mergeDanmakuSkipBottom;
    _markPosition = Pref.mergeDanmakuMarkPosition;
    _markThreshold = Pref.mergeDanmakuMarkThreshold.toDouble();
    _enlarge = Pref.danmakuEnlarge;
    _enlargeThreshold = Pref.danmakuEnlargeThreshold.toDouble();
    _enlargeLogBase = Pref.danmakuEnlargeLogBase.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(uiTx('弹幕合并')),
        actions: [
          TextButton(
            onPressed: _reset,
            child: Text(uiTx('重置')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SwitchListTile(
            title: Text(uiTx('启用合并弹幕')),
            subtitle: Text(uiTx('在时间窗口内合并相似弹幕')),
            value: _mergeDanmaku,
            onChanged: (value) => _updateBool(
              () => _mergeDanmaku = value,
              SettingBoxKey.mergeDanmaku,
              value,
            ),
          ),
          _SectionTitle('基础设置', theme),
          ListTile(
            title: Text(uiTx('时间阈值')),
            subtitle: Text(uiTxP('合并时间差在 {0} 秒以内的相似弹幕', [_windowSeconds.round()])),
            trailing: Text(
              '${_windowSeconds.round()}s',
              style: TextStyle(color: theme.colorScheme.primary, fontSize: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: _windowSeconds,
              min: 5,
              max: 40,
              divisions: 35,
              label: '${_windowSeconds.round()}',
              onChanged: (value) => _updateDouble(
                () => _windowSeconds = value,
              ),
              onChangeEnd: (value) => _persist(
                SettingBoxKey.mergeDanmakuWindowSeconds,
                value.round(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(uiTx('时间窗越长，越容易合并跨场景刷屏弹幕，但计算量也会增加。'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          _SectionTitle('例外设置', theme),
          SwitchListTile(
            title: Text(uiTx('合并不同类型的弹幕')),
            subtitle: Text(uiTx('关闭后，底部/顶部/滚动弹幕不会互相合并')),
            value: _crossMode,
            onChanged: (value) => _updateBool(
              () => _crossMode = value,
              SettingBoxKey.mergeDanmakuCrossMode,
              value,
            ),
          ),
          SwitchListTile(
            title: Text(uiTx('跳过字幕弹幕')),
            value: _skipSubtitle,
            onChanged: (value) => _updateBool(
              () => _skipSubtitle = value,
              SettingBoxKey.mergeDanmakuSkipSubtitle,
              value,
            ),
          ),
          SwitchListTile(
            title: Text(uiTx('跳过高级弹幕')),
            value: _skipAdvanced,
            onChanged: (value) => _updateBool(
              () => _skipAdvanced = value,
              SettingBoxKey.mergeDanmakuSkipAdvanced,
              value,
            ),
          ),
          SwitchListTile(
            title: Text(uiTx('跳过底部弹幕')),
            value: _skipBottom,
            onChanged: (value) => _updateBool(
              () => _skipBottom = value,
              SettingBoxKey.mergeDanmakuSkipBottom,
              value,
            ),
          ),
          _SectionTitle('显示设置', theme),
          ListTile(
            title: Text(uiTx('数量标记位置')),
            subtitle: Text(
              uiTx(switch (_markPosition) {
                0 => '始终隐藏数量标记',
                2 => '显示在弹幕尾部',
                _ => '显示在弹幕开头',
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment<int>(
                    value: 0,
                    label: Text(
                      uiTx('隐藏'),
                      maxLines: Pref.videoTitleFull ? 2 : 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    label: Text(
                      uiTx('开头'),
                      maxLines: Pref.videoTitleFull ? 2 : 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment<int>(
                    value: 2,
                    label: Text(
                      uiTx('尾部'),
                      maxLines: Pref.videoTitleFull ? 2 : 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_markPosition},
                onSelectionChanged: (selection) {
                  final value = selection.first;
                  _updateInt(
                    () => _markPosition = value,
                    SettingBoxKey.mergeDanmakuMarkPosition,
                    value,
                  );
                },
              ),
            ),
          ),
          ListTile(
            title: Text(uiTx('数量标记门槛')),
            subtitle: Text(uiTxP('仅当数量大于 {0} 时显示标记', [_markThreshold.round()])),
            trailing: Text(
              '> ${_markThreshold.round()}',
              style: TextStyle(color: theme.colorScheme.primary, fontSize: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: _markThreshold,
              min: 1,
              max: 20,
              divisions: 19,
              label: '${_markThreshold.round()}',
              onChanged: (value) => _updateDouble(
                () => _markThreshold = value,
              ),
              onChangeEnd: (value) => _persist(
                SettingBoxKey.mergeDanmakuMarkThreshold,
                value.round(),
              ),
            ),
          ),
          SwitchListTile(
            title: Text(uiTx('字号随数量放大')),
            subtitle: Text(uiTx('重复弹幕越多字号越大，关闭后与普通弹幕字号一致')),
            value: _enlarge,
            onChanged: (value) => _updateBool(
              () => _enlarge = value,
              SettingBoxKey.danmakuEnlarge,
              value,
            ),
          ),
          if (_enlarge) ...[
            ListTile(
              title: Text(uiTx('字体放大门槛')),
              subtitle: Text(uiTxP('重复 {0} 条以上开始放大', [_enlargeThreshold.round()])),
              trailing: Text(
                '${_enlargeThreshold.round()}',
                style: TextStyle(color: theme.colorScheme.primary, fontSize: 16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Slider(
                value: _enlargeThreshold,
                min: 2,
                max: 20,
                divisions: 18,
                label: '${_enlargeThreshold.round()}',
                onChanged: (value) => _updateDouble(
                  () => _enlargeThreshold = value,
                ),
                onChangeEnd: (value) => _persist(
                  SettingBoxKey.danmakuEnlargeThreshold,
                  value.round(),
                ),
              ),
            ),
            ListTile(
              title: Text(uiTx('放大速度')),
              subtitle: Text(uiTxP('对数底数 {0}（越小放大越快）', [_enlargeLogBase.round()])),
              trailing: Text(
                '${_enlargeLogBase.round()}',
                style: TextStyle(color: theme.colorScheme.primary, fontSize: 16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Slider(
                value: _enlargeLogBase,
                min: 3,
                max: 10,
                divisions: 7,
                label: '${_enlargeLogBase.round()}',
                onChanged: (value) => _updateDouble(
                  () => _enlargeLogBase = value,
                ),
                onChangeEnd: (value) => _persist(
                  SettingBoxKey.danmakuEnlargeLogBase,
                  value.round(),
                ),
              ),
            ),
          ],
          _SectionTitle('高级选项', theme),
          ListTile(
            title: Text(uiTx('编辑距离合并阈值')),
            subtitle: Text(
              uiTx(
                _maxDistance == 0
                    ? '禁用字符频次差合并，仅保留其他相似度判定'
                    : '根据编辑距离判断不完全一致但内容接近的弹幕',
              ),
            ),
            trailing: _PresetDropdown(
              value: _maxDistance,
              presets: _distancePresets,
              onChanged: (value) => _updateInt(
                () => _maxDistance = value,
                SettingBoxKey.mergeDanmakuMaxDistance,
                value,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(uiTx('较高阈值能更积极地吞并错别字、少量漏字或重复字符弹幕。'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          ListTile(
            title: Text(uiTx('词频向量合并阈值')),
            subtitle: Text(
              uiTx(
                _maxCosine > 100
                    ? '禁用 2-Gram 词频向量相似判定'
                    : '根据 2-Gram 词频向量夹角判断内容类似的弹幕',
              ),
            ),
            trailing: _PresetDropdown(
              value: _maxCosine,
              presets: _cosinePresets,
              onChanged: (value) => _updateInt(
                () => _maxCosine = value,
                SettingBoxKey.mergeDanmakuMaxCosine,
                value,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(uiTx('阈值越低越容易命中，越高则越严格；禁用后只依赖前面的规则。'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          ListTile(
            title: Text(uiTx('代表性百分位')),
            subtitle: Text(uiTxP('合并后弹幕时间取该组前 {0}% 位置的代表弹幕', [_representativePercent.round()]),
            ),
            trailing: Text(
              '${_representativePercent.round()}%',
              style: TextStyle(color: theme.colorScheme.primary, fontSize: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: _representativePercent,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${_representativePercent.round()}',
              onChanged: (value) => _updateDouble(
                () => _representativePercent = value,
              ),
              onChangeEnd: (value) => _persist(
                SettingBoxKey.mergeDanmakuRepresentativePercent,
                value.round(),
              ),
            ),
          ),
          SwitchListTile(
            title: Text(uiTx('识别谐音弹幕')),
            subtitle: Text(uiTx('将文本转换为拼音后再进行一次相似匹配')),
            value: _usePinyin,
            onChanged: (value) => _updateBool(
              () => _usePinyin = value,
              SettingBoxKey.mergeDanmakuUsePinyin,
              value,
            ),
          ),
        ],
      ),
    );
  }

  void _updateBool(VoidCallback updateState, String key, bool value) {
    setState(updateState);
    _persist(key, value);
  }

  void _updateInt(VoidCallback updateState, String key, int value) {
    setState(updateState);
    _persist(key, value);
  }

  void _updateDouble(VoidCallback updateState) {
    setState(updateState);
  }

  void _persist(String key, dynamic value) {
    GStorage.setting.put(key, value);
  }

  void _reset() {
    final keys = <String>[
      SettingBoxKey.mergeDanmaku,
      SettingBoxKey.mergeDanmakuWindowSeconds,
      SettingBoxKey.mergeDanmakuMaxDistance,
      SettingBoxKey.mergeDanmakuMaxCosine,
      SettingBoxKey.mergeDanmakuRepresentativePercent,
      SettingBoxKey.mergeDanmakuUsePinyin,
      SettingBoxKey.mergeDanmakuCrossMode,
      SettingBoxKey.mergeDanmakuSkipSubtitle,
      SettingBoxKey.mergeDanmakuSkipAdvanced,
      SettingBoxKey.mergeDanmakuSkipBottom,
      SettingBoxKey.mergeDanmakuMarkPosition,
      SettingBoxKey.mergeDanmakuMarkThreshold,
      SettingBoxKey.danmakuEnlarge,
      SettingBoxKey.danmakuEnlargeThreshold,
      SettingBoxKey.danmakuEnlargeLogBase,
    ];
    for (final key in keys) {
      GStorage.setting.delete(key);
    }
    setState(() {
      _mergeDanmaku = Pref.mergeDanmaku;
      _windowSeconds = Pref.mergeDanmakuWindowSeconds.toDouble();
      _maxDistance = _normalizePresetValue(
        Pref.mergeDanmakuMaxDistance,
        _distancePresets,
      );
      _maxCosine = _normalizePresetValue(
        Pref.mergeDanmakuMaxCosine,
        _cosinePresets,
      );
      _representativePercent =
          Pref.mergeDanmakuRepresentativePercent.toDouble();
      _usePinyin = Pref.mergeDanmakuUsePinyin;
      _crossMode = Pref.mergeDanmakuCrossMode;
      _skipSubtitle = Pref.mergeDanmakuSkipSubtitle;
      _skipAdvanced = Pref.mergeDanmakuSkipAdvanced;
      _skipBottom = Pref.mergeDanmakuSkipBottom;
      _markPosition = Pref.mergeDanmakuMarkPosition;
      _markThreshold = Pref.mergeDanmakuMarkThreshold.toDouble();
      _enlarge = Pref.danmakuEnlarge;
      _enlargeThreshold = Pref.danmakuEnlargeThreshold.toDouble();
      _enlargeLogBase = Pref.danmakuEnlargeLogBase.toDouble();
    });
  }

  static int _normalizePresetValue(int value, List<_MergePreset> presets) {
    return presets.any((preset) => preset.value == value)
        ? value
        : presets.first.value;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, this.theme);

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        uiTx(text),
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PresetDropdown extends StatelessWidget {
  const _PresetDropdown({
    required this.value,
    required this.presets,
    required this.onChanged,
  });

  final int value;
  final List<_MergePreset> presets;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: value,
        items: presets
            .map(
              (preset) => DropdownMenuItem<int>(
                value: preset.value,
                child: Text(uiTx(preset.label)),
              ),
            )
            .toList(growable: false),
        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}

class _MergePreset {
  const _MergePreset({
    required this.value,
    required this._label,
  });

  final int value;

  /// 展示用原文。这些预设放在 `static const` 列表里、构造是 const，
  /// 没法在定义处调 uiTx，只能靠 getter 在读取时翻译。
  final String _label;

  String get label => uiTx(_label);
}
