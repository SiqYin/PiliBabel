import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required Widget title,
  Widget? content,
  // @Deprecated('use `bool result = await showConfirmDialog()` instead')
  VoidCallback? onConfirm,
}) async {
  return await showExpressiveDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: title,
          content: content,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(uiTx('取消'),
                style: TextStyle(color: ColorScheme.of(dialogContext).outline),
              ),
            ),
            if (AppDesignConfig.isExpressive)
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                  onConfirm?.call();
                },
                child: Text(uiTx('确认')),
              )
            else
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                  onConfirm?.call();
                },
                child: Text(uiTx('确认')),
              ),
          ],
        ),
      ) ??
      false;
}

Widget _statusItem({
  required bool enabled,
  required String text,
  required VoidCallback onTap,
}) {
  return ListTile(
    dense: true,
    enabled: enabled,
    title: Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Text(uiTxP('标记为 {0}', [text]),
        style: const TextStyle(fontSize: 14),
      ),
    ),
    trailing: !enabled ? const Icon(size: 22, Icons.check) : null,
    onTap: onTap,
  );
}

void showPgcFollowDialog({
  required BuildContext context,
  required String type,
  required int followStatus,
  required ValueChanged<int> onUpdateStatus,
}) {
  showExpressiveDialog(
    context: context,
    builder: (context) => SimpleDialog(
      clipBehavior: Clip.hardEdge,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        ...[
          (followStatus: 3, title: uiTx('看过')),
          (followStatus: 2, title: uiTx('在看')),
          (followStatus: 1, title: uiTx('想看')),
        ].map(
          (item) => _statusItem(
            enabled: followStatus != item.followStatus,
            text: item.title,
            onTap: () {
              Get.back();
              onUpdateStatus(item.followStatus);
            },
          ),
        ),
        ListTile(
          dense: true,
          title: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(uiTxP('取消{0}', [uiTx(type)]),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          onTap: () {
            Get.back();
            onUpdateStatus(-1);
          },
        ),
      ],
    ),
  );
}
