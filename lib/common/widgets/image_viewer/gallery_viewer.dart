/*
 * This file is part of PiliPlus
 *
 * PiliPlus is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * PiliPlus is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with PiliPlus.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:async' show unawaited;
import 'dart:io' show File, Platform;

import 'package:PiliPlus/common/widgets/colored_box_transition.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/common/widgets/gesture/image_horizontal_drag_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/image_viewer/image.dart';
import 'package:PiliPlus/common/widgets/image_viewer/loading_indicator.dart';
import 'package:PiliPlus/common/widgets/image_viewer/viewer.dart';
import 'package:PiliPlus/common/widgets/media_feature_badges.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show tabBarScrollPhysics;
import 'package:PiliPlus/main.dart' show tmpPadding;
import 'package:PiliPlus/models/common/image_preview_type.dart';
import 'package:PiliPlus/models/common/media_probe_mode.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/services/media/hdr_display_bridge.dart';
import 'package:PiliPlus/services/media/hdr_live_photo_service.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/max_screen_size.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:cached_network_image_ce/cached_network_image.dart'
    hide CacheManager;
import 'package:easy_debounce/easy_throttle.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:PiliPlus/common/design/design.dart';

///
/// created by dom on 2026/02/14
///

class GalleryViewer extends StatefulWidget {
  const GalleryViewer({
    super.key,
    this.minScale = 1.0,
    this.maxScale = 8.0,
    required this.quality,
    required this.sources,
    this.initIndex = 0,
    this.onPageChanged,
    this.tag = '',
  });

  final double minScale;
  final double maxScale;
  final int quality;
  final List<SourceModel> sources;
  final int initIndex;
  final ValueChanged<int>? onPageChanged;
  final String tag;

  @override
  State<GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<GalleryViewer>
    with SingleTickerProviderStateMixin {
  late Size _containerSize;
  late final int _quality;
  late final RxInt _currIndex;
  GlobalKey? _key;
  EdgeInsets? _padding;

  late bool _hasInit = false;
  Player? _player;
  VideoController? _videoController;
  final RxMap<int, MediaFeatureInfo> _mediaInfos = <int, MediaFeatureInfo>{}.obs;
  final RxSet<int> _activeLivePages = <int>{}.obs;
  final RxSet<int> _loadingLivePages = <int>{}.obs;
  final RxMap<int, String> _resolvedHdrPaths = <int, String>{}.obs;
  final RxBool _hdrBoostEnabled = true.obs;
  bool _hdrDisplaySupported = false;

  late final PageController _pageController;

  late final TapGestureRecognizer _tapGestureRecognizer;
  late final DoubleTapGestureRecognizer _doubleTapGestureRecognizer;
  late final ImageHorizontalDragGestureRecognizer
  _horizontalDragGestureRecognizer;
  ImageHorizontalDragGestureRecognizer horizontalDragGestureRecognizer() {
    return _horizontalDragGestureRecognizer;
  }

  late final LongPressGestureRecognizer _longPressGestureRecognizer;

  late final AnimationController _animateController;
  late final Animation<Color?> _opacityAnimation;
  double dx = 0, dy = 0;

  Offset _offset = Offset.zero;
  bool _dragging = false;

  String _getActualUrl(String url) {
    return _quality != 100
        ? ImageUtils.thumbnailUrl(url, _quality)
        : url.http2https;
  }

  Future<void> _ensurePlayerAndPlay(int index, String mediaSource) async {
    _loadingLivePages.add(index);
    if (_player == null && !_hasInit) {
      _hasInit = true;
      final player = await Player.create();
      _videoController = await VideoController.create(player);
      if (!mounted) {
        player.dispose();
        _videoController = null;
        return;
      }
      _player = player;
    }
    while (_player == null && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    if (!mounted || !_activeLivePages.contains(index)) {
      _loadingLivePages.remove(index);
      return;
    }
    await _player!.setPlaylistMode(PlaylistMode.loop);
    await _player!.open(Media(mediaSource));
    _loadingLivePages.remove(index);
    _currIndex.refresh();
  }

  Future<void> _probeAndSyncPage(int index) async {
    if (index < 0 || index >= widget.sources.length) return;
    final item = widget.sources[index];
    MediaFeatureInfo info = MediaFeatureInfo.none;
    if (HdrLivePhotoService.probeMode.value != MediaProbeMode.off) {
      info = item.sourceType == .fileImage
          ? await HdrLivePhotoService.probeFile(item.url)
          : await HdrLivePhotoService.probeUrl(item.url, force: true);
    }
    if (!mounted) return;
    _mediaInfos[index] = info;
    if (info.isHdr &&
        _hdrBoostEnabled.value &&
        HdrLivePhotoService.enableHdrRender.value &&
        Platform.isAndroid &&
        _hdrDisplaySupported) {
      if (item.sourceType == .fileImage) {
        _resolvedHdrPaths[index] = item.url;
      } else {
        try {
          final file = await CacheManager.manager.getSingleFile(
            ImageUtils.originImgUrl(item.url),
          );
          if (mounted) _resolvedHdrPaths[index] = file.path;
        } catch (_) {}
      }
    }
    if (!mounted) return;
    _syncWindowHdrMode(_currIndex.value);
    final hasLive =
        item.sourceType == .livePhoto ||
        item.liveUrl?.isNotEmpty == true ||
        info.isMotionPhoto;
    if (hasLive &&
        index == _currIndex.value &&
        HdrLivePhotoService.livePhotoAutoPlay.value &&
        !_activeLivePages.contains(index)) {
      unawaited(_toggleLiveForPage(index));
    }
  }

  void _syncWindowHdrMode(int index) {
    final info = _mediaInfos[index];
    final wantHdr =
        _hdrDisplaySupported &&
        _hdrBoostEnabled.value &&
        HdrLivePhotoService.enableHdrRender.value &&
        info?.isHdr == true;
    unawaited(HdrDisplayBridge.setWindowHdrMode(wantHdr));
  }

  Future<void> _toggleLiveForPage(int index) async {
    if (_activeLivePages.contains(index)) {
      _activeLivePages.remove(index);
      _loadingLivePages.remove(index);
      await _player?.pause();
      return;
    }
    final item = widget.sources[index];
    final info = _mediaInfos[index];
    _activeLivePages
      ..clear()
      ..add(index);
    _loadingLivePages.add(index);
    String? mediaSource = item.liveUrl;
    if ((mediaSource == null || mediaSource.isEmpty) &&
        info?.isMotionPhoto == true) {
      mediaSource = await HdrLivePhotoService.resolveMotionVideoFile(
        item.url,
        info!,
        isLocalFile: item.sourceType == .fileImage,
      );
    }
    if (!mounted || !_activeLivePages.contains(index)) {
      _loadingLivePages.remove(index);
      return;
    }
    if (mediaSource == null || mediaSource.isEmpty) {
      _activeLivePages.remove(index);
      _loadingLivePages.remove(index);
      SmartDialog.showToast(uiTx('未检测到可用的动态照片视频流'));
      return;
    }
    await _ensurePlayerAndPlay(index, mediaSource);
  }

  void _toggleHdrForPage(int index) {
    if (!Platform.isAndroid || !_hdrDisplaySupported) {
      SmartDialog.showToast(
        uiTx('当前设备不支持硬件 HDR 提亮，保存原图仍保留 HDR 数据'),
      );
      return;
    }
    _hdrBoostEnabled.value = !_hdrBoostEnabled.value;
    _syncWindowHdrMode(index);
    if (_hdrBoostEnabled.value && !_resolvedHdrPaths.containsKey(index)) {
      unawaited(_probeAndSyncPage(index));
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(InlineLivePhotoController.stopAll());
    _quality = Pref.previewQ;
    _currIndex = widget.initIndex.obs;
    _hdrBoostEnabled.value = HdrLivePhotoService.enableHdrRender.value;
    unawaited(
      HdrDisplayBridge.isHdrDisplaySupported().then((ok) {
        if (!mounted) return;
        _hdrDisplaySupported = ok;
        _syncWindowHdrMode(_currIndex.value);
      }),
    );
    final item = widget.sources[widget.initIndex];
    unawaited(_probeAndSyncPage(widget.initIndex));
    if (item.sourceType == .livePhoto &&
        HdrLivePhotoService.livePhotoAutoPlay.value) {
      unawaited(_toggleLiveForPage(widget.initIndex));
    }

    if (!item.isLongPic) {
      _key = GlobalKey();
      WidgetsBinding.instance.addPostFrameCallback((_) => _key = null);
    }

    _pageController = PageController(initialPage: widget.initIndex);

    final gestureSettings = MediaQuery.maybeGestureSettingsOf(Get.context!);
    _tapGestureRecognizer = TapGestureRecognizer()
      // ..onTap = _onTap
      ..gestureSettings = gestureSettings;
    if (PlatformUtils.isDesktop) {
      _tapGestureRecognizer.onSecondaryTapUp = _showDesktopMenu;
    }
    _doubleTapGestureRecognizer = DoubleTapGestureRecognizer()
      ..onDoubleTap = () {}
      ..gestureSettings = gestureSettings;
    _horizontalDragGestureRecognizer = ImageHorizontalDragGestureRecognizer();
    _longPressGestureRecognizer = LongPressGestureRecognizer()
      ..onLongPress = _onLongPress
      ..gestureSettings = gestureSettings;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _tapGestureRecognizer.onTap = _onTap;
      }
    });

    _animateController = AnimationController(
      duration: const Duration(
        milliseconds: 750,
      ), // reverse only if value <= 0.2
      vsync: this,
    );

    _opacityAnimation = _animateController.drive(
      ColorTween(
        begin: Colors.black,
        end: Colors.transparent,
      ),
    );
  }

  late final bool _hideSystemBar;

  void _initHideSystemBar() {
    if (Platform.isAndroid) {
      if (showSystemBar_) {
        final size = DeviceUtils.size;
        _hideSystemBar = !MaxScreenSize.isWindowMode(
          width: size.width,
          height: size.height,
        );
      } else {
        _hideSystemBar = false;
      }
    } else if (Platform.isIOS) {
      _hideSystemBar = showSystemBar_;
    } else {
      _hideSystemBar = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_padding == null) {
      final padding = MediaQuery.viewPaddingOf(context);
      _padding = padding;
      _initHideSystemBar();
      if (_hideSystemBar) {
        tmpPadding = padding;
        hideSystemBar()!.whenComplete(
          () => WidgetsBinding.instance.addPostFrameCallback(
            (_) => tmpPadding = null,
          ),
        );
      }
    }
  }

  Matrix4 _onTransform(double val) {
    final scale = val.lerp(1.0, 0.25);

    // Matrix4.identity()
    //   ..translateByDouble(size.width / 2, size.height / 2, 0, 1)
    //   ..translateByDouble(size.width * val * dx, size.height * val * dy, 0, 1)
    //   ..scaleByDouble(scale, scale, scale, 1)
    //   ..translateByDouble(-size.width / 2, -size.height / 2, 0, 1);

    final tmp = (1.0 - scale) / 2.0;
    return Matrix4.diagonal3Values(scale, scale, scale)..setTranslationRaw(
      _containerSize.width * (val * dx + tmp),
      _containerSize.height * (val * dy + tmp),
      0,
    );
  }

  void _updateMoveAnimation() {
    dy = _offset.dy.sign;
    if (dy == 0) {
      dx = 0;
    } else {
      dx = _offset.dx / _offset.dy.abs();
    }
  }

  void _onDragStart(ScaleStartDetails details) {
    _dragging = true;

    if (_animateController.isAnimating) {
      _animateController.stop();
    } else {
      _offset = Offset.zero;
      _animateController.value = 0.0;
    }
    _updateMoveAnimation();
  }

  void _onDragUpdate(ScaleUpdateDetails details) {
    if (!_dragging || _animateController.isAnimating) {
      return;
    }

    _offset += details.focalPointDelta;
    _updateMoveAnimation();

    if (!_animateController.isAnimating) {
      _animateController.value = _offset.dy.abs() / _containerSize.height;
    }
  }

  void _onDragEnd(ScaleEndDetails details) {
    if (!_dragging || _animateController.isAnimating) {
      return;
    }

    _dragging = false;

    if (!_animateController.isDismissed) {
      if (_animateController.value > 0.2) {
        Get.back();
      } else {
        _animateController.reverse();
      }
    }
  }

  @override
  void dispose() {
    unawaited(HdrDisplayBridge.setWindowHdrMode(false));
    _player?.dispose();
    _player = null;
    _videoController = null;
    _pageController.dispose();
    _animateController.dispose();
    _tapGestureRecognizer.dispose();
    _doubleTapGestureRecognizer
      ..onDoubleTapDown = null
      ..onDoubleTap = null
      ..dispose();
    _longPressGestureRecognizer.dispose();
    if (widget.quality != _quality) {
      for (final item in widget.sources) {
        if (item.sourceType == SourceType.networkImage) {
          CachedNetworkImageProvider(_getActualUrl(item.url)).evict();
        }
      }
    }
    Future.delayed(const Duration(milliseconds: 200), _currIndex.close);
    super.dispose();
    if (_hideSystemBar) {
      showSystemBar();
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    _tapGestureRecognizer.addPointer(event);
    _doubleTapGestureRecognizer.addPointer(event);
    _longPressGestureRecognizer.addPointer(event);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: .expand,
      clipBehavior: .none,
      children: [
        Listener(
          behavior: .opaque,
          onPointerDown: _onPointerDown,
          child: Stack(
            fit: .expand,
            alignment: .center,
            clipBehavior: .none,
            children: [
              ColoredBoxTransition(color: _opacityAnimation),
              LayoutBuilder(
                builder: (context, constraints) {
                  _containerSize = constraints.biggest;
                  return MatrixTransition(
                    alignment: .topLeft,
                    animation: _animateController,
                    onTransform: _onTransform,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: _onPageChanged,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: tabBarScrollPhysics,
                      ),
                      itemCount: widget.sources.length,
                      itemBuilder: _itemBuilder,
                      horizontalDragGestureRecognizer:
                          horizontalDragGestureRecognizer,
                    ),
                  );
                },
              ),
              _buildIndicator,
            ],
          ),
        ),
        _buildTopMediaBadges,
      ],
    );
  }

  Widget get _buildTopMediaBadges => Builder(
    builder: (context) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return Positioned(
        top: (_padding?.top ?? 0) + 8,
        left: rtl ? null : 12,
        right: rtl ? 12 : null,
        child: Obx(() {
          final index = _currIndex.value;
          final item = widget.sources[index];
          final info = _mediaInfos[index];
          final hasLive =
              item.sourceType == .livePhoto ||
              item.liveUrl?.isNotEmpty == true ||
              info?.isMotionPhoto == true;
          final hasHdr = info?.isHdr == true;
          if (!hasLive && !hasHdr) return const SizedBox.shrink();
          final isLiveActive = _activeLivePages.contains(index);
          final isLiveLoading = _loadingLivePages.contains(index);
          final isHdrActive =
              hasHdr &&
              _hdrDisplaySupported &&
              _hdrBoostEnabled.value &&
              HdrLivePhotoService.enableHdrRender.value;
          return MediaFeatureBadges(
            embedded: true,
            showText: true,
            showLive: hasLive,
            showHdr: hasHdr,
            isLiveActive: isLiveActive,
            isLiveLoading: isLiveLoading,
            isHdrActive: isHdrActive,
            onToggleLive: hasLive
                ? () => unawaited(_toggleLiveForPage(index))
                : null,
            onToggleHdr: hasHdr ? () => _toggleHdrForPage(index) : null,
          );
        }),
      );
    },
  );

  Widget get _buildIndicator => Positioned(
    bottom: 0,
    left: 0,
    right: 0,
    child: IgnorePointer(
      child: Container(
        padding: _padding! + const EdgeInsets.fromLTRB(12, 8, 20, 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.3),
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Obx(
          () => Text(
            "${_currIndex.value + 1}/${widget.sources.length}",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    ),
  );

  void _onPageChanged(int index) {
    _activeLivePages.clear();
    _loadingLivePages.removeWhere((_) => true);
    _player?.pause();
    _currIndex.value = index;
    _syncWindowHdrMode(index);
    unawaited(_probeAndSyncPage(index));
    widget.onPageChanged?.call(index);
  }

  late final ValueChanged<int>? _onChangePage = widget.sources.length == 1
      ? null
      : (int offset) {
          final currPage = _pageController.page?.round() ?? 0;
          final nextPage = (currPage + offset).clamp(
            0,
            widget.sources.length - 1,
          );
          if (nextPage != currPage) {
            _pageController.animateToPage(
              nextPage,
              duration: const Duration(milliseconds: 200),
              curve: Curves.ease,
            );
          }
        };

  Widget _itemBuilder(BuildContext context, int index) {
    final item = widget.sources[index];
    final Widget child;
    switch (item.sourceType) {
      case SourceType.fileImage:
        child = Obx(() {
          final info = _mediaInfos[index];
          final isLiveActive =
              _currIndex.value == index &&
              _activeLivePages.contains(index) &&
              _videoController != null;
          if (isLiveActive) {
            return Viewer(
              minScale: widget.minScale,
              maxScale: widget.maxScale,
              containerSize: _containerSize,
              childSize: _containerSize,
              onDragStart: _onDragStart,
              onDragUpdate: _onDragUpdate,
              onDragEnd: _onDragEnd,
              doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
              horizontalDragGestureRecognizer: _horizontalDragGestureRecognizer,
              onChangePage: _onChangePage,
              child: FittedBox(
                child: SimpleVideo(
                  controller: _videoController!,
                  fill: Colors.transparent,
                ),
              ),
            );
          }
          if (info?.isHdr == true &&
              Platform.isAndroid &&
              _hdrDisplaySupported &&
              _hdrBoostEnabled.value &&
              HdrLivePhotoService.enableHdrRender.value) {
            return HdrNativeImageView(
              filePath: item.url,
              hdrEnabled: true,
            );
          }
          return Image.file(
            key: _key,
            File(item.url),
            filterQuality: .low,
            minScale: widget.minScale,
            maxScale: widget.maxScale,
            containerSize: _containerSize,
            onDragStart: _onDragStart,
            onDragUpdate: _onDragUpdate,
            onDragEnd: _onDragEnd,
            doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
            horizontalDragGestureRecognizer: _horizontalDragGestureRecognizer,
            onChangePage: _onChangePage,
          );
        });
      case SourceType.networkImage:
        final isLongPic = item.isLongPic;
        final staticNetworkImage = Image(
          key: _key,
          image: CachedNetworkImageProvider(_getActualUrl(item.url)),
          minScale: widget.minScale,
          maxScale: widget.maxScale,
          containerSize: _containerSize,
          doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
          horizontalDragGestureRecognizer: _horizontalDragGestureRecognizer,
          onChangePage: _onChangePage,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) {
              return child;
            }
            if (frame == null) {
              if (widget.quality == _quality) {
                return child;
              } else {
                return Image(
                  image: ResizeImage.resizeIfNeeded(
                    _containerSize.width.cacheSize(context),
                    null,
                    CachedNetworkImageProvider(
                      ImageUtils.thumbnailUrl(item.url, widget.quality),
                    ),
                  ),
                  minScale: widget.minScale,
                  maxScale: widget.maxScale,
                  containerSize: _containerSize,
                  onDragStart: null,
                  onDragUpdate: null,
                  onDragEnd: null,
                  doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
                  horizontalDragGestureRecognizer:
                      _horizontalDragGestureRecognizer,
                  onChangePage: _onChangePage,
                );
              }
            }
            return child;
          },
          loadingBuilder: _showImageViewProgress ? loadingBuilder : null,
          onDragStart: _onDragStart,
          onDragUpdate: _onDragUpdate,
          onDragEnd: _onDragEnd,
        );
        if (isLongPic) {
          return staticNetworkImage;
        }
        child = Obx(() {
          final info = _mediaInfos[index];
          final isLiveActive =
              _currIndex.value == index &&
              _activeLivePages.contains(index) &&
              _videoController != null;
          if (isLiveActive) {
            return Viewer(
              minScale: widget.minScale,
              maxScale: widget.maxScale,
              containerSize: _containerSize,
              childSize: _containerSize,
              onDragStart: _onDragStart,
              onDragUpdate: _onDragUpdate,
              onDragEnd: _onDragEnd,
              doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
              horizontalDragGestureRecognizer: _horizontalDragGestureRecognizer,
              onChangePage: _onChangePage,
              child: FittedBox(
                child: SimpleVideo(
                  controller: _videoController!,
                  fill: Colors.transparent,
                ),
              ),
            );
          }
          final hdrPath = _resolvedHdrPaths[index];
          if (info?.isHdr == true &&
              hdrPath != null &&
              Platform.isAndroid &&
              _hdrDisplaySupported &&
              _hdrBoostEnabled.value &&
              HdrLivePhotoService.enableHdrRender.value) {
            return HdrNativeImageView(
              filePath: hdrPath,
              hdrEnabled: true,
            );
          }
          return staticNetworkImage;
        });
      case SourceType.livePhoto:
        final staticFallback = Image(
          image: CachedNetworkImageProvider(_getActualUrl(item.url)),
          minScale: widget.minScale,
          maxScale: widget.maxScale,
          containerSize: _containerSize,
          onDragStart: _onDragStart,
          onDragUpdate: _onDragUpdate,
          onDragEnd: _onDragEnd,
          doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
          horizontalDragGestureRecognizer: _horizontalDragGestureRecognizer,
          onChangePage: _onChangePage,
        );
        child = Obx(
          key: _key,
          () =>
              _currIndex.value == index &&
                  _activeLivePages.contains(index) &&
                  _videoController != null
              ? Viewer(
                  minScale: widget.minScale,
                  maxScale: widget.maxScale,
                  containerSize: _containerSize,
                  childSize: _containerSize,
                  onDragStart: _onDragStart,
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                  doubleTapGestureRecognizer: _doubleTapGestureRecognizer,
                  horizontalDragGestureRecognizer:
                      _horizontalDragGestureRecognizer,
                  onChangePage: _onChangePage,
                  child: FittedBox(
                    child: SimpleVideo(
                      controller: _videoController!,
                      fill: Colors.transparent,
                    ),
                  ),
                )
              : staticFallback,
        );
    }
    return Hero(tag: '${item.url}${widget.tag}', child: child);
  }

  void _onTap() {
    EasyThrottle.throttle(
      'VIEWER_TAP',
      const Duration(milliseconds: 555),
      Get.back,
    );
  }

  void _onLongPress() {
    final item = widget.sources[_currIndex.value];
    if (item.sourceType == .fileImage) return;
    HapticFeedback.mediumImpact();
    showExpressiveDialog(
      context: context,
      builder: (context) => SimpleDialog(
        clipBehavior: Clip.hardEdge,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          if (PlatformUtils.isMobile)
            DialogOption(
              onPressed: () {
                Get.back();
                ImageUtils.onShareImg(item.url);
              },
              child: Text(uiTx('分享'), style: const TextStyle(fontSize: 14)),
            ),
          DialogOption(
            onPressed: () {
              Get.back();
              Utils.copyText(item.url);
            },
            child: Text(uiTx('复制链接'), style: const TextStyle(fontSize: 14)),
          ),
          DialogOption(
            onPressed: () {
              Get.back();
              ImageUtils.downloadImg([item.url]);
            },
            child: Text(uiTx('保存图片'), style: const TextStyle(fontSize: 14)),
          ),
          if (PlatformUtils.isDesktop) ...[
            DialogOption(
              onPressed: () {
                Get.back();
                ImageUtils.copyImg(item.url);
              },
              child: Text(uiTx('复制图片'), style: const TextStyle(fontSize: 14)),
            ),
            DialogOption(
              onPressed: () {
                Get.back();
                PageUtils.launchURL(item.url);
              },
              child: Text(uiTx('网页打开'), style: const TextStyle(fontSize: 14)),
            ),
          ]
          else if (widget.sources.length > 1)
            DialogOption(
              onPressed: () {
                Get.back();
                ImageUtils.downloadImg(
                  widget.sources.map((item) => item.url).toList(),
                );
              },
              child: Text(uiTx('保存全部图片'), style: const TextStyle(fontSize: 14)),
            ),
          if (item.sourceType == SourceType.livePhoto)
            DialogOption(
              onPressed: () {
                Get.back();
                ImageUtils.downloadLivePhoto(
                  url: item.url,
                  liveUrl: item.liveUrl!,
                  width: item.width!,
                  height: item.height!,
                );
              },
              child: Text(
                uiTxP('保存{0}', [Platform.isIOS ? ' Live Photo' : '视频']),
                style: const TextStyle(fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }

  void _showDesktopMenu(TapUpDetails details) {
    final item = widget.sources[_currIndex.value];
    if (item.sourceType == .fileImage) return;
    showMenu(
      context: context,
      position: PageUtils.menuPosition(details.globalPosition),
      clipBehavior: Clip.antiAlias,
      items: [
        CustomPopupMenuItem<void>(
          height: 42,
          onTap: () => ImageUtils.downloadImg([item.url]),
          child: Text(uiTx('保存图片'), style: const TextStyle(fontSize: 14)),
        ),
        CustomPopupMenuItem<void>(
          height: 42,
          onTap: () => ImageUtils.copyImg(item.url),
          child: Text(uiTx('复制图片'), style: const TextStyle(fontSize: 14)),
        ),
        CustomPopupMenuItem<void>(
          height: 42,
          onTap: () => Utils.copyText(item.url),
          child: Text(uiTx('复制链接'), style: const TextStyle(fontSize: 14)),
        ),
        CustomPopupMenuItem<void>(
          height: 42,
          onTap: () => PageUtils.launchURL(item.url),
          child: Text(uiTx('网页打开'), style: const TextStyle(fontSize: 14)),
        ),
        if (item.sourceType == SourceType.livePhoto)
          CustomPopupMenuItem<void>(
            height: 42,
            onTap: () => ImageUtils.downloadLivePhoto(
              url: item.url,
              liveUrl: item.liveUrl!,
              width: item.width!,
              height: item.height!,
            ),
            child: Text(uiTx('保存视频'), style: const TextStyle(fontSize: 14)),
          ),
      ],
    );
  }

  final _showImageViewProgress = Pref.showImageViewProgress;
  Widget loadingBuilder(
    BuildContext context,
    Widget child,
    ImageChunkEvent? loadingProgress,
  ) {
    return Stack(
      fit: .expand,
      alignment: .center,
      clipBehavior: .none,
      children: [
        child,
        if (loadingProgress != null &&
            loadingProgress.expectedTotalBytes != null &&
            loadingProgress.cumulativeBytesLoaded !=
                loadingProgress.expectedTotalBytes)
          Center(
            child: LoadingIndicator(
              size: 39.4,
              progress:
                  loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!,
            ),
          ),
      ],
    );
  }
}
