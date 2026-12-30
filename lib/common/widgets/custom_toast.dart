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
    final bottomMargin = MediaQuery.viewPaddingOf(context).bottom + 30;
    if (expressive) {
      final useBlur = AppDesignConfig.useBlur(context);
      return GlassSurface(
        tier: GlassTier.elevated,
        margin: EdgeInsets.only(bottom: bottomMargin),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        borderRadius: AppShapes.pillBorderRadius,
        overrideColor: colorScheme.primaryContainer.withValues(
          alpha: useBlur
              ? (toastOpacity * 0.44).clamp(0.28, 0.52)
              : (toastOpacity * 0.90).clamp(0.45, 0.96),
        ),
        showShadow: true,
        child: Text(
          msg,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      );
    }
    return Container(
      margin: .only(bottom: bottomMargin),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: toastOpacity),
        borderRadius: const .all(.circular(20)),
      ),
      child: Text(
        msg,
        style: TextStyle(
          fontSize: 13,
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
    final content = Column(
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
    );
    if (expressive) {
      return GlassSurface(
        tier: GlassTier.elevated,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        showShadow: true,
        child: content,
      );
    }
    return Container(
      padding: const .symmetric(horizontal: 30, vertical: 20),
      decoration: BoxDecoration(
        color: theme.dialogTheme.backgroundColor,
        borderRadius: const .all(.circular(15)),
      ),
      child: content,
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
    final content = Column(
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
    );
    if (expressive) {
      return GlassSurface(
        tier: GlassTier.elevated,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        showShadow: true,
        child: content,
      );
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: const .all(.circular(8)),
        color: theme.dialogTheme.backgroundColor,
      ),
      padding: const .symmetric(horizontal: 20, vertical: 10),
      child: content,
    );
  }
}
