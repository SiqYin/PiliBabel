import 'package:PiliPlus/models_new/live/live_config_plugs/data.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/pages/fans_medal/controller.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/design/design.dart';

mixin MedalSettingMixin<T extends StatefulWidget> on State<T> {
  FansMedalController get medalController;
  ThemeData? get pageTheme => null;

  Future<void> showMedalSettingDialog() async {
    if (medalController.config == null) {
      final res = await medalController.getConfigPlus();
      if (!res || !mounted) return;
    }
    final config = medalController.config!;
    showExpressiveDialog(
      context: context,
      builder: (context) {
        void onChanged(String key, bool value) => medalController
            .setConfigPlus(key: key, status: !value)
            .then((success) {
              if (success && context.mounted) {
                (context as Element).markNeedsBuild();
              }
            });

        final child = SimpleDialog(
          clipBehavior: .hardEdge,
          title: Text(uiTx('展示设置')),
          children: [
            SwitchListTile(
              dense: true,
              controlAffinity: .trailing,
              title: Text(
                uiTx('个人空间公开显示佩戴的粉丝勋章'),
                style: const TextStyle(fontSize: 14),
              ),
              value: !config.closeSpaceMedal,
              onChanged: (value) =>
                  onChanged(ConfigPlusData.kCloseSpaceMedalKey, value),
            ),
            SwitchListTile(
              dense: true,
              controlAffinity: .trailing,
              title: Text(
                uiTx('勋章墙公开显示所有的粉丝勋章'),
                style: const TextStyle(fontSize: 14),
              ),
              subtitle: Text(uiTx('关闭后，勋章墙仅显示佩戴中的勋章')),
              value: !config.closeSpaceMedal && !config.onlyShowWearing,
              onChanged: (value) => !config.closeSpaceMedal
                  ? onChanged(ConfigPlusData.kOnlyShowWearingKey, value)
                  : SmartDialog.showToast(uiTx('需先开启"个人空间公开显示佩戴的粉丝勋章"')),
            ),
          ],
        );
        final theme = pageTheme;
                if (theme != null) {
          return Theme(data: theme, child: child);
        }
        return child;
      },
    );
  }
}
