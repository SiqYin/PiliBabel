## PiliBabel v3.13.27

Adds unified HDR and Live Photo compatibility across images and video covers, full appearance-settings probe controls, and Material You frosted-glass unread bubbles with QQ-style drag-to-pop and top-to-bottom cascade clearing.

### What Changed
- **HDR & Live Photo Detection and Native Rendering (`hdr_live_photo_service.dart`, `HdrImagePlatformView.kt`, `hdr_display_bridge.dart`)**:
  - Pure-Dart binary inspection for JPEG `APP1 XMP` / `APP11` (Ultra HDR / ISO 21496-1, Apple GainMap, Android Motion Photo / MicroVideo), PNG `cICP` (PQ/HLG), and HEIF/AVIF `tmap` boxes.
  - Low-bandwidth HTTP `Range: bytes=0-65535` probing (max 2 concurrent requests, 500-entry cache), embedded MP4 extraction, standard Android Motion Photo JPEG packaging (`MVIMG_*.jpg` when saving live photos on Android, falling back to MP4 for non-JPEG covers), and a singleton `InlineLivePhotoController`.
  - Android 14+ (API 34+) hardware Ultra HDR viewing in `GalleryViewer` via `ActivityInfo.COLOR_MODE_HDR` and a native `ImageView` platform view (`ALLOCATOR_HARDWARE` to preserve GainMap; explicitly clears `copy.gainmap = null` when toggled back to SDR). Older Android and desktop platforms gracefully fall back to SDR while keeping badges and lossless original downloads.
- **Unified Top-Left Micro-Badges & Full Integration (`media_feature_badges.dart`, `network_img_layer.dart`, `image_grid_view.dart`, `gallery_viewer.dart`, `opus_content.dart`)**:
  - Matches the bottom-left cover translate buttons (`top: 6, left: 7`, RTL mirrored, `19px` idle / `23px` active, `Colors.black54`, `4px` radius, `200ms easeInOut`).
  - Live Photo badge defaults to static gray and lights up orange (`#FF9500`) on tap to toggle playback; HDR badge highlights amber (`#FFB300`) when hardware HDR rendering is active.
  - Removed the legacy static bottom-right `Live` badge in `ImageGridView`, forwarded `liveUrl` from `opus_content.dart`, preserved the bottom-left image translate button on live photos, and moved `GalleryViewer`'s top badges outside the dismiss `Listener` so badge taps never accidentally close the viewer.
  - Preserves original bytes on upload (`imageQuality: null, requestFullMetadata: true` when enabled) in dynamic, IM, and vote pickers, displays local `HDR`/`Live` preview badges, and warns before cropping removes metadata.
- **Appearance Settings Controls (`setting/view.dart`, `style_settings.dart`, `media_probe_mode.dart`)**:
  - Updates the Appearance Settings subtitle with HDR and Live Photo recognition keywords for easy discovery.
  - Adds probe mode selector (default: viewer-only to save data; options: viewer-only, all images, Wi-Fi only, off), Live Photo toggle, gallery auto-play toggle (default off), Android 14+ hardware HDR toggle (default on), and preserve-metadata-on-upload toggle (default on).
- **Material You Frosted-Glass Unread Bubbles & QQ-Style Drag-to-Pop (`draggable_pop_badge.dart`)**:
  - `GlassUnreadBadge` follows `AppDesignConfig.glassIntensity` and current `ColorScheme` with translucent crimson glass fill, specular highlight, hairline border, soft glow, and tabular digits.
  - `DraggablePopBadge` adds a 360-degree elastic Bezier rubber-band tether, expanded `6px` drag hit area, snap-back below `72px`, and shockwave + 8-droplet burst animation past `72px`, respecting motion preferences.
  - Integrated across the home notification bell, dynamics nav tab, Whisper AppBar aggregate bubble, top 4 category bubbles, contact row unread bubbles/dots, and secondary message lists. Popping the Whisper AppBar bubble triggers `WhisperCascadePopCoordinator` to burst all visible unread bubbles strictly from top to bottom and clear unread state via `ImGrpc.clearUnread`.
- **Cache Compatibility**:
  - Keeps `promptRevision = 11` unchanged and preserves `flutter: 3.47.2`.
