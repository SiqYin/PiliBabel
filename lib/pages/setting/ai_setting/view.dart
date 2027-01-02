import 'package:PiliPlus/pages/setting/ai_setting/controller.dart';
import 'package:PiliPlus/pages/setting/widgets/searchable_picker.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:PiliPlus/common/design/design.dart';

class AiSettingPage extends StatelessWidget {
  const AiSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AiSettingController>()
        ? Get.find<AiSettingController>()
        : Get.put(AiSettingController());
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(uiTx('AI 视频总结设置'))),
      body: Obx(() {
        UiTranslateService.to.revision.value;
        return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // 总开关
          Obx(() => SwitchListTile(
                title: Text(uiTx('启用 AI 视频总结')),
                subtitle: Text(
                  uiTx('默认内置 B 站官方免费总结；配置下方自定义接口后可解锁深度问答与多P分析'),
                ),
                value: controller.enableAiChat.value,
                onChanged: (value) {
                  controller.enableAiChat.value = value;
                  Pref.enableAiChat = value;
                },
              )),
          const SizedBox(height: 8),

          // 当前接口状态卡片
          Obx(() {
            final customReady =
                controller.apiUrl.value.trim().isNotEmpty &&
                controller.model.value.trim().isNotEmpty;
            return Card(
              color: colorScheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.bolt_rounded,
                        size: 20,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            uiTx('默认接口：B 站官方免费 AI 总结（登录即用，免配置）'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            customReady
                                ? uiTx('自定义接口：已就绪，可在视频 AI 面板中一键切换深度对话')
                                : uiTx(
                                    '自定义接口：未配置（可选，配置后解锁多轮追问、自定义模板与多P分析）',
                                  ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),

          // API 配置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(uiTx('API 配置'), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.apiUrlCtl,
                    decoration: InputDecoration(
                      labelText: uiTx('接口地址'),
                      hintText: 'https://api.example.com/v1',
                      helperText: uiTx(
                          '填到版本路径为止，将自动补全 /models、/chat/completions；'
                          '如 OpenAI …/v1、Gemini …/v1beta、火山方舟 …/api/v3'),
                      helperMaxLines: 3,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.link),
                    ),
                    onChanged: controller.saveApiUrl,
                  ),
                  const SizedBox(height: 12),
                  _ApiKeyField(controller: controller),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 模型选择
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(uiTx('模型选择'), style: theme.textTheme.titleMedium),
                      const Spacer(),
                      Obx(
                        () => controller.isLoadingModels.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : IconButton.filled(
                                icon: const Icon(Icons.refresh),
                                tooltip: uiTx('拉取模型列表'),
                                onPressed: controller.fetchModels,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    if (controller.modelList.isNotEmpty) {
                      final selectedModel = controller.model.value;
                      const radius = BorderRadius.vertical(
                        top: Radius.circular(4),
                      );
                      return Material(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: radius,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () async {
                            final selected = await showSearchablePicker<String>(
                              context: context,
                              title: uiTx('选择模型'),
                              items: [
                                for (final item in controller.modelList)
                                  SearchablePickerItem(
                                    value: item,
                                    label: item,
                                  ),
                              ],
                              selectedValue:
                                  selectedModel.isEmpty ? null : selectedModel,
                              searchHint: uiTx('搜索模型（支持空格分词）'),
                              emptyText: uiTx('未找到匹配的模型'),
                              customValueParser: (query) => query,
                              customValueLabelBuilder: (query) =>
                                  uiTxP('使用自定义模型：{0}', [query]),
                            );
                            if (selected != null) {
                              controller.saveModel(selected);
                            }
                          },
                          child: SizedBox(
                            height: 56,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.smart_toy,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      selectedModel.isEmpty
                                          ? uiTx('请选择模型')
                                          : selectedModel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodyLarge?.copyWith(
                                        color: selectedModel.isEmpty
                                            ? colorScheme.onSurfaceVariant
                                            : colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return TextField(
                      controller: controller.modelCtl,
                      decoration: InputDecoration(
                        labelText: uiTx('模型名称'),
                        hintText: 'gpt-5.4',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.smart_toy),
                      ),
                      onChanged: controller.saveModel,
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 模板管理
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(uiTx('提示词模板'), style: theme.textTheme.titleMedium),
                      const Spacer(),
                      TextButton.icon(
                        icon: const Icon(Icons.restore, size: 18),
                        label: Text(uiTx('恢复默认')),
                        onPressed: () => _confirmRestoreDefaults(
                          context,
                          controller,
                        ),
                      ),
                      const SizedBox(width: 4),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(uiTx('添加')),
                        onPressed: () =>
                            _showTemplateDialog(context, controller),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    if (controller.templates.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            uiTx('暂无模板，点击上方添加'),
                            style: TextStyle(color: colorScheme.outline),
                          ),
                        ),
                      );
                    }
                    return ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.templates.length,
                      onReorderItem: controller.reorderTemplate,
                      itemBuilder: (context, index) {
                        final t = controller.templates[index];
                        return Card(
                          key: ValueKey('${t.name}_$index'),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        uiTx(t.name),
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        t.prompt,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colorScheme.outline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  iconSize: 20,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _showTemplateDialog(
                                    context,
                                    controller,
                                    index: index,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: colorScheme.error,
                                  ),
                                  iconSize: 20,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      controller.deleteTemplate(index),
                                ),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Icon(
                                      Icons.drag_handle,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Info card
          Card(
            color: colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: colorScheme.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        uiTx('使用说明'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    uiTx(
                      '• 支持 OpenAI 兼容的 API 接口\n'
                      '• 在视频详情页点击 AI 按钮使用\n'
                      '• 点击「分析」自动载入视频上下文，也可手动载入后自由提问\n'
                      '• 无字幕时仍可使用通用问答\n'
                      '• 支持 Markdown 和 LaTeX，时间戳可点击跳转\n'
                      '• 内置模板名称（概貌总结、详细分析）的内容会被版本更新覆盖\n'
                      '• 自定义模板请使用不同名称，避免与内置模板重名',
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
        );
      }),
    );
  }

  void _confirmRestoreDefaults(
    BuildContext context,
    AiSettingController controller,
  ) {
    showExpressiveDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(uiTx('恢复默认模板')),
        content: Text(uiTx('将清除所有自定义模板，恢复为内置默认模板。确定继续？')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(uiTx('取消'),
              style: TextStyle(color: ColorScheme.of(context).outline),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.restoreDefaults();
              Navigator.pop(context);
            },
            child: Text(uiTx('确定')),
          ),
        ],
      ),
    );
  }

  void _showTemplateDialog(
    BuildContext context,
    AiSettingController controller, {
    int? index,
  }) {
    final isEdit = index != null;
    final existing = isEdit ? controller.templates[index] : null;
    final nameCtl = TextEditingController(text: existing?.name ?? '');
    final promptCtl = TextEditingController(text: existing?.prompt ?? '');

    showExpressiveDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? uiTx('编辑模板') : uiTx('添加模板')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtl,
              decoration: InputDecoration(
                labelText: uiTx('模板名称'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: promptCtl,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: uiTx('提示词内容'),
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(uiTx('取消'),
              style: TextStyle(color: ColorScheme.of(context).outline),
            ),
          ),
          TextButton(
            onPressed: () {
              final name = nameCtl.text.trim();
              final prompt = promptCtl.text.trim();
              if (name.isEmpty || prompt.isEmpty) return;
              if (isEdit) {
                controller.updateTemplate(index, name, prompt);
              } else {
                controller.addTemplate(name, prompt);
              }
              Navigator.pop(context);
            },
            child: Text(uiTx('确定')),
          ),
        ],
      ),
    );
  }
}

class _ApiKeyField extends StatefulWidget {
  const _ApiKeyField({required this.controller});
  final AiSettingController controller;

  @override
  State<_ApiKeyField> createState() => _ApiKeyFieldState();
}

class _ApiKeyFieldState extends State<_ApiKeyField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller.apiKeyCtl,
      decoration: InputDecoration(
        labelText: 'API Key',
        hintText: 'sk-...',
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.key),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: widget.controller.saveApiKey,
    );
  }
}
