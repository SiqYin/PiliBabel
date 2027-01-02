import 'dart:async';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/media_feature_badges.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/services/media/hdr_live_photo_service.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';

class NetworkImgLayer extends StatelessWidget {
  const NetworkImgLayer({
    super.key,
    required this.src,
    required this.width,
    required this.height,
    this.type = .def,
    this.fadeOutDuration = const Duration(milliseconds: 120),
    this.fadeInDuration = const Duration(milliseconds: 120),
    this.quality = 1,
    this.borderRadius = Style.mdRadius,
    this.getPlaceHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.cacheWidth,
    this.color,
    this.colorBlendMode,
    this.liveUrl,
    this.enableMediaBadges = true,
  });

  final String? src;
  final double width;
  final double height;
  final ImageType type;
  final Duration fadeOutDuration;
  final Duration fadeInDuration;
  final int quality;
  final BorderRadius borderRadius;
  final ValueGetter<Widget>? getPlaceHolder;
  final BoxFit fit;
  final Alignment alignment;
  final bool? cacheWidth;
  final Color? color;
  final BlendMode? colorBlendMode;
  final String? liveUrl;
  final bool enableMediaBadges;

  static Color? reduceLuxColor = Pref.reduceLuxColor;
  static bool reduce = false;

  @override
  Widget build(BuildContext context) {
    final isEmote = type == ImageType.emote;
    final isAvatar = type == ImageType.avatar;
    if (src?.isNotEmpty == true) {
      Widget child = _buildImage(context, isEmote: isEmote, isAvatar: isAvatar);
      if (enableMediaBadges &&
          !isEmote &&
          !isAvatar &&
          width >= 72 &&
          height >= 48) {
        child = _MediaBadgeOverlayHost(
          src: src!,
          liveUrl: liveUrl,
          width: width,
          height: height,
          fit: fit,
          child: child,
        );
      }
      if (isEmote) {
        return child;
      } else if (isAvatar) {
        return ClipOval(child: child);
      } else {
        return ClipRRect(borderRadius: borderRadius, child: child);
      }
    } else {
      return getPlaceHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar);
    }
  }

  Widget _buildImage(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    int? memCacheWidth, memCacheHeight;
    if (cacheWidth ?? width <= height) {
      memCacheWidth = width.cacheSize(context);
    } else {
      memCacheHeight = height.cacheSize(context);
    }
    return CachedNetworkImage(
      imageUrl: ImageUtils.thumbnailUrl(src, quality),
      width: width,
      height: height,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      fit: fit,
      alignment: alignment,
      fadeOutDuration: fadeOutDuration,
      fadeInDuration: fadeInDuration,
      filterQuality: FilterQuality.low,
      placeholder: (_, _) =>
          getPlaceHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      errorBuilder: (_, _, _) =>
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      colorBlendMode: colorBlendMode ?? (reduce ? BlendMode.modulate : null),
      color: color ?? (reduce ? reduceLuxColor : null),
    );
  }

  Widget _placeholder(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    return Container(
      width: width,
      height: height,
      clipBehavior: isEmote ? Clip.none : Clip.antiAlias,
      decoration: BoxDecoration(
        shape: isAvatar ? BoxShape.circle : BoxShape.rectangle,
        color: ColorScheme.of(context).onInverseSurface.withValues(alpha: 0.4),
        borderRadius: isEmote || isAvatar ? null : borderRadius,
      ),
      child: Center(
        child: Image.asset(
          isAvatar ? Assets.avatarPlaceHolder : Assets.loading,
          width: width,
          height: height,
          cacheWidth: width.cacheSize(context),
          colorBlendMode: reduce ? BlendMode.modulate : null,
          color: reduce ? reduceLuxColor : null,
        ),
      ),
    );
  }
}

class _MediaBadgeOverlayHost extends StatefulWidget {
  const _MediaBadgeOverlayHost({
    required this.src,
    required this.width,
    required this.height,
    required this.fit,
    required this.child,
    this.liveUrl,
  });

  final String src;
  final String? liveUrl;
  final double width;
  final double height;
  final BoxFit fit;
  final Widget child;

  @override
  State<_MediaBadgeOverlayHost> createState() => _MediaBadgeOverlayHostState();
}

class _MediaBadgeOverlayHostState extends State<_MediaBadgeOverlayHost> {
  String? _scheduledUrl;

  String get _inlineKey => '${widget.src}|${widget.liveUrl ?? ''}';

  void _maybeScheduleProbe() {
    if (widget.src.isEmpty || _scheduledUrl == widget.src) return;
    if (!HdrLivePhotoService.shouldAutoProbeInFeed()) return;
    if (HdrLivePhotoService.peek(widget.src) != null) return;
    _scheduledUrl = widget.src;
    final target = widget.src;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(HdrLivePhotoService.probeUrl(target));
    });
  }

  @override
  void initState() {
    super.initState();
    _maybeScheduleProbe();
  }

  @override
  void didUpdateWidget(covariant _MediaBadgeOverlayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.src != widget.src) {
      _scheduledUrl = null;
      _maybeScheduleProbe();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Touch reactive probe mode so switching settings updates feed immediately.
      HdrLivePhotoService.probeMode.value;
      _maybeScheduleProbe();
      final info = HdrLivePhotoService.peek(widget.src);
      final hasLive =
          (widget.liveUrl?.isNotEmpty == true) || (info?.isMotionPhoto == true);
      final hasHdr = info?.isHdr == true;
      if (!hasLive && !hasHdr) {
        return widget.child;
      }
      final isLiveActive =
          InlineLivePhotoController.activeKey.value == _inlineKey;
      final isLiveLoading =
          isLiveActive && InlineLivePhotoController.isLoading.value;
      final vc = InlineLivePhotoController.videoController;

      return Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (isLiveActive && !isLiveLoading && vc != null)
            Positioned.fill(
              child: IgnorePointer(
                child: SizedBox(
                  width: widget.width,
                  height: widget.height,
                  child: SimpleVideo(
                    controller: vc,
                    fill: Colors.transparent,
                  ),
                ),
              ),
            ),
          MediaFeatureBadges(
            showLive: hasLive,
            showHdr: hasHdr,
            isLiveActive: isLiveActive,
            isLiveLoading: isLiveLoading,
            isHdrActive: false,
            onToggleLive: hasLive
                ? () => unawaited(
                      InlineLivePhotoController.toggle(
                        _inlineKey,
                        liveUrl: widget.liveUrl,
                        imageUrl: widget.src,
                        info: info,
                      ),
                    )
                : null,
          ),
        ],
      );
    });
  }
}