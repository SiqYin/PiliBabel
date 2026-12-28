import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/custom_arc.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class ActionItem extends StatelessWidget {
  const ActionItem({
    super.key,
    required this.icon,
    this.selectIcon,
    this.onTap,
    this.onLongPress,
    this.text,
    this.selectStatus = false,
    required this.semanticsLabel,
    this.expand = true,
    this.animation,
    this.onStartTriple,
    this.onCancelTriple,
  }) : assert(!selectStatus || selectIcon != null),
       _isThumbsUp = onStartTriple != null;

  final Icon icon;
  final Icon? selectIcon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? text;
  final bool selectStatus;
  final String semanticsLabel;
  final bool expand;
  final Animation<double>? animation;
  final VoidCallback? onStartTriple;
  final void Function([bool])? onCancelTriple;
  final bool _isThumbsUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    late final primary = !expand && colorScheme.isLight
        ? colorScheme.inversePrimary
        : colorScheme.primary;
    final content = Obx(() {
      final isExpressive = AppDesignConfig.isExpressive;
      final level = AppDesignConfig.effectiveMotion(context);
      final iconWidget = Icon(
        key: ValueKey(selectStatus),
        selectStatus ? selectIcon!.icon! : icon.icon,
        size: 18,
        color: selectStatus ? primary : icon.color ?? colorScheme.outline,
        semanticLabel: semanticsLabel,
      );
      Widget child = isExpressive && level != AppMotionLevel.off
          ? AnimatedSwitcher(
              duration: AppMotion.duration(AppMotion.short, context),
              switchInCurve: AppMotion.curve(AppMotion.spring, context),
              switchOutCurve: AppMotion.curve(AppMotion.soft, context),
              transitionBuilder: (c, anim) => ScaleTransition(
                scale: anim,
                child: FadeTransition(opacity: anim, child: c),
              ),
              child: iconWidget,
            )
          : iconWidget;

      if (animation != null) {
        child = Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: animation!,
              builder: (context, child) =>
                  Arc(size: 28, color: primary, progress: -animation!.value),
            ),
            child,
          ],
        );
      } else {
        child = SizedBox.square(dimension: 28, child: child);
      }

      child = PressableScale(
        pressedScale: 0.90,
        enableHoverLift: false,
        child: Material(
          type: .transparency,
          child: InkWell(
            borderRadius: isExpressive
                ? const BorderRadius.all(Radius.circular(14))
                : const BorderRadius.all(Radius.circular(6)),
            onTap: _isThumbsUp ? null : onTap,
            onLongPress: _isThumbsUp ? null : onLongPress,
            onSecondaryTap: PlatformUtils.isMobile || _isThumbsUp
                ? null
                : onLongPress,
            onTapDown: _isThumbsUp ? (_) => onStartTriple!() : null,
            onTapUp: _isThumbsUp ? (_) => onCancelTriple!(true) : null,
            onTapCancel: _isThumbsUp ? onCancelTriple : null,
            child: expand
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [child, _buildText(theme, context, isExpressive)],
                  )
                : child,
          ),
        ),
      );
      return child;
    });
    return expand ? Expanded(child: content) : content;
  }

  static bool _isExpandedText() {
    try {
      return Pref.videoTitleFull;
    } catch (_) {
      return false;
    }
  }

  Widget _buildText(ThemeData theme, BuildContext context, bool isExpressive) {
    final hasText = text != null;
    final expanded = _isExpandedText();
    final child = Padding(
      key: hasText ? ValueKey(text!) : null,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        hasText ? text! : '-',
        maxLines: expanded ? 2 : 1,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: selectStatus
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
          fontSize: theme.textTheme.labelSmall!.fontSize,
          height: 1.15,
        ),
      ),
    );
    if (hasText) {
      return AnimatedSwitcher(
        duration: isExpressive
            ? AppMotion.duration(AppMotion.short, context)
            : const Duration(milliseconds: 300),
        switchInCurve: isExpressive
            ? AppMotion.curve(AppMotion.spring, context)
            : Curves.linear,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: child,
      );
    }
    return child;
  }
}
