import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/model_result.dart';
import 'package:PiliPlus/pages/common/slide/common_slide_page.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class AiConclusionPanel extends CommonSlidePage {
  final AiConclusionResult item;

  const AiConclusionPanel({
    super.key,
    required this.item,
  });

  @override
  State<AiConclusionPanel> createState() => _AiDetailState();

  static String formatPlainText(AiConclusionResult res) {
    final buf = StringBuffer();
    if (res.summary?.isNotEmpty == true) {
      buf.writeln(uiTx(res.summary!));
    }
    final outline = res.outline;
    if (outline != null && outline.isNotEmpty) {
      for (final section in outline) {
        if (buf.isNotEmpty) buf.writeln();
        if (section.title?.isNotEmpty == true) {
          buf.writeln(uiTx(section.title!));
        }
        final parts = section.partOutline;
        if (parts != null) {
          for (final part in parts) {
            final ts = DurationUtils.formatDuration(part.timestamp);
            final content = part.content != null ? uiTx(part.content!) : '';
            buf.writeln('$ts $content'.trim());
          }
        }
      }
    }
    return buf.toString().trim();
  }

  static Widget buildContent(
    BuildContext context,
    ThemeData theme,
    AiConclusionResult res, {
    Key? key,
    bool tap = true,
    String? heroTag,
    ValueChanged<Duration>? onSeek,
    EdgeInsetsGeometry? bottomPadding,
  }) {
    final outline = res.outline;
    final hasOutline = outline != null && outline.isNotEmpty;
    Widget wrapTx(Widget Function() builder) {
      if (Get.isRegistered<UiTranslateService>()) {
        return Obx(() {
          UiTranslateService.to.revision.value;
          return builder();
        });
      }
      return builder();
    }

    void handleSeek(int seconds) {
      final target = Duration(seconds: seconds);
      if (onSeek != null) {
        onSeek(target);
        return;
      }
      try {
        final resolvedTag =
            heroTag ??
            (Get.arguments is Map ? Get.arguments['heroTag'] as String? : null);
        Get.find<VideoDetailController>(
          tag: resolvedTag,
        ).plPlayerController.seekTo(target, isSeek: false);
      } catch (_) {}
    }

    final resolvedPadding =
        bottomPadding ??
        EdgeInsets.only(
          left: 14,
          right: 14,
          bottom: !tap ? 0 : MediaQuery.viewPaddingOf(context).bottom + 100,
        );

    return SelectionArea(
      child: CustomScrollView(
        key: key,
        shrinkWrap: !tap,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (res.summary?.isNotEmpty == true) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: wrapTx(
                  () => Text(
                    uiTx(res.summary!),
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                ),
              ),
            ),
            if (hasOutline)
              SliverToBoxAdapter(
                child: Divider(
                  height: 20,
                  color: theme.dividerColor.withValues(alpha: 0.1),
                  thickness: 6,
                ),
              ),
          ],
          if (hasOutline)
            SliverPadding(
              padding: resolvedPadding,
              sliver: SliverList.builder(
                itemCount: outline.length,
                itemBuilder: (context, index) {
                  final item = outline[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (index != 0) const SizedBox(height: 10),
                      if (item.title?.isNotEmpty == true)
                        wrapTx(
                          () => Text(
                            uiTx(item.title!),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: Theme.of(context).bold,
                              height: 1.5,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      ...?item.partOutline?.map(
                        (part) => Wrap(
                          children: [
                            wrapTx(
                              () => Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.colorScheme.onSurface,
                                    height: 1.5,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: DurationUtils.formatDuration(
                                        part.timestamp,
                                      ),
                                      style: tap
                                          ? TextStyle(
                                              color: theme.colorScheme.primary,
                                            )
                                          : null,
                                      recognizer: tap && part.timestamp != null
                                          ? (NoDeadlineTapGestureRecognizer()
                                              ..onTap = () =>
                                                  handleSeek(part.timestamp!))
                                          : null,
                                    ),
                                    const TextSpan(text: ' '),
                                    TextSpan(
                                      text: part.content != null
                                          ? uiTx(part.content!)
                                          : '',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _AiDetailState extends State<AiConclusionPanel>
    with SingleTickerProviderStateMixin, CommonSlideMixin {
  @override
  Widget buildPage(ThemeData theme) {
    return Material(
      color: theme.colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: Column(
        children: [
          GestureDetector(
            onTap: Get.back,
            child: SizedBox(
              height: 35,
              child: Center(
                child: Container(
                  width: 32,
                  height: 3,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: const BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: enableSlide ? slideList(theme) : buildList(theme),
          ),
        ],
      ),
    );
  }

  late Key _key;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = PrimaryScrollController.of(context);
    _key = ValueKey(controller.hashCode);
  }

  @override
  Widget buildList(ThemeData theme) {
    return AiConclusionPanel.buildContent(
      context,
      theme,
      widget.item,
      key: _key,
    );
  }
}
