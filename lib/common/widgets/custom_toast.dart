import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';

class CustomToast extends StatelessWidget {
  const CustomToast(this.msg, {super.key});

  final String msg;

  static double toastOpacity = Pref.defaultToastOp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final expressive = AppDesignConfig.isExpressive;
    return Container(
      margin: .only(
        bottom: MediaQuery.viewPaddingOf(context).bottom + 30,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: expressive ? 20 : 17,
        vertical: expressive ? 11 : 10,
      ),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: toastOpacity),
        borderRadius: expressive
            ? AppShapes.pillBorderRadius
            : const .all(.circular(20)),
        border: expressive
            ? Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.25),
              )
            : null,
        boxShadow: expressive
            ? [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Text(
        msg,
        style: TextStyle(
          fontSize: 13,
          fontWeight: expressive ? FontWeight.w500 : null,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget(this.msg, {super.key});

  ///loading msg
  final String msg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    final expressive = AppDesignConfig.isExpressive;
    return Container(
      padding: const .symmetric(horizontal: 30, vertical: 20),
      decoration: BoxDecoration(
        color: theme.dialogTheme.backgroundColor,
        borderRadius: .all(.circular(expressive ? 24 : 15)),
        border: expressive
            ? Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.25),
              )
            : null,
      ),
      child: Column(
        spacing: 20,
        mainAxisSize: .min,
        children: [
          //loading animation
          CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation(onSurfaceVariant),
          ),
          //msg
          Text(msg, style: TextStyle(color: onSurfaceVariant)),
        ],
      ),
    );
  }
}

class NotifyWarning extends StatelessWidget {
  const NotifyWarning(this.msg, {super.key});

  final String msg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    final expressive = AppDesignConfig.isExpressive;
    return Container(
      decoration: BoxDecoration(
        borderRadius: .all(.circular(expressive ? 20 : 8)),
        color: theme.dialogTheme.backgroundColor,
        border: expressive
            ? Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.25),
              )
            : null,
      ),
      padding: const .symmetric(horizontal: 20, vertical: 10),
      child: Column(
        spacing: 5,
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 22,
            color: onSurfaceVariant,
          ),
          Text(msg, style: TextStyle(color: onSurfaceVariant)),
        ],
      ),
    );
  }
}
