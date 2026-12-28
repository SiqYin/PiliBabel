import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MultiSelectDialog<T> extends StatefulWidget {
  final Iterable<T> initValues;
  final String title;
  final Map<T, String> values;

  const MultiSelectDialog({
    super.key,
    required this.initValues,
    required this.values,
    required this.title,
  });

  @override
  State<MultiSelectDialog<T>> createState() => _MultiSelectDialogState<T>();
}

class _MultiSelectDialogState<T> extends State<MultiSelectDialog<T>> {
  late Set<T> _tempValues;

  @override
  void initState() {
    super.initState();
    _tempValues = widget.initValues.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expressive = AppDesignConfig.isExpressive;
    return AlertDialog(
      clipBehavior: Clip.hardEdge,
      title: Text(uiTx(widget.title)),
      contentPadding: const EdgeInsets.only(top: 12),
      content: Material(
        type: .transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.values.entries.map((i) {
              return Builder(
                builder: (context) {
                  bool isChecked = _tempValues.contains(i.key);
                  final tile = CheckboxListTile(
                    dense: true,
                    selected: expressive && isChecked,
                    selectedTileColor: expressive
                        ? theme.colorScheme.secondaryContainer.withValues(
                            alpha: 0.45,
                          )
                        : null,
                    shape: expressive
                        ? const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                          )
                        : null,
                    value: isChecked,
                    title: Text(
                      i.value,
                      style: theme.textTheme.titleMedium!,
                    ),
                    onChanged: (value) {
                      isChecked
                          ? _tempValues.remove(i.key)
                          : _tempValues.add(i.key);
                      (context as Element).markNeedsBuild();
                    },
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
              );
            }).toList(),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        if (expressive)
          FilledButton(
            onPressed: () => Get.back(result: _tempValues),
            child: Text(uiTx('确定')),
          )
        else
          TextButton(
            onPressed: () => Get.back(result: _tempValues),
            child: Text(uiTx('确定')),
          ),
      ],
    );
  }
}
