import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:material_ui/material_ui.dart';

class SelectDialog<T> extends StatelessWidget {
  final T? value;
  final String title;
  final List<(T, String)> values;
  final Widget Function(BuildContext, int)? subtitleBuilder;
  final bool toggleable;

  const SelectDialog({
    super.key,
    this.value,
    required this.values,
    required this.title,
    this.subtitleBuilder,
    this.toggleable = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleMedium = TextTheme.of(context).titleMedium!;
    final colorScheme = Theme.of(context).colorScheme;
    final expressive = AppDesignConfig.isExpressive;
    return AlertDialog(
      clipBehavior: Clip.hardEdge,
      title: Text(uiTx(title)),
      constraints: subtitleBuilder != null
          ? const BoxConstraints.tightFor(width: 320)
          : null,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: Material(
        type: .transparency,
        child: SingleChildScrollView(
          child: RadioGroup<T>(
            onChanged: (v) => Navigator.of(context).pop(v ?? value),
            groupValue: value,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                values.length,
                (index) {
                  final item = values[index];
                  final isSelected = item.$1 == value;
                  final tile = RadioListTile<T>(
                    toggleable: toggleable,
                    dense: true,
                    selected: expressive && isSelected,
                    selectedTileColor: expressive
                        ? colorScheme.secondaryContainer.withValues(alpha: 0.45)
                        : null,
                    shape: expressive
                        ? const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                          )
                        : null,
                    value: item.$1,
                    title: Text(
                      item.$2,
                      style: titleMedium,
                    ),
                    subtitle: subtitleBuilder?.call(context, index),
                  );
                  return expressive
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: tile,
                        )
                      : tile;
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
