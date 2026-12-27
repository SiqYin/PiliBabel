import 'dart:io';

import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/common/widgets/flutter/text_field/controller.dart';
import 'package:PiliPlus/common/widgets/flutter/text_field/text_field.dart';
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/pages/ai_chat/controller.dart';
import 'package:PiliPlus/pages/ai_chat/models.dart';
import 'package:PiliPlus/pages/ai_chat/timestamp_parser.dart';
import 'package:PiliPlus/pages/common/slide/common_slide_page.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/services/ai_chat/ai_chat_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_markdown_plus_latex/flutter_markdown_plus_latex.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart' hide TextField;

class AiChatPage extends CommonSlidePage {
  const AiChatPage({super.key, required this.heroTag});

  final String heroTag;

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage>
    with SingleTickerProviderStateMixin, CommonSlideMixin {
  late final AiChatController chatCtl;
  final _inputCtl = RichTextEditingController();
  final _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
  final _scrollCtl = ScrollController();
  final _ribbonScrollCtl = ScrollController();
  late List<AiPromptTemplate> _templates;
  int _selectedPromptIndex = 0;
  bool _isAtBottom = true;
  double _lastScrollOffset = 0;
  bool _scrollScheduled = false;
  bool _ribbonShowRightFade = false;
  int _lastLoadedPartCount = 0;

  /// 小屏设备（手表/小折叠屏）紧凑布局：仅压缩间距与控件密度，不缩放字号。
  bool get _isCompact => MediaQuery.sizeOf(context).height < 600;

  /// Desktop: Enter sends, Shift+Enter inserts newline.
  /// Mobile: consume Enter to prevent it from bubbling up to PlayerFocus
  /// (which would open the danmaku input panel).
  static KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.enter) {
      if (Platform.isAndroid || Platform.isIOS) {
        // On mobile, stop the KeyEvent from propagating to ancestor focus
        // handlers (e.g. PlayerFocus → send danmaku), but let the platform
        // IME process it as text input so the newline gets inserted.
        return KeyEventResult.skipRemainingHandlers;
      }
      if (!HardwareKeyboard.instance.isShiftPressed) {
        final state =
            node.context?.findAncestorStateOfType<_AiChatPageState>();
        if (state != null && !state.chatCtl.isAnalyzing.value) {
          state._sendCustomPrompt();
        }
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void initState() {
    super.initState();
    chatCtl = Get.find<AiChatController>(tag: widget.heroTag);
    _templates = AiChatService.getTemplates();
    _scrollCtl.addListener(_onScroll);
    _ribbonScrollCtl.addListener(_updateRibbonFadeMask);
    _lastLoadedPartCount = chatCtl.loadedParts.length;
  }

  @override
  void dispose() {
    _inputCtl.dispose();
    _focusNode.dispose();
    _scrollCtl
      ..removeListener(_onScroll)
      ..dispose();
    _ribbonScrollCtl
      ..removeListener(_updateRibbonFadeMask)
      ..dispose();
    super.dispose();
  }

  void _updateRibbonFadeMask() {
    if (!_ribbonScrollCtl.hasClients) return;
    final pos = _ribbonScrollCtl.position;
    final shouldShow =
        pos.maxScrollExtent > 2 && pos.pixels < pos.maxScrollExtent - 4;
    if (shouldShow != _ribbonShowRightFade && mounted) {
      setState(() => _ribbonShowRightFade = shouldShow);
    }
  }

  void _syncRibbonAfterUpdate(int loadedCount) {
    final grew = loadedCount > _lastLoadedPartCount;
    _lastLoadedPartCount = loadedCount;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_ribbonScrollCtl.hasClients) return;
      if (grew) {
        final maxExtent = _ribbonScrollCtl.position.maxScrollExtent;
        if (maxExtent > 0) {
          _ribbonScrollCtl.animateTo(
            maxExtent,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          );
        }
      }
      _updateRibbonFadeMask();
    });
  }

  void _onScroll() {
    if (!_scrollCtl.hasClients) return;
    final pos = _scrollCtl.position;
    final offset = pos.pixels;
    if (offset < _lastScrollOffset) {
      if (_isAtBottom) setState(() => _isAtBottom = false);
    } else if (offset > _lastScrollOffset) {
      if (!_isAtBottom && pos.maxScrollExtent - offset <= 100) {
        setState(() => _isAtBottom = true);
      }
    }
    _lastScrollOffset = offset;
  }

  void _scrollToBottom() {
    if (!_isAtBottom || !_scrollCtl.hasClients || _scrollScheduled) return;
    _scrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollScheduled = false;
      if (_scrollCtl.hasClients && _isAtBottom) {
        _scrollCtl.animateTo(
          _scrollCtl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendSelectedPrompt() {
    if (_templates.isEmpty) return;
    if (!chatCtl.isMultiPart && !chatCtl.hasSubtitles) {
      SmartDialog.showToast(uiTx('当前视频无字幕，请「载入上下文」后直接提问'));
      return;
    }
    if (_selectedPromptIndex >= 0 &&
        _selectedPromptIndex < _templates.length) {
      final t = _templates[_selectedPromptIndex];
      chatCtl.startAnalysis(t.prompt, templateName: t.name);
    }
  }

  void _sendCustomPrompt() {
    final text = _inputCtl.text.trim();
    if (text.isEmpty) return;
    _inputCtl.clear();
    chatCtl.sendFollowUp(text);
  }

  void _copyMessage(ChatMessage msg) {
    if (msg.content.isEmpty) return;
    Clipboard.setData(ClipboardData(text: msg.content));
    SmartDialog.showToast(uiTx('已复制到剪贴板'));
  }

  @override
  Widget buildPage(ThemeData theme) {
    _templates = AiChatService.getTemplates();
    final colorScheme = theme.colorScheme;
    return FocusScope(
      child: Material(
        color: colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Column(
          children: [
            // Drag handle
            GestureDetector(
              onTap: Get.back,
              child: SizedBox(
                height: _isCompact ? 24 : 35,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 3,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: const BorderRadius.all(Radius.circular(3)),
                    ),
                  ),
                ),
              ),
            ),

            // Title bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: colorScheme.primary,
                    size: _isCompact ? 18 : 22,
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => Text(
                      uiTx('AI 视频助手'),
                      style: (_isCompact
                              ? theme.textTheme.titleSmall
                              : theme.textTheme.titleMedium)
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const Spacer(),
                  Obx(() {
                    if (chatCtl.messages.isNotEmpty) {
                      return TextButton.icon(
                        onPressed: chatCtl.clearMessages,
                        style: _isCompact
                            ? TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              )
                            : null,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(uiTx('重置')),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),
            SizedBox(height: _isCompact ? 4 : 8),

            // Prompt selector + analyze button
            _buildPromptBar(theme),
            Obx(
              () => chatCtl.isMultiPart
                  ? _buildPartContextRibbon(theme)
                  : const SizedBox.shrink(),
            ),
            Divider(height: 1, color: colorScheme.outlineVariant),

            // Warning banner (auto-collapses after 4s)
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Obx(() {
                if (!chatCtl.subtitleWarning.value) {
                  return const SizedBox.shrink();
                }
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  color: colorScheme.errorContainer,
                  child: Text(
                    uiTx('提示：当前视频文本较长，AI 首次阅读需要几秒钟，请耐心等待'),
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                );
              }),
            ),

            // Content area (slideable)
            Expanded(
              child: enableSlide ? slideList(theme) : buildList(theme),
            ),

            // Input bar
            _buildInputBar(theme),
          ],
        ),
      ),
    );
  }

  @override
  Widget buildList(ThemeData theme) {
    return _buildContent(theme);
  }

  Widget _buildPromptBar(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: _isCompact ? 4 : 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: _templates.isEmpty
                ? Obx(
                    () => Text(
                      uiTx('暂无模板，请在设置中添加'),
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.outline,
                      ),
                    ),
                  )
                : _buildTemplateSelector(theme),
          ),
          const SizedBox(width: 12),
          Obx(() {
            final analyzing = chatCtl.isAnalyzing.value;
            final hasContext = chatCtl.hasVideoContext.value;
            final hasSubs = chatCtl.hasSubtitles;
            final multiPart = chatCtl.isMultiPart;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!multiPart && (!hasContext || !hasSubs))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      onPressed: (analyzing || hasContext)
                          ? null
                          : chatCtl.loadVideoContext,
                      icon: Icon(Icons.post_add, size: _isCompact ? 18 : 22),
                      tooltip: uiTx('载入上下文'),
                    ),
                  ),
                FilledButton.icon(
                  onPressed: analyzing ? null : _sendSelectedPrompt,
                  style: _isCompact
                      ? FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        )
                      : null,
                  icon: analyzing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow, size: 20),
                  label: Text(uiTx('分析')),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  /// MD3E 风格的模板选择下拉框：复用项目统一的 [StaticPopupMenuButton] 与
  /// [CustomPopupMenuItem]（16dp 菜单容器圆角、12dp 选中胶囊高亮与勾选图标）。
  Widget _buildTemplateSelector(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final selectedIndex = _selectedPromptIndex < _templates.length
        ? _selectedPromptIndex
        : 0;
    const radius = BorderRadius.all(Radius.circular(12));

    return LayoutBuilder(
      builder: (context, constraints) {
        final menuWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 220.0;
        return Obx(
          () => StaticPopupMenuButton<int>(
            initialValue: selectedIndex,
            borderRadius: radius,
            constraints: BoxConstraints(
              minWidth: menuWidth,
              maxWidth: menuWidth,
            ),
            itemBuilder: (context) => [
              for (var i = 0; i < _templates.length; i++)
                CustomPopupMenuItem<int>(
                  value: i,
                  height: 40,
                  selected: i == selectedIndex,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          uiTx(_templates[i].name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (i == selectedIndex) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
            onSelected: (value) {
              if (value != _selectedPromptIndex) {
                setState(() => _selectedPromptIndex = value);
              }
            },
            child: Ink(
              height: _isCompact ? 34 : 40,
              padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: radius,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      uiTx(_templates[selectedIndex].name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 方案 3（MD3E 精修版）：位于模板栏下方的独立分P上下文条。
  Widget _buildPartContextRibbon(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final loaded = chatCtl.loadedParts;
    final total = chatCtl.videoParts.length;
    final curCid = chatCtl.currentCid;
    final curPage = chatCtl.currentPartPage;
    final curLoaded = chatCtl.isCurrentPartLoaded;
    final requesting = chatCtl.isAnalyzing.value;
    final loadingPages = chatCtl.loadingPartPages;
    final isLoadingCur = loadingPages.contains(curPage);
    final isBatchLoading =
        loadingPages.isNotEmpty && !(loadingPages.length == 1 && isLoadingCur);
    final newlyAdded = chatCtl.newlyAddedPartPages;
    final isNarrow = MediaQuery.sizeOf(context).width < 375;

    _syncRibbonAfterUpdate(loaded.length);

    final loadedStrip = loaded.isEmpty
        ? Text(
            uiTx('尚未载入分P上下文'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colorScheme.outline),
          )
        : ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: _ribbonShowRightFade
                  ? const [Colors.black, Colors.black, Colors.transparent]
                  : const [Colors.black, Colors.black, Colors.black],
              stops: const [0.0, 0.84, 1.0],
            ).createShader(bounds),
            blendMode: BlendMode.dstIn,
            child: SingleChildScrollView(
              controller: _ribbonScrollCtl,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < loaded.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    _LoadedPartChip(
                      item: loaded[i],
                      isPlaying: loaded[i].cid == curCid,
                      animatePopIn: newlyAdded.contains(loaded[i].page),
                      onTap: () => SmartDialog.showToast(
                        loaded[i].hasSubtitle
                            ? uiTxP(
                                'P{0}《{1}》已在上下文中',
                                [loaded[i].page, loaded[i].title],
                              )
                            : uiTxP(
                                'P{0}《{1}》已在上下文中（无字幕）',
                                [loaded[i].page, loaded[i].title],
                              ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                ],
              ),
            ),
          );

    return Container(
      color: colorScheme.surfaceContainerLow,
      padding: EdgeInsets.fromLTRB(
        16,
        _isCompact ? 1 : 2,
        12,
        _isCompact ? 2 : 4,
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 36,
              child: Align(
                alignment: Alignment.centerLeft,
                child: loadedStrip,
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (!curLoaded) ...[
            InkWell(
              onTap: requesting ? null : chatCtl.loadCurrentPartContext,
              borderRadius: BorderRadius.circular(99),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: isLoadingCur
                        ? colorScheme.secondaryContainer
                        : colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(isLoadingCur ? 12 : 99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLoadingCur) ...[
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          uiTxP('载入 P{0}', [curPage]),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ] else ...[
                        Icon(
                          Icons.add_rounded,
                          size: 15,
                          color: colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          isNarrow ? 'P$curPage' : uiTxP('载入 P{0}', [curPage]),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          InkWell(
            onTap: requesting ? null : _showPartPickerSheet,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Container(
                height: 28,
                padding: const EdgeInsets.fromLTRB(9, 0, 5, 0),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isBatchLoading) ...[
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        uiTx('载入中'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ] else ...[
                      Text(
                        loaded.isEmpty
                            ? uiTx('选P')
                            : uiTxP('选P {0}/{1}', [loaded.length, total]),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPartPickerSheet() async {
    if (!chatCtl.isMultiPart || chatCtl.isAnalyzing.value) return;
    final parts = chatCtl.videoParts;
    if (parts.isEmpty) return;

    final selected = await showModalBottomSheet<List<Part>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PartPickerSheet(chatCtl: chatCtl),
    );
    if (selected != null && selected.isNotEmpty) {
      chatCtl.loadPartsContext(selected);
    }
  }

  Widget _buildContent(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Obx(() {
      final msgs = chatCtl.messages;

      // Empty state
      if (msgs.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 48,
                  color: colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  chatCtl.isMultiPart
                      ? uiTxP(
                          '当前播放 P{0}（共 {1} 个分P）\n点击「分析」自动载入当前P，或在上方分P栏批量勾选',
                          [chatCtl.currentPartPage, chatCtl.videoParts.length],
                        )
                      : chatCtl.hasVideoContext.value
                          ? uiTx('视频上下文已载入，请输入你的问题')
                          : chatCtl.hasSubtitles
                              ? uiTx('选择提示词后点击「分析」或「载入上下文」')
                              : uiTx('输入问题开始对话'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.outline, height: 1.5),
                ),
              ],
            ),
          ),
        );
      }

      _scrollToBottom();

      return ListView.builder(
        controller: _scrollCtl,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: msgs.length,
        itemBuilder: (context, index) {
          final msg = msgs[index];
          if (msg.isDivider) return _buildDivider(msg, theme);
          if (msg.role == 'user') {
            final displayText = msg.templateName != null
                ? '/${uiTx(msg.templateName!)}'
                : msg.content;
            return _buildUserMessage(displayText, theme);
          }
          return _buildAssistantMessage(msg, theme);
        },
      );
    });
  }

  Widget _buildDivider(ChatMessage msg, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _isCompact ? 8 : 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: colorScheme.outlineVariant)),
          Flexible(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                msg.dividerText ?? uiTx('已载入视频上下文'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.outline,
                ),
              ),
            ),
          ),
          Expanded(child: Divider(color: colorScheme.outlineVariant)),
        ],
      ),
    );
  }

  Widget _buildUserMessage(String content, ThemeData theme) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.sizeOf(context).width * (_isCompact ? 0.92 : 0.8),
        ),
        margin: EdgeInsets.symmetric(vertical: _isCompact ? 2 : 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }

  Widget _buildAssistantMessage(ChatMessage msg, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth:
                  MediaQuery.sizeOf(context).width * (_isCompact ? 0.95 : 0.85),
            ),
            margin: EdgeInsets.symmetric(vertical: _isCompact ? 2 : 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: msg.content.isEmpty && msg.isStreaming
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        uiTx('AI 正在思考...'),
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  )
                : Builder(
                    builder: (context) {
                      final tracker = chatCtl.isMultiPart
                          ? PartContextTracker(
                              maxPartPage: chatCtl.maxPartPage,
                              defaultPartPage: msg.defaultPartPage,
                            )
                          : null;
                      return SelectionArea(
                        child: MarkdownBody(
                          data: msg.content,
                          blockSyntaxes: [LatexBlockSyntax()],
                          inlineSyntaxes: [
                            LatexInlineSyntax(),
                            TimestampSyntax(tracker: tracker),
                            if (tracker != null)
                              PartContextObserverSyntax(tracker),
                          ],
                          builders: {
                            'latex': LatexElementBuilder(),
                            'timestamp': TimestampBuilder(
                              onTap: _seekToTimestamp,
                            ),
                          },
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(
                              inherit: false,
                              fontSize: 15,
                              height: 1.6,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            h1: TextStyle(
                              inherit: false,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.5,
                            ),
                            h2: TextStyle(
                              inherit: false,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.5,
                            ),
                            h3: TextStyle(
                              inherit: false,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.4,
                            ),
                            h4: TextStyle(
                              inherit: false,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.4,
                            ),
                            h5: TextStyle(
                              inherit: false,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.4,
                            ),
                            h6: TextStyle(
                              inherit: false,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.4,
                            ),
                            a: TextStyle(
                              color: colorScheme.primary,
                              inherit: false,
                            ),
                            blockquote: TextStyle(
                              inherit: false,
                              fontSize: 15,
                              height: 1.6,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            blockquoteDecoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: colorScheme.primary,
                                  width: 3,
                                ),
                              ),
                            ),
                            blockquotePadding: const EdgeInsets.only(left: 12),
                            code: TextStyle(
                              inherit: false,
                              fontSize: 13,
                              color: colorScheme.primary,
                              backgroundColor: colorScheme.surfaceContainerHigh,
                            ),
                            codeblockDecoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            codeblockPadding: const EdgeInsets.all(12),
                            listBullet: TextStyle(
                              inherit: false,
                              fontSize: 14,
                              color: colorScheme.primary,
                            ),
                            listIndent: 24,
                            blockSpacing: 8,
                            tableHead: TextStyle(
                              inherit: false,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                            tableBody: TextStyle(
                              inherit: false,
                              fontSize: 14,
                              height: 1.5,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            tableHeadAlign: TextAlign.center,
                            tableBorder: TableBorder.all(
                              color: colorScheme.outlineVariant,
                            ),
                            tableCellsPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            tableHeadCellsPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            tableHeadCellsDecoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHigh,
                            ),
                            tableCellsDecoration: const BoxDecoration(),
                            tablePadding: const EdgeInsets.only(bottom: 4),
                            checkbox: TextStyle(
                              inherit: false,
                              fontSize: 14,
                              color: colorScheme.primary,
                            ),
                            horizontalRuleDecoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: colorScheme.outlineVariant,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Copy button at bottom-right of bubble, after streaming ends
          if (!msg.isStreaming && msg.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Material(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
                elevation: 2,
                child: InkWell(
                  onTap: () => _copyMessage(msg),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.copy,
                      size: 16,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatSeekTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:'
          '${m.toString().padLeft(2, '0')}:'
          '${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _seekToTimestamp(int seconds, {int? partPage}) async {
    try {
      final videoCtl = Get.find<VideoDetailController>(tag: widget.heroTag);
      if (partPage != null && chatCtl.isMultiPart) {
        final targetPart = chatCtl.findPartByPage(partPage);
        if (targetPart == null) {
          SmartDialog.showToast(uiTxP('未找到 P{0}', [partPage]));
          return;
        }
        if (targetPart.cid != null && targetPart.cid != videoCtl.cid.value) {
          final partDuration = targetPart.duration;
          if (partDuration != null &&
              partDuration > 0 &&
              seconds > partDuration) {
            SmartDialog.showToast(uiTxP('时间戳超出 P{0} 时长', [partPage]));
            return;
          }
          final ugcIntroCtr = Get.find<UgcIntroController>(tag: widget.heroTag);
          final ok = await ugcIntroCtr.onChangeEpisode(
            targetPart,
            manual: true,
            seekTo: Duration(seconds: seconds),
          );
          if (ok) {
            SmartDialog.showToast(
              uiTxP('已切换至 P{0} 并跳转至 {1}', [
                partPage,
                _formatSeekTime(seconds),
              ]),
            );
          } else {
            SmartDialog.showToast(uiTx('切换分P失败'));
          }
          return;
        }
      }

      final duration = videoCtl.plPlayerController.duration.value;
      if (duration > 0 && seconds > duration) {
        SmartDialog.showToast(uiTx('时间戳超出视频时长'));
        return;
      }
      videoCtl.plPlayerController.seekTo(
        Duration(seconds: seconds),
        isSeek: false,
      );
    } catch (_) {
      SmartDialog.showToast(uiTx('跳转失败'));
    }
  }

  Widget _buildInputBar(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).viewPadding.bottom;
    final bottomPadding = bottomInset > 0
        ? bottomInset + 4.0
        : safeBottom + (_isCompact ? 8.0 : 16.0);
    return Container(
      padding: EdgeInsets.fromLTRB(16, _isCompact ? 4 : 8, 8, bottomPadding),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => RichTextField(
                controller: _inputCtl,
                focusNode: _focusNode,
                maxLines: 3,
                minLines: 1,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: uiTx('输入问题继续对话...'),
                  hintStyle: TextStyle(color: colorScheme.outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: _isCompact ? 6 : 10,
                  ),
                  isDense: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => IconButton.filled(
              // 3.8.13：请求中变成「停止」，可中断流式输出（上游 b2a74b385）。
              onPressed: chatCtl.isAnalyzing.value
                  ? chatCtl.cancelRequest
                  : _sendCustomPrompt,
              icon: Icon(
                chatCtl.isAnalyzing.value ? Icons.stop : Icons.send,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders timestamps as tappable colored text.
class TimestampBuilder extends MarkdownElementBuilder {
  TimestampBuilder({required this.onTap});

  final void Function(int seconds, {int? partPage}) onTap;

  @override
  Widget visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final seconds = int.tryParse(element.attributes['seconds'] ?? '') ?? 0;
    final partPage = int.tryParse(element.attributes['part'] ?? '');
    final text = element.textContent;
    final style = (parentStyle ?? const TextStyle()).copyWith(
      color: Theme.of(context).colorScheme.primary,
    );

    return GestureDetector(
      onTap: () => onTap(seconds, partPage: partPage),
      child: Text(text, style: style),
    );
  }
}

/// 上下文条内的已载入分P胶囊，支持新入队时的轻量弹性缩放动效。
class _LoadedPartChip extends StatelessWidget {
  const _LoadedPartChip({
    required this.item,
    required this.isPlaying,
    required this.animatePopIn,
    required this.onTap,
  });

  final LoadedPartContext item;
  final bool isPlaying;
  final bool animatePopIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final chip = Material(
      color: colorScheme.secondaryContainer,
      shape: StadiumBorder(
        side: isPlaying
            ? BorderSide(
                color: colorScheme.primary.withValues(alpha: 0.72),
                width: 1.2,
              )
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: SizedBox(
          height: 26,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_rounded,
                  size: 13,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 3),
                Text(
                  'P${item.page}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!animatePopIn) return chip;
    return TweenAnimationBuilder<double>(
      key: ValueKey('part_pop_${item.cid}'),
      tween: Tween(begin: 0.78, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(
        scale: value,
        child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
      ),
      child: chip,
    );
  }
}

/// 多P批量选择底部面板（限高 70%，只增不减）。
class _PartPickerSheet extends StatefulWidget {
  const _PartPickerSheet({required this.chatCtl});

  final AiChatController chatCtl;

  @override
  State<_PartPickerSheet> createState() => _PartPickerSheetState();
}

class _PartPickerSheetState extends State<_PartPickerSheet> {
  final Set<int> _selectedCids = <int>{};

  @override
  void initState() {
    super.initState();
    final cur = widget.chatCtl.currentPart;
    if (cur?.cid != null && !widget.chatCtl.isPartLoaded(cur!.cid)) {
      _selectedCids.add(cur.cid!);
    }
  }

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) return '';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:'
          '${m.toString().padLeft(2, '0')}:'
          '${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chatCtl = widget.chatCtl;
    final parts = chatCtl.videoParts;
    final curCid = chatCtl.currentCid;
    final loadedByCid = {
      for (final item in chatCtl.loadedParts) item.cid: item,
    };
    final unloadedParts = parts
        .where((p) => p.cid != null && !loadedByCid.containsKey(p.cid))
        .toList();
    final allUnloadedSelected = unloadedParts.isNotEmpty &&
        unloadedParts.every((p) => _selectedCids.contains(p.cid));
    final maxHeight = MediaQuery.sizeOf(context).height * 0.70;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Material(
        color: colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: Obx(
          () {
            UiTranslateService.to.revision.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              uiTx('选择要载入上下文的分P'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              uiTxP(
                                '已载入 {0}/{1} · 只增不减，清空请点「重置」',
                                [loadedByCid.length, parts.length],
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(uiTx('关闭')),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 14, 4),
                  child: Row(
                    children: [
                      Text(
                        unloadedParts.isEmpty
                            ? uiTx('全部分P均已载入')
                            : uiTxP('剩余 {0} 个分P可追加', [unloadedParts.length]),
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.outline,
                        ),
                      ),
                      const Spacer(),
                      if (unloadedParts.isNotEmpty)
                        Material(
                          color: colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(99),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () {
                              setState(() {
                                if (allUnloadedSelected) {
                                  _selectedCids.clear();
                                } else {
                                  _selectedCids.addAll(
                                    unloadedParts.map((p) => p.cid!),
                                  );
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              child: Text(
                                allUnloadedSelected
                                    ? uiTx('取消全选')
                                    : uiTx('全选未载入'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                    itemCount: parts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final part = parts[index];
                      final cid = part.cid;
                      final page = chatCtl.partPageOf(part, index);
                      final loadedCtx = cid != null ? loadedByCid[cid] : null;
                      final isLoaded = loadedCtx != null;
                      final isSelected =
                          cid != null && _selectedCids.contains(cid);
                      final isPlaying = cid != null && cid == curCid;
                      final title = (part.part?.trim().isNotEmpty ?? false)
                          ? part.part!.trim()
                          : uiTxP('第{0}分P', [page]);
                      final dur = _formatDuration(part.duration);

                      return Material(
                        color: isLoaded
                            ? colorScheme.surfaceContainerLow
                            : isSelected
                                ? colorScheme.primaryContainer
                                    .withValues(alpha: 0.45)
                                : colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isLoaded
                                ? Colors.transparent
                                : isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: (isLoaded || cid == null)
                              ? null
                              : () {
                                  setState(() {
                                    if (!_selectedCids.remove(cid)) {
                                      _selectedCids.add(cid);
                                    }
                                  });
                                },
                          child: Opacity(
                            opacity: isLoaded ? 0.62 : 1.0,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: isLoaded
                                          ? colorScheme.outline
                                          : isSelected
                                              ? colorScheme.primary
                                              : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isLoaded
                                            ? colorScheme.outline
                                            : isSelected
                                                ? colorScheme.primary
                                                : colorScheme.outline,
                                        width: 1.6,
                                      ),
                                    ),
                                    child: (isLoaded || isSelected)
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: isLoaded
                                                ? colorScheme.surface
                                                : colorScheme.onPrimary,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'P$page · $title',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            if (dur.isNotEmpty)
                                              Text(
                                                dur,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: colorScheme.outline,
                                                ),
                                              ),
                                            if (isPlaying)
                                              _PartMiniTag(
                                                label: uiTx('正在播放'),
                                                bg: colorScheme.primaryContainer,
                                                fg: colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                            if (isLoaded)
                                              _PartMiniTag(
                                                label: uiTx('已载入'),
                                                bg: colorScheme
                                                    .surfaceContainerHighest,
                                                fg: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            if (isLoaded &&
                                                !loadedCtx.hasSubtitle)
                                              _PartMiniTag(
                                                label: uiTx('无字幕'),
                                                bg: colorScheme.errorContainer,
                                                fg: colorScheme
                                                    .onErrorContainer,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 14, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedCids.isEmpty
                                ? uiTx('勾选未载入的分P以批量追加')
                                : _selectedCids.length >= 3
                                    ? uiTxP(
                                        '已勾选 {0} 个分P（文本可能较长）',
                                        [_selectedCids.length],
                                      )
                                    : uiTxP(
                                        '已勾选 {0} 个分P',
                                        [_selectedCids.length],
                                      ),
                            style: TextStyle(
                              fontSize: 12,
                              color: _selectedCids.length >= 3
                                  ? colorScheme.primary
                                  : colorScheme.outline,
                              fontWeight: _selectedCids.length >= 3
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: _selectedCids.isEmpty
                              ? null
                              : () {
                                  final chosen = parts
                                      .where(
                                        (p) =>
                                            p.cid != null &&
                                            _selectedCids.contains(p.cid),
                                      )
                                      .toList();
                                  Navigator.of(context).pop(chosen);
                                },
                          child: Text(
                            _selectedCids.isEmpty
                                ? uiTx('载入已选')
                                : uiTxP('载入已选 ({0})', [_selectedCids.length]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PartMiniTag extends StatelessWidget {
  const _PartMiniTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
