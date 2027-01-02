import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/common/widgets/gesture/horizontal_drag_gesture_recognizer.dart'
    show deviceTouchSlop;
import 'package:PiliPlus/common/widgets/pair.dart';
import 'package:PiliPlus/http/sponsor_block_api.dart';
import 'package:PiliPlus/models/common/bar_hide_type.dart';
import 'package:PiliPlus/models/common/danmaku/danmaku_font_sync_mode.dart';
import 'package:PiliPlus/models/common/dm_chart_source.dart';
import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/common/follow_order_type.dart';
import 'package:PiliPlus/models/common/media_probe_mode.dart';
import 'package:PiliPlus/models/common/font/app_font.dart';
import 'package:PiliPlus/models/common/member/tab_type.dart';
import 'package:PiliPlus/models/common/msg/msg_unread_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/models/common/rcmd_mode.dart';
import 'package:PiliPlus/models/common/reply/reply_sort_type.dart';
import 'package:PiliPlus/models/common/sponsor_block/segment_type.dart';
import 'package:PiliPlus/models/common/sponsor_block/skip_type.dart';
import 'package:PiliPlus/models/common/super_chat_time_type.dart';
import 'package:PiliPlus/models/common/super_chat_type.dart';
import 'package:PiliPlus/models/common/super_resolution_type.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/models/common/video/audio_quality.dart';
import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/models/common/video/live_quality.dart';
import 'package:PiliPlus/models/common/video/subtitle_pref_type.dart';
import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/models/common/video/video_quality.dart';
import 'package:PiliPlus/models/user/danmaku_rule.dart';
import 'package:PiliPlus/models/user/info.dart';
import 'package:PiliPlus/pages/setting/pages/fullscreen_sc_size.dart'
    show kFullScreenSCWidth;
import 'package:PiliPlus/plugin/pl_player/models/audio_output_type.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_layout.dart';
import 'package:PiliPlus/plugin/pl_player/models/bottom_progress_behavior.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';
import 'package:PiliPlus/plugin/pl_player/models/hwdec_type.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/login_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/sponsor_block_server_store.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:crypto/crypto.dart';
import 'package:flex_seed_scheme/flex_seed_scheme.dart' show FlexSchemeVariant;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

/// 关键词过滤规则列表的匹配入口，语义等价于逐项独立匹配、命中任一。
extension RegExpListMatch on List<RegExp> {
  bool hasMatch(String input) {
    for (final rule in this) {
      if (rule.hasMatch(input)) return true;
    }
    return false;
  }
}

abstract final class Pref {
  static final Box _setting = GStorage.setting;
  static final Box _video = GStorage.video;
  static final Box _localCache = GStorage.localCache;

  static UserInfoData? get userInfoCache =>
      GStorage.userInfo.get('userInfoCache');

  static List<double> get dynamicDetailRatio => List<double>.from(
    _setting.get(
      SettingBoxKey.dynamicDetailRatio,
      defaultValue: const [60.0, 40.0],
    ),
  );

  static double? get videoPaneRatio {
    final value = _setting.get(SettingBoxKey.videoPaneRatio);
    return value is num && value.isFinite && value > 0 && value < 1
        ? value.toDouble()
        : null;
  }

  static Future<void> saveVideoPaneRatio(double? ratio) => ratio == null
      ? _setting.delete(SettingBoxKey.videoPaneRatio)
      : _setting.put(SettingBoxKey.videoPaneRatio, ratio);

  static bool get videoPaneShowDragHandle =>
      _setting.get(
        SettingBoxKey.videoPaneShowDragHandle,
        defaultValue: false,
      ) ==
      true;

  static Future<void> saveVideoPaneShowDragHandle(bool value) =>
      _setting.put(SettingBoxKey.videoPaneShowDragHandle, value);

  static Set<int> get blackMids {
    final data = _localCache.get(
      LocalCacheKey.blackMids,
      defaultValue: <int>{},
    );
    // 处理 JSON 导入时可能为 List 的情况
    if (data is List) {
      final set = data.whereType<int>().toSet();
      if (set.isNotEmpty) {
        _localCache.put(LocalCacheKey.blackMids, set);
      }
      return set;
    }
    return data is Set<int> ? data : <int>{};
  }

  static set blackMids(Set<int> blackMidsSet) =>
      _localCache.put(LocalCacheKey.blackMids, blackMidsSet);

  static Set<int> get dynamicsBlockedMids {
    final data = _localCache.get(
      LocalCacheKey.dynamicsBlockedMids,
      defaultValue: <int>{},
    );
    // 处理 JSON 导入时可能为 List 的情况
    if (data is List) {
      final set = data.whereType<int>().toSet();
      if (set.isNotEmpty) {
        _localCache.put(LocalCacheKey.dynamicsBlockedMids, set);
      }
      return set;
    }
    return data is Set<int> ? data : <int>{};
  }

  static set dynamicsBlockedMids(Set<int> blockedMidsSet) {
    _localCache.put(LocalCacheKey.dynamicsBlockedMids, blockedMidsSet);
  }

  static Map<int, String> get whitelistMids {
    final data = _localCache.get(LocalCacheKey.whitelistMids);

    if (data is Set) {
      final map = <int, String>{};
      for (final mid in data) {
        if (mid is int) {
          map[mid] = 'UID:$mid';
        }
      }
      _localCache.put(LocalCacheKey.whitelistMids, map);
      return map;
    }

    if (data is Map) {
      final map = <int, String>{};
      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;

        int? uid;
        if (key is int) {
          uid = key;
        } else if (key is String) {
          uid = int.tryParse(key);
        }

        if (uid != null && value is String) {
          map[uid] = value;
        }
      }

      if (map.isNotEmpty && data.keys.first is! int) {
        _localCache.put(LocalCacheKey.whitelistMids, map);
      }

      return map;
    }

    return <int, String>{};
  }

  static set whitelistMids(Map<int, String> whitelistMidsMap) {
    _localCache.put(LocalCacheKey.whitelistMids, whitelistMidsMap);
  }

  static Map<int, String> get recommendBlockedMids {
    final data = _localCache.get(LocalCacheKey.recommendBlockedMids);

    // 向后兼容：如果是旧的 Set<int> 格式，转换为 Map<int, String>
    if (data is Set) {
      final map = <int, String>{};
      for (final mid in data) {
        if (mid is int) {
          map[mid] = 'UID:$mid'; // 旧数据使用默认名称
        }
      }
      // 自动迁移数据
      _localCache.put(LocalCacheKey.recommendBlockedMids, map);
      return map;
    }

    // 如果是新格式 Map，需要处理 key 可能是 String 的情况（JSON 导入）
    if (data is Map) {
      final map = <int, String>{};
      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;

        // 处理 key：可能是 int 或 String（JSON 导入时）
        int? uid;
        if (key is int) {
          uid = key;
        } else if (key is String) {
          uid = int.tryParse(key);
        }

        // 处理 value：确保是 String
        if (uid != null && value is String) {
          map[uid] = value;
        }
      }

      // 如果经过转换，保存标准格式
      if (map.isNotEmpty && data.keys.first is! int) {
        _localCache.put(LocalCacheKey.recommendBlockedMids, map);
      }

      return map;
    }

    // 默认返回空 Map
    return <int, String>{};
  }

  static set recommendBlockedMids(Map<int, String> blockedMidsMap) {
    _localCache.put(LocalCacheKey.recommendBlockedMids, blockedMidsMap);
  }

  static Map<int, String> get replyBlockedMids {
    final data = _localCache.get(LocalCacheKey.replyBlockedMids);

    if (data is Set) {
      final map = <int, String>{};
      for (final mid in data) {
        if (mid is int) {
          map[mid] = 'UID:$mid';
        }
      }
      _localCache.put(LocalCacheKey.replyBlockedMids, map);
      return map;
    }

    if (data is Map) {
      final map = <int, String>{};
      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;
        int? uid;
        if (key is int) {
          uid = key;
        } else if (key is String) {
          uid = int.tryParse(key);
        }
        if (uid != null && value is String) {
          map[uid] = value;
        }
      }
      if (map.isNotEmpty && data.keys.first is! int) {
        _localCache.put(LocalCacheKey.replyBlockedMids, map);
      }
      return map;
    }

    return <int, String>{};
  }

  static set replyBlockedMids(Map<int, String> blockedMidsMap) {
    _localCache.put(LocalCacheKey.replyBlockedMids, blockedMidsMap);
  }

  static Map<int, String> get remarkMids {
    final data = _localCache.get(LocalCacheKey.remarkMids);
    if (data is Map) {
      final map = <int, String>{};
      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;
        int? uid;
        if (key is int) {
          uid = key;
        } else if (key is String) {
          uid = int.tryParse(key);
        }
        if (uid != null && value is String) {
          map[uid] = value;
        }
      }
      if (map.isNotEmpty && data.keys.first is! int) {
        _localCache.put(LocalCacheKey.remarkMids, map);
      }
      return map;
    }
    return <int, String>{};
  }

  static set remarkMids(Map<int, String> v) =>
      _localCache.put(LocalCacheKey.remarkMids, v);

  static RuleFilter get danmakuFilterRule => _localCache.get(
    LocalCacheKey.danmakuFilterRules,
    defaultValue: RuleFilter.empty(),
  );

  static void setBlackMid(int mid) => _localCache.put(
    LocalCacheKey.blackMids,
    GlobalData().blackMids..add(mid),
  );

  static void removeBlackMid(int mid) => _localCache.put(
    LocalCacheKey.blackMids,
    GlobalData().blackMids..remove(mid),
  );

  static MemberTabType get memberTab =>
      MemberTabType.values[_setting.get(
        SettingBoxKey.memberTab,
        defaultValue: 0,
      )];

  static int get _themeTypeInt => _setting.get(
    SettingBoxKey.themeMode,
    defaultValue: ThemeType.system.index,
  );

  static ThemeType get themeType => ThemeType.values[_themeTypeInt];

  /// 视频标题完全显示：开启后卡片纵向拉长、标题多给几行，
  /// 让英/法/德/日等较长的译文尽量完整显示。
  static bool get videoTitleFull =>
      _setting.get(SettingBoxKey.videoTitleFull, defaultValue: false);
  static set videoTitleFull(bool value) =>
      _setting.put(SettingBoxKey.videoTitleFull, value);

  /// 评论区默认展开评论：开启后评论区的「查看更多」默认就是展开状态。
  static bool get replyDefaultExpand =>
      _setting.get(SettingBoxKey.replyDefaultExpand, defaultValue: false);
  static set replyDefaultExpand(bool value) =>
      _setting.put(SettingBoxKey.replyDefaultExpand, value);

  /// 动态默认展开：开启后 UP 主动态的「查看更多」默认就是展开状态。
  static bool get dynamicDefaultExpand =>
      _setting.get(SettingBoxKey.dynamicDefaultExpand, defaultValue: false);
  static set dynamicDefaultExpand(bool value) =>
      _setting.put(SettingBoxKey.dynamicDefaultExpand, value);

  static ThemeMode get themeMode => switch (_themeTypeInt) {
    0 => ThemeMode.light,
    1 => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static List<double> get springDescription => List<double>.from(
    _setting.get(SettingBoxKey.springDescription) ??
        // duration: 0.3, bounce: 0.0
        const [1.0, 438.64908449286037, 41.88790204786391],
  );
  //   [0.5, 100.0, 2.2 * math.sqrt(50)], // [mass, stiffness, damping]

  static List<double> get speedList => List<double>.from(
    _video.get(
      VideoBoxKey.speedsList,
      defaultValue: const [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 3.0],
    ),
  );

  static List<Pair<SegmentType, SkipType>> get blockSettings {
    final list = _setting.get(SettingBoxKey.blockSettings) as List?;
    if (list == null || list.length > SegmentType.values.length) {
      return SegmentType.values
          .map((i) => Pair(first: i, second: i.defaultSkipType))
          .toList();
    }
    return SegmentType.values.map((item) {
      final raw = item.index < list.length
          ? SkipType.values[list[item.index]]
          : item.defaultSkipType;
      return Pair<SegmentType, SkipType>(
        first: item,
        second: item.normalizeSkipType(raw),
      );
    }).toList();
  }

  static List<Color> get blockColor {
    final list = _setting.get(SettingBoxKey.blockColor) as List?;
    if (list == null || list.length > SegmentType.values.length) {
      return SegmentType.values.map((i) => i.color).toList();
    }
    return SegmentType.values.map((item) {
      if (item.index < list.length) {
        final String e = list[item.index];
        final color = e.isNotEmpty ? int.tryParse('FF$e', radix: 16) : null;
        if (color != null) return Color(color);
      }
      return item.color;
    }).toList();
  }

  static bool get feedBackEnable =>
      _setting.get(SettingBoxKey.feedBackEnable, defaultValue: false);

  static int get picQuality =>
      _setting.get(SettingBoxKey.defaultPicQa, defaultValue: 10);

  static DynamicBadgeMode get dynamicBadgeType =>
      DynamicBadgeMode.values[_setting.get(
        SettingBoxKey.dynamicBadgeMode,
        defaultValue: DynamicBadgeMode.number.index,
      )];

  static DynamicBadgeMode get msgBadgeMode =>
      DynamicBadgeMode.values[_setting.get(
        SettingBoxKey.msgBadgeMode,
        defaultValue: DynamicBadgeMode.number.index,
      )];

  static Set<MsgUnReadType> get msgUnReadTypeV2 =>
      (_setting.get(SettingBoxKey.msgUnReadTypeV2) as List?)
          ?.map((index) => MsgUnReadType.values[index])
          .toSet() ??
      MsgUnReadType.values.toSet();

  static NavigationBarType get defaultHomePage =>
      NavigationBarType.values[defaultHomePageIndex];

  static int get defaultHomePageIndex => _setting.get(
    SettingBoxKey.defaultHomePage,
    defaultValue: NavigationBarType.home.index,
  );

  static int get previewQ =>
      _setting.get(SettingBoxKey.previewQuality, defaultValue: 100);

  static double get smallCardWidth =>
      _setting.get(SettingBoxKey.smallCardWidth, defaultValue: 240.0);

  static double get recommendCardWidth =>
      _setting.get(SettingBoxKey.recommendCardWidth, defaultValue: 240.0);

  static UpPanelPosition get upPanelPosition =>
      UpPanelPosition.values[_setting.get(
        SettingBoxKey.upPanelPosition,
        defaultValue: UpPanelPosition.leftFixed.index,
      )];

  static FullScreenMode get fullScreenMode {
    int? index = _setting.get(SettingBoxKey.fullScreenMode);
    if (index == null) {
      final FullScreenMode mode = horizontalScreen && DeviceUtils.isTablet
          ? .none
          : .auto;
      _setting.put(SettingBoxKey.fullScreenMode, mode.index);
      return mode;
    }
    return FullScreenMode.values[index];
  }

  static BtmProgressBehavior get btmProgressBehavior =>
      BtmProgressBehavior.values[_setting.get(
        SettingBoxKey.btmProgressBehavior,
        defaultValue: BtmProgressBehavior.alwaysShow.index,
      )];

  static SubtitlePrefType get subtitlePreferenceV2 =>
      SubtitlePrefType.values[_setting.get(
        SettingBoxKey.subtitlePreferenceV2,
        defaultValue: SubtitlePrefType.off.index,
      )];

  static bool get useRelativeSlide =>
      _setting.get(SettingBoxKey.useRelativeSlide, defaultValue: false);

  static bool get officialCacheMigrationPromptDismissed => _setting.get(
    SettingBoxKey.officialCacheMigrationPromptDismissed,
    defaultValue: false,
  );

  static Future<void> setOfficialCacheMigrationPromptDismissed(bool value) =>
      _setting.put(SettingBoxKey.officialCacheMigrationPromptDismissed, value);

  static int get sliderDuration =>
      _setting.get(SettingBoxKey.sliderDuration, defaultValue: 90);

  static int get defaultVideoQa => _setting.get(
    SettingBoxKey.defaultVideoQa,
    defaultValue: VideoQuality.super8k.code,
  );

  static int get defaultVideoQaCellular => _setting.get(
    SettingBoxKey.defaultVideoQaCellular,
    defaultValue: VideoQuality.high1080.code,
  );

  /// 半屏默认画质。null = 跟随全屏默认画质
  static int? get defaultVideoQaHalfScreen {
    final val = _setting.get(SettingBoxKey.defaultVideoQaHalfScreen);
    if (val == null || val == -1) return null;
    return val as int;
  }

  static int get defaultAudioQa => _setting.get(
    SettingBoxKey.defaultAudioQa,
    defaultValue: AudioQuality.hiRes.code,
  );

  /// 听视频的默认音质（枚举形式）。存档里的码率若已不是合法档位，回退到无损。
  static AudioQuality get defaultAudioQuality {
    final code = defaultAudioQa;
    return AudioQuality.values.firstWhere(
      (e) => e.code == code,
      orElse: () => AudioQuality.hiRes,
    );
  }

  /// 记住用户在听视频里手动选的音质，下次进入沿用。
  static Future<void> setDefaultAudioQuality(AudioQuality qa) async {
    await _setting.put(SettingBoxKey.defaultAudioQa, qa.code);
  }

  static int get defaultAudioQaCellular => _setting.get(
    SettingBoxKey.defaultAudioQaCellular,
    defaultValue: AudioQuality.k192.code,
  );

  /// 首选解码格式优先级（有序、多选）。用户没设过时用下面的默认值。
  ///
  /// 默认 **AVC → HEVC → AV1**，与 B 站官方 APP 的 `support_formats[].codecs`
  /// 排序一致。**不能沿用上游的 `[AVC, AV1]`**：那个列表里根本没有 HEVC，
  /// 于是只要某个清晰度不带 AVC，挑选就会一路落到 AV1。而 1080P 高码率(112)、
  /// 1080P60(116)、4K(120) 这些档位 B 站**只发 HEVC 和 AV1、不发 AVC**，
  /// 手机端默认画质又是"最高可用" → Wi-Fi 下几乎每个视频都会选到 AV1。
  ///
  /// 关键在于 AV1 硬解远未普及（要 2021 年后的高端 SoC），HEVC 硬解却是
  /// 2014 年前后起的标配。选到本机没有硬解的格式时 mpv 退回**软解**，
  /// 1080P60 的软解跟不上实时 → mpv 只能按音频时钟丢帧追帧，
  /// 表现就是「每隔几秒画面卡住几秒、声音和进度条照常走」。
  ///
  /// HEVC 排在 AV1 前不是"降级"：能硬解的格式一律优先于只能软解的，官方 APP
  /// 同样按 AVC/HEVC/AV1 挑第一条拿得到硬解的。要用 AV1 可在
  /// 设置 → 首选解码格式 里自行调到最前。
  static List<VideoDecodeFormatType> get preferCodecs {
    final codecs = _setting.get(SettingBoxKey.preferCodecs);
    if (codecs is List) {
      return codecs.map((i) => VideoDecodeFormatType.values.byName(i)).toList();
    }
    return const <VideoDecodeFormatType>[.AVC, .HEVC, .AV1];
  }

  static List<VideoDecodeFormatType> get preferCodecsCellular {
    final codecs = _setting.get(SettingBoxKey.preferCodecsCellular);
    if (codecs is List) {
      return codecs.map((i) => VideoDecodeFormatType.values.byName(i)).toList();
    }
    return preferCodecs;
  }

  static String get hardwareDecoding => _setting.get(
    SettingBoxKey.hardwareDecoding,
    defaultValue: Platform.isAndroid
        ? HwDecType.androidDefault
        : HwDecType.auto.hwdec,
  );

  /// 视频同步模式（mpv `--video-sync`）。
  ///
  /// Android 默认改为 `audio`。`display-*` 这一族要求「vsync 阻塞式呈现」
  /// ——mpv 手册原文：*These modes also require a vsync blocked presentation
  /// mode. For OpenGL, this translates to `--opengl-swapinterval=1`.*
  /// 即 swap 必须真的等到垂直同步才返回。但本项目的视频输出走 media_kit 的
  /// `--vo=gpu --gpu-context=android`，画面写进一张 `SurfaceTexture` 再交给
  /// Flutter 的纹理管线消费（见 media_kit_video 的 AndroidVideoController），
  /// swap 根本不等 vsync —— 这个前提不成立，display-resample 里「按显示刷新率
  /// 推算每帧应该显示在什么时刻」就变成瞎猜。
  ///
  /// mpv 手册同一段还写明两点，与用户报告的症状逐条对上：
  ///  * display-* 模式下「播放被打断（如切全屏/改窗口大小）时会**跳掉本该显示的
  ///    帧**」—— 这就是「卡顿时进度条自己从 00:03 走到 00:05、恢复后内容被略过」；
  ///  * 「**行为取决于 VO 和系统的音视频驱动**」，且刷新率测不准时会自动退回
  ///    audio。
  ///
  /// 同类症状在 mpv-android#307 有完整记录：display-resample + 硬解在 Android
  /// 120Hz 屏上持续掉帧/错时帧，**切到 `--video-sync=audio` 立刻平滑**。
  /// mpv 上游默认本来就是 `audio`，桌面端继续沿用 display-resample。
  static String get videoSync => _setting.get(
    SettingBoxKey.videoSync,
    defaultValue: Platform.isAndroid ? 'audio' : 'display-resample',
  );

  static String get autosync => _setting.get(
    SettingBoxKey.autosync,
    defaultValue: Platform.isAndroid ? '30' : '0',
  );

  static CDNService get defaultCDNService {
    if (_setting.get(SettingBoxKey.CDNService) case final String cdnName) {
      return CDNService.values.byName(cdnName);
    }
    return CDNService.backupUrl;
  }

  static String? get customCDNUrl {
    final value = _setting.get(SettingBoxKey.customCDNUrl);
    return value is String && value.isNotEmpty ? value : null;
  }

  /// 线路地区（用户手动指定的那份）。[CdnRegion.auto] 表示交给自动识别。
  ///
  /// 这个值决定取流时**要不要优先挑海外直链**：大陆用户走 B 站按 IP 的就近
  /// 结果最快，海外用户则必须走海外节点（大陆镜像对境外常被限速到 100KB/s
  /// 上下）。默认自动识别，识别结果见 `CdnRegionResolver.detected`。
  static CdnRegion get cdnRegion =>
      CdnRegion.fromName(_setting.get(SettingBoxKey.cdnRegion)) ??
      CdnRegion.auto;

  static set cdnRegion(CdnRegion value) =>
      _setting.put(SettingBoxKey.cdnRegion, value.name);

  static String get banWordForRecommend =>
      _setting.get(SettingBoxKey.banWordForRecommend, defaultValue: '');

  static String get banWordForRecommendUpName =>
      _setting.get(SettingBoxKey.banWordForRecommendUpName, defaultValue: '');

  static String get banWordForReply =>
      _setting.get(SettingBoxKey.banWordForReply, defaultValue: '');

  static String get banWordForReplyUpName =>
      _setting.get(SettingBoxKey.banWordForReplyUpName, defaultValue: '');

  static String get banWordForZone =>
      _setting.get(SettingBoxKey.banWordForZone, defaultValue: '');

  static bool get appRcmd =>
      _setting.get(SettingBoxKey.appRcmd, defaultValue: true);

  /// 推荐流模式，首次读取时从旧 key appRcmd 迁移
  static RcmdMode get rcmdMode {
    final index = _setting.get(SettingBoxKey.rcmdMode);
    if (index != null) {
      return RcmdMode.values.elementAtOrNull(index) ?? RcmdMode.app;
    }
    // 旧版迁移：appRcmd true→App, false→Web
    return appRcmd ? RcmdMode.app : RcmdMode.web;
  }

  static bool get removeBlockedRcmd =>
      _setting.get(SettingBoxKey.removeBlockedRcmd, defaultValue: false);

  static int get rcmdLoadLimit {
    final value = _setting.get(SettingBoxKey.rcmdLoadLimit);
    return value is int && value > 0 ? value : 0;
  }

  static Future<void> setRcmdLoadLimit(int value) =>
      _setting.put(SettingBoxKey.rcmdLoadLimit, value > 0 ? value : 0);

  static String get systemProxyHost =>
      _setting.get(SettingBoxKey.systemProxyHost, defaultValue: '');

  static String get systemProxyPort =>
      _setting.get(SettingBoxKey.systemProxyPort, defaultValue: '');

  static DynamicsTabType get defaultDynamicType =>
      DynamicsTabType.values[defaultDynamicTypeIndex];

  static int get defaultDynamicTypeIndex => _setting.get(
    SettingBoxKey.defaultDynamicType,
    defaultValue: DynamicsTabType.all.index,
  );

  static bool get showDynInteraction =>
      _setting.get(SettingBoxKey.showDynInteraction, defaultValue: true);

  static double get blockLimit =>
      _setting.get(SettingBoxKey.blockLimit, defaultValue: 0.0);

  static double get refreshDisplacement => _setting.get(
    SettingBoxKey.refreshDisplacement,
    defaultValue: PlatformUtils.isMobile ? 20.0 : 40.0,
  );

  static String get blockUserID {
    String? blockUserID = _setting.get(SettingBoxKey.blockUserID);
    if (blockUserID == null || blockUserID.isEmpty) {
      blockUserID = Digest(List.generate(16, (_) => Utils.random.nextInt(256)))
          .toString();
      _setting.put(SettingBoxKey.blockUserID, blockUserID);
    }
    return blockUserID;
  }

  static bool get blockToast =>
      _setting.get(SettingBoxKey.blockToast, defaultValue: true);

  static bool get blockSkipWhenSeekIntoSegment => _setting.get(
    SettingBoxKey.blockSkipWhenSeekIntoSegment,
    defaultValue: false,
  );

  static String get blockServer {
    final raw = _setting.get(SettingBoxKey.blockServer);
    if (raw is! String || raw.trim().isEmpty) {
      return SponsorBlockApi.server;
    }
    final normalized = SponsorBlockServerStore.normalizeUrl(raw);
    if (normalized == null ||
        SponsorBlockServerStore.isLegacyDefaultServer(normalized)) {
      // 原 bsbsb.top 已停服，清理旧默认值使其跟随当前默认主站
      _setting.delete(SettingBoxKey.blockServer);
      return SponsorBlockApi.server;
    }
    if (normalized != raw) {
      _setting.put(SettingBoxKey.blockServer, normalized);
    }
    return normalized;
  }

  static bool get blockTrack =>
      _setting.get(SettingBoxKey.blockTrack, defaultValue: !kDebugMode);

  static bool get checkDynamic =>
      _setting.get(SettingBoxKey.checkDynamic, defaultValue: true);

  static int get dynamicPeriod =>
      _setting.get(SettingBoxKey.dynamicPeriod, defaultValue: 5);

  static FlexSchemeVariant get schemeVariant =>
      FlexSchemeVariant.values[_setting.get(
        SettingBoxKey.schemeVariant,
        defaultValue: FlexSchemeVariant.material3Legacy.index,
      )];

  static double get danmakuFontScaleFS => _setting.get(
    SettingBoxKey.danmakuFontScaleFS,
    defaultValue: PlatformUtils.isMobile ? 1.2 : 1.7,
  );

  static bool get danmakuMassiveMode =>
      _setting.get(SettingBoxKey.danmakuMassiveMode, defaultValue: false);

  static bool get danmakuFixedV =>
      _setting.get(SettingBoxKey.danmakuFixedV, defaultValue: false);

  static bool get danmakuStatic2Scroll =>
      _setting.get(SettingBoxKey.danmakuStatic2Scroll, defaultValue: false);

  static double get subtitleFontScale =>
      _setting.get(SettingBoxKey.subtitleFontScale, defaultValue: 1.0);

  static double get subtitleFontScaleFS =>
      _setting.get(SettingBoxKey.subtitleFontScaleFS, defaultValue: 1.5);

  static bool get showViewPoints =>
      _setting.get(SettingBoxKey.showViewPoints, defaultValue: true);

  static bool get showViewPointsOverlay =>
      _setting.get(SettingBoxKey.showViewPointsOverlay, defaultValue: true);

  static bool get showRelatedVideo =>
      _setting.get(SettingBoxKey.showRelatedVideo, defaultValue: true);

  static bool get showVideoReply =>
      _setting.get(SettingBoxKey.showVideoReply, defaultValue: true);

  static bool get showBangumiReply =>
      _setting.get(SettingBoxKey.showBangumiReply, defaultValue: true);

  static bool get alwaysExpandIntroPanel =>
      _setting.get(SettingBoxKey.alwaysExpandIntroPanel, defaultValue: false);

  static bool get expandIntroPanelH =>
      _setting.get(SettingBoxKey.expandIntroPanelH, defaultValue: false);

  static bool get horizontalSeasonPanel => _setting.get(
    SettingBoxKey.horizontalSeasonPanel,
    defaultValue: horizontalScreen,
  );

  static bool get horizontalMemberPage => _setting.get(
    SettingBoxKey.horizontalMemberPage,
    defaultValue: horizontalScreen,
  );

  static int? get replyLengthLimit {
    int length = _setting.get(SettingBoxKey.replyLengthLimit, defaultValue: 6);
    if (length <= 0) {
      return null;
    }
    return length;
  }

  static int get defaultPicQa =>
      _setting.get(SettingBoxKey.defaultPicQa, defaultValue: 10);

  static double get danmakuLineHeight =>
      _setting.get(SettingBoxKey.danmakuLineHeight, defaultValue: 1.6);

  static bool get showArgueMsg =>
      _setting.get(SettingBoxKey.showArgueMsg, defaultValue: true);

  static bool get reverseFromFirst =>
      _setting.get(SettingBoxKey.reverseFromFirst, defaultValue: true);

  static int get subtitlePaddingH =>
      _setting.get(SettingBoxKey.subtitlePaddingH, defaultValue: 24);

  static int get subtitlePaddingB =>
      _setting.get(SettingBoxKey.subtitlePaddingB, defaultValue: 24);

  static double get subtitleBgOpacity =>
      _setting.get(SettingBoxKey.subtitleBgOpacity, defaultValue: 0.67);

  static double get subtitleStrokeWidth =>
      _setting.get(SettingBoxKey.subtitleStrokeWidth, defaultValue: 2.0);

  static int get subtitleFontWeight =>
      _setting.get(SettingBoxKey.subtitleFontWeight, defaultValue: 5);

  // 副字幕默认小一号(80%/全屏120%),其余默认同主字幕
  static double get subtitleSecondaryFontScale =>
      _setting.get(SettingBoxKey.subtitleSecondaryFontScale, defaultValue: 0.8);

  static double get subtitleSecondaryFontScaleFS => _setting.get(
    SettingBoxKey.subtitleSecondaryFontScaleFS,
    defaultValue: 1.1,
  );

  static double get subtitleSecondaryBgOpacity => _setting.get(
    SettingBoxKey.subtitleSecondaryBgOpacity,
    defaultValue: 0.67,
  );

  static double get subtitleSecondaryStrokeWidth => _setting.get(
    SettingBoxKey.subtitleSecondaryStrokeWidth,
    defaultValue: 2.0,
  );

  static int get subtitleSecondaryFontWeight =>
      _setting.get(SettingBoxKey.subtitleSecondaryFontWeight, defaultValue: 5);

  static double get subtitleSecondarySpacing =>
      _setting.get(SettingBoxKey.subtitleSecondarySpacing, defaultValue: 4.0);

  static bool get badCertificateCallback =>
      _setting.get(SettingBoxKey.badCertificateCallback, defaultValue: false);

  static bool get continuePlayingPart =>
      _setting.get(SettingBoxKey.continuePlayingPart, defaultValue: true);

  static bool get cdnSpeedTest =>
      _setting.get(SettingBoxKey.cdnSpeedTest, defaultValue: true);

  static bool get autoUpdate =>
      _setting.get(SettingBoxKey.autoUpdate, defaultValue: true);

  static bool get preReleaseUpdate =>
      _setting.get(SettingBoxKey.preReleaseUpdate, defaultValue: false);

  static String get skipVersion =>
      _setting.get(SettingBoxKey.skipVersion, defaultValue: '');

  static bool get horizontalPreview =>
      _setting.get(SettingBoxKey.horizontalPreview, defaultValue: false);

  static bool get openInBrowser =>
      _setting.get(SettingBoxKey.openInBrowser, defaultValue: false);

  static bool get savedRcmdTip =>
      _setting.get(SettingBoxKey.savedRcmdTip, defaultValue: true);

  static bool get showVipDanmaku =>
      _setting.get(SettingBoxKey.showVipDanmaku, defaultValue: true);

  static bool get mergeDanmaku =>
      _setting.get(SettingBoxKey.mergeDanmaku, defaultValue: false);

  static int get mergeDanmakuWindowSeconds =>
      _setting.get(SettingBoxKey.mergeDanmakuWindowSeconds, defaultValue: 20);

  static int get mergeDanmakuMaxDistance =>
      _setting.get(SettingBoxKey.mergeDanmakuMaxDistance, defaultValue: 5);

  static int get mergeDanmakuMaxCosine =>
      _setting.get(SettingBoxKey.mergeDanmakuMaxCosine, defaultValue: 45);

  static int get mergeDanmakuRepresentativePercent => _setting.get(
    SettingBoxKey.mergeDanmakuRepresentativePercent,
    defaultValue: 20,
  );

  static bool get mergeDanmakuUsePinyin =>
      _setting.get(SettingBoxKey.mergeDanmakuUsePinyin, defaultValue: true);

  static bool get mergeDanmakuCrossMode =>
      _setting.get(SettingBoxKey.mergeDanmakuCrossMode, defaultValue: false);

  static bool get mergeDanmakuSkipSubtitle =>
      _setting.get(SettingBoxKey.mergeDanmakuSkipSubtitle, defaultValue: true);

  static bool get mergeDanmakuSkipAdvanced =>
      _setting.get(SettingBoxKey.mergeDanmakuSkipAdvanced, defaultValue: true);

  static bool get mergeDanmakuSkipBottom =>
      _setting.get(SettingBoxKey.mergeDanmakuSkipBottom, defaultValue: false);

  static int get mergeDanmakuMarkPosition =>
      _setting.get(SettingBoxKey.mergeDanmakuMarkPosition, defaultValue: 2);

  static int get mergeDanmakuMarkThreshold =>
      _setting.get(SettingBoxKey.mergeDanmakuMarkThreshold, defaultValue: 1);

  static bool get danmakuEnlarge =>
      _setting.get(SettingBoxKey.danmakuEnlarge, defaultValue: true);

  static int get danmakuEnlargeThreshold =>
      _setting.get(SettingBoxKey.danmakuEnlargeThreshold, defaultValue: 7);

  static int get danmakuEnlargeLogBase =>
      _setting.get(SettingBoxKey.danmakuEnlargeLogBase, defaultValue: 7);

  static bool get showHotRcmd =>
      _setting.get(SettingBoxKey.showHotRcmd, defaultValue: false);

  static bool get mixWithOthers =>
      _setting.get(SettingBoxKey.mixWithOthers, defaultValue: false);

  static String get audioNormalization =>
      _setting.get(SettingBoxKey.audioNormalization, defaultValue: '0');

  static String get fallbackNormalization =>
      _setting.get(SettingBoxKey.fallbackNormalization, defaultValue: '0');

  static SuperResolutionType get superResolutionType {
    SuperResolutionType? superResolutionType;
    final index = _setting.get(SettingBoxKey.superResolutionType);
    if (index != null) {
      superResolutionType = SuperResolutionType.values.elementAtOrNull(index);
    }
    return superResolutionType ?? SuperResolutionType.disable;
  }

  static bool get preInitPlayer =>
      _setting.get(SettingBoxKey.preInitPlayer, defaultValue: false);

  static bool get mainTabBarView =>
      _setting.get(SettingBoxKey.mainTabBarView, defaultValue: false);

  static bool get searchSuggestion =>
      _setting.get(SettingBoxKey.searchSuggestion, defaultValue: true);

  static bool get showDecorate =>
      _setting.get(SettingBoxKey.showDecorate, defaultValue: true);

  static bool get showMedal =>
      _setting.get(SettingBoxKey.showMedal, defaultValue: true);

  static bool get showCacheBtn =>
      _setting.get(SettingBoxKey.showCacheBtn, defaultValue: true);

  static bool get showRcmdReason =>
      _setting.get(SettingBoxKey.showRcmdReason, defaultValue: true);

  static bool get enableLivePhoto =>
      _setting.get(SettingBoxKey.enableLivePhoto, defaultValue: true);

  static MediaProbeMode get mediaProbeMode {
    final index = _setting.get(SettingBoxKey.mediaProbeMode);
    if (index is int) {
      return MediaProbeMode.values.elementAtOrNull(index) ??
          MediaProbeMode.viewerOnly;
    }
    return MediaProbeMode.viewerOnly;
  }

  static bool get livePhotoAutoPlay =>
      _setting.get(SettingBoxKey.livePhotoAutoPlay, defaultValue: false);

  static bool get enableHdrImageRender =>
      _setting.get(SettingBoxKey.enableHdrImageRender, defaultValue: true);

  static bool get preserveMediaMetadataOnUpload => _setting.get(
    SettingBoxKey.preserveMediaMetadataOnUpload,
    defaultValue: true,
  );

  static bool get showSeekPreview =>
      _setting.get(SettingBoxKey.showSeekPreview, defaultValue: true);

  static DmChartSource get dmChartSource {
    final index = _setting.get(SettingBoxKey.dmChartSource);
    if (index is int) {
      return DmChartSource.values.elementAtOrNull(index) ??
          DmChartSource.disabled;
    }
    // Backward compatibility with the old boolean switch.
    return showDmChart ? DmChartSource.officialFirst : DmChartSource.disabled;
  }

  static bool get showDmChart =>
      _setting.get(SettingBoxKey.showDmChart, defaultValue: false);

  static bool get enableCommAntifraud =>
      _setting.get(SettingBoxKey.enableCommAntifraud, defaultValue: false);

  static bool get biliSendCommAntifraud =>
      Platform.isAndroid &&
      _setting.get(SettingBoxKey.biliSendCommAntifraud, defaultValue: false);

  static bool get enableCreateDynAntifraud =>
      _setting.get(SettingBoxKey.enableCreateDynAntifraud, defaultValue: false);

  static bool get coinWithLike =>
      _setting.get(SettingBoxKey.coinWithLike, defaultValue: false);

  static bool get isPureBlackTheme =>
      _setting.get(SettingBoxKey.isPureBlackTheme, defaultValue: false);

  static bool get antiGoodsDyn =>
      _setting.get(SettingBoxKey.antiGoodsDyn, defaultValue: false);

  static bool get removeBlockedDyn =>
      _setting.get(SettingBoxKey.removeBlockedDyn, defaultValue: false);

  static bool get removeOnlyFansVideoDyn =>
      _setting.get(SettingBoxKey.removeOnlyFansVideoDyn, defaultValue: false);

  static bool get removeDynVideoDyn =>
      _setting.get(SettingBoxKey.removeDynVideoDyn, defaultValue: false);

  static bool get blockAtOnlyReply =>
      _setting.get(SettingBoxKey.blockAtOnlyReply, defaultValue: false);

  static int? get blockReplyAtCount =>
      _setting.get(SettingBoxKey.blockReplyAtCount);

  static bool get antiGoodsReply =>
      _setting.get(SettingBoxKey.antiGoodsReply, defaultValue: false);

  static int get replyMinLevel =>
      _setting.get(SettingBoxKey.replyMinLevel, defaultValue: 0);

  static set replyMinLevel(int v) =>
      _setting.put(SettingBoxKey.replyMinLevel, v);

  static bool get keepUpOwnerReply =>
      _setting.get(SettingBoxKey.keepUpOwnerReply, defaultValue: true);

  static bool get keepUpTopReply =>
      _setting.get(SettingBoxKey.keepUpTopReply, defaultValue: true);

  static bool get keepUpLikeReply =>
      _setting.get(SettingBoxKey.keepUpLikeReply, defaultValue: false);

  static bool get keepUpReplyReply =>
      _setting.get(SettingBoxKey.keepUpReplyReply, defaultValue: false);

  static bool get expandDynLivePanel =>
      _setting.get(SettingBoxKey.expandDynLivePanel, defaultValue: false);

  static bool get slideDismissReplyPage => _setting.get(
    SettingBoxKey.slideDismissReplyPage,
    defaultValue: Platform.isIOS,
  );

  static bool get showFSActionItem =>
      _setting.get(SettingBoxKey.showFSActionItem, defaultValue: true);

  static bool get hasFullscreenLayout =>
      _setting.containsKey(SettingBoxKey.fullscreenLayout);

  static FullscreenLayout get fullscreenLayout {
    final legacy = FullscreenLayout.legacy(
      isMobile: PlatformUtils.isMobile,
      showActions: showFSActionItem,
      showLock: showFsLockBtn,
      showScreenshot: showFsScreenshotBtn,
      lockOnRight: showFsLockBtnRight,
      showBattery: showBatteryLevel,
      showOnline: enableOnlineTotal,

    );
    return FullscreenLayout.fromJson(
      _setting.get(SettingBoxKey.fullscreenLayout),
      fallback: hasFullscreenLayout
          ? FullscreenLayout.defaults(isMobile: PlatformUtils.isMobile)
          : legacy,
    );
  }

  static Future<void> saveFullscreenLayout(FullscreenLayout layout) =>
      _setting.put(SettingBoxKey.fullscreenLayout, layout.toJson());

  static bool get enableShrinkVideoSize =>
      _setting.get(SettingBoxKey.enableShrinkVideoSize, defaultValue: true);

  static bool get enablePinchRotate =>
      _setting.get(SettingBoxKey.enablePinchRotate, defaultValue: true);

  static bool get showDynActionBar =>
      _setting.get(SettingBoxKey.showDynActionBar, defaultValue: true);

  static bool get darkVideoPage =>
      _setting.get(SettingBoxKey.darkVideoPage, defaultValue: false);

  static bool get enableSlideVolumeBrightness => _setting.get(
    SettingBoxKey.enableSlideVolumeBrightness,
    defaultValue: true,
  );

  /// 桌面端是否显示「刷新」悬浮按钮（推荐页等）。
  static bool get showRefreshFAB =>
      _setting.get(SettingBoxKey.showRefreshFAB, defaultValue: true);

  static int get foldDepth =>
      _setting.get(SettingBoxKey.foldDepth, defaultValue: 0);

  static bool get autoWearMedal =>
      _setting.get(SettingBoxKey.autoWearMedal, defaultValue: false);

  /// 侧边栏/平板抽屉是否隐藏文字标签（只留图标）。
  static bool get hideSideBarLabel =>
      _setting.get(SettingBoxKey.hideSideBarLabel, defaultValue: false);

  /// 滚轮调节音量（桌面端）。3.8.12 起可关。
  static bool get enableScrollVolume =>
      _setting.get(SettingBoxKey.enableScrollVolume, defaultValue: true);

  static bool get enableSlideFS =>
      _setting.get(SettingBoxKey.enableSlideFS, defaultValue: true);

  static int get retryCount =>
      _setting.get(SettingBoxKey.retryCount, defaultValue: 2);

  static int get retryDelay =>
      _setting.get(SettingBoxKey.retryDelay, defaultValue: 500);

  static int get liveQuality => _setting.get(
    SettingBoxKey.liveQuality,
    defaultValue: LiveQuality.origin.code,
  );

  static int get liveQualityCellular => _setting.get(
    SettingBoxKey.liveQualityCellular,
    defaultValue: LiveQuality.superHD.code,
  );

  static FontWeight get appFontWeight {
    // TODO: remove next 2 version
    const appFontWeightV1 = 'appFontWeight';
    final int? valV1 = _setting.get(appFontWeightV1);
    if (valV1 != null) {
      _setting.delete(appFontWeightV1);
      if (valV1 == -1) {
        return .normal;
      } else {
        _setting.put(SettingBoxKey.appFontWeightV2, valV1);
        return .values[valV1];
      }
    }

    final int? val = _setting.get(SettingBoxKey.appFontWeightV2);
    if (val == null) {
      return .normal;
    }
    return .values[val];
  }

  static bool get showImageViewProgress =>
      _setting.get(SettingBoxKey.showImageViewProgress, defaultValue: true);

  static String? get customFontPath =>
      _setting.get(SettingBoxKey.customFontPath);

  static String? get customFontFamily {
    final value = _setting.get(
      SettingBoxKey.customFontFamily,
      defaultValue: '',
    );
    return value is String && value.isNotEmpty ? value : null;
  }

  static String? get customFontName {
    final value = _setting.get(SettingBoxKey.customFontName, defaultValue: '');
    return value is String && value.isNotEmpty ? value : null;
  }

  static DanmakuFontSyncMode get danmakuFontSyncMode =>
      DanmakuFontSyncMode.values[_setting.get(
        SettingBoxKey.danmakuFontSyncMode,
        defaultValue: DanmakuFontSyncMode.global.index,
      )];

  static bool get enableCustomDanmakuFont =>
      _setting.get(SettingBoxKey.enableCustomDanmakuFont, defaultValue: true);

  static String? get customDanmakuFontPath =>
      _setting.get(SettingBoxKey.customDanmakuFontPath);

  static String? get customDanmakuFontFamily {
    final value = _setting.get(
      SettingBoxKey.customDanmakuFontFamily,
      defaultValue: '',
    );
    return value is String && value.isNotEmpty ? value : null;
  }

  static String? get customDanmakuFontName {
    final value = _setting.get(
      SettingBoxKey.customDanmakuFontName,
      defaultValue: '',
    );
    return value is String && value.isNotEmpty ? value : null;
  }

  static bool get enableDragSubtitle =>
      _setting.get(SettingBoxKey.enableDragSubtitle, defaultValue: false);

  static int get fastForBackwardDuration =>
      _setting.get(SettingBoxKey.fastForBackwardDuration, defaultValue: 10);

  static bool get recordSearchHistory =>
      _setting.get(SettingBoxKey.recordSearchHistory, defaultValue: true);

  static String get webdavUri =>
      _setting.get(SettingBoxKey.webdavUri, defaultValue: '');

  static String get webdavUsername =>
      _setting.get(SettingBoxKey.webdavUsername, defaultValue: '');

  static String get webdavPassword =>
      _setting.get(SettingBoxKey.webdavPassword, defaultValue: '');

  static String get webdavDirectory =>
      _setting.get(SettingBoxKey.webdavDirectory, defaultValue: '/');

  static bool get showPgcTimeline =>
      _setting.get(SettingBoxKey.showPgcTimeline, defaultValue: true);

  static num get maxCacheSize =>
      _setting.get(SettingBoxKey.maxCacheSize) ?? 1 << 30;

  /// 图片缓存自定义目录；为空表示使用默认（应用数据目录下的
  /// cached_network_image_ce）。仅桌面端生效。
  static String? get imageCachePath =>
      _setting.get(SettingBoxKey.imageCachePath);

  static Future<void> setImageCachePath(String? value) async {
    if (value == null || value.isEmpty) {
      await _setting.delete(SettingBoxKey.imageCachePath);
      return;
    }
    await _setting.put(SettingBoxKey.imageCachePath, value);
  }

  static bool get optTabletNav =>
      _setting.get(SettingBoxKey.optTabletNav, defaultValue: true);

  static bool get horizontalScreen {
    // 回滾遷移：修復 v3.13.4~v3.13.11 在 Android 手機上強制開啟 horizontalScreen
    // 導致播放頁/直播間變成平板分欄而非自動橫屏全屏的問題（只回滾一次，後續尊重用戶手動選擇）。
    if (Platform.isAndroid &&
        !DeviceUtils.isTablet &&
        _setting.get(SettingBoxKey.phoneHorizontalMigrated) == true &&
        _setting.get(SettingBoxKey.phoneHorizontalRestored) != true) {
      _setting
        ..put(SettingBoxKey.horizontalScreen, false)
        ..put(SettingBoxKey.phoneHorizontalRestored, true);
      return false;
    }
    bool? horizontalScreen = _setting.get(SettingBoxKey.horizontalScreen);
    if (horizontalScreen == null) {
      final defaultEnabled = DeviceUtils.isTablet;
      _setting.put(SettingBoxKey.horizontalScreen, defaultEnabled);
      return defaultEnabled;
    }
    return horizontalScreen;
  }

  static String get banWordForDyn =>
      _setting.get(SettingBoxKey.banWordForDyn, defaultValue: '');

  /// 解析关键词存储串，返回列表项。
  /// 支持旧格式（`|` 分隔）与新格式（`\n` 分隔）。
  static List<String> parseBanWordItems(String stored) {
    if (stored.isEmpty) return [];
    // 不含换行但含 `|`：可能是旧格式的多关键词，也可能是用户手写的一条正则
    if (!stored.contains('\n') && stored.contains('|')) {
      final parts = stored
          .split('|')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length > 1) {
        final hasComplexRegex = parts.any(
          (p) =>
              p.contains('(') ||
              p.contains('[') ||
              p.contains('{') ||
              p.contains('\\') ||
              p.contains('^') ||
              p.contains('\$'),
        );
        // 含正则语法时整串视作一条正则，不拆
        if (hasComplexRegex) return [stored];
      } else {
        return [stored];
      }
      return parts;
    }
    return stored
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// 逐项编译关键词为独立正则，命中任一即过滤。
  /// 单项非法时只跳过该项，不影响同列表其他项。
  static List<RegExp> compileBanWord(String stored) {
    final rules = <RegExp>[];
    for (final item in parseBanWordItems(stored)) {
      try {
        rules.add(RegExp(item, caseSensitive: false));
      } on FormatException catch (e) {
        debugPrint('Invalid ban word pattern ignored: $item ($e)');
      }
    }
    return rules;
  }

  /// 单项是否可以编译为正则，与 [compileBanWord] 使用同一套选项。
  static bool isBanWordPatternValid(String pattern) {
    try {
      RegExp(pattern, caseSensitive: false);
      return true;
    } on FormatException {
      return false;
    }
  }

  static bool get enableLog =>
      _setting.get(SettingBoxKey.enableLog, defaultValue: true);

  static bool get disableAudioCDN =>
      _setting.get(SettingBoxKey.disableAudioCDN, defaultValue: false);

  static int get minDurationForRcmd =>
      _setting.get(SettingBoxKey.minDurationForRcmd, defaultValue: 0);

  static int get minPlayForRcmd =>
      _setting.get(SettingBoxKey.minPlayForRcmd, defaultValue: 0);

  static int get minLikeRatioForRecommend =>
      _setting.get(SettingBoxKey.minLikeRatioForRecommend, defaultValue: 0);

  static bool get exemptFilterForFollowed =>
      _setting.get(SettingBoxKey.exemptFilterForFollowed, defaultValue: true);

  static bool get applyFilterToRelatedVideos => _setting.get(
    SettingBoxKey.applyFilterToRelatedVideos,
    defaultValue: true,
  );

  static bool get applyFilterToHotVideos =>
      _setting.get(SettingBoxKey.applyFilterToHotVideos, defaultValue: false);

  static bool get applyFilterToRankVideos =>
      _setting.get(SettingBoxKey.applyFilterToRankVideos, defaultValue: false);

  static bool get applyFilterToSearch =>
      _setting.get(SettingBoxKey.applyFilterToSearch, defaultValue: false);

  static bool get enableBackgroundPlay =>
      _setting.get(SettingBoxKey.enableBackgroundPlay, defaultValue: true);

  static bool get disableLikeMsg =>
      _setting.get(SettingBoxKey.disableLikeMsg, defaultValue: false);

  static bool get enableWordRe =>
      _setting.get(SettingBoxKey.enableWordRe, defaultValue: false);

  static bool get autoExitFullscreen =>
      _setting.get(SettingBoxKey.enableAutoExit, defaultValue: true);

  static bool get autoPlayEnable =>
      _setting.get(SettingBoxKey.autoPlayEnable, defaultValue: false);

  static bool get pipNoDanmaku =>
      _setting.get(SettingBoxKey.pipNoDanmaku, defaultValue: false);

  static bool get enableVerticalExpand =>
      _setting.get(SettingBoxKey.enableVerticalExpand, defaultValue: false);

  static double get defaultTextScale =>
      _setting.get(SettingBoxKey.defaultTextScale, defaultValue: 1.0);

  static double get uiScale =>
      _setting.get(SettingBoxKey.uiScale, defaultValue: 1.0);

  static bool get dynamicsWaterfallFlow => _setting.get(
    SettingBoxKey.dynamicsWaterfallFlow,
    defaultValue: horizontalScreen,
  );

  static bool get hideTopBar => _setting.get(
    SettingBoxKey.hideTopBar,
    defaultValue: PlatformUtils.isMobile,
  );

  static bool get hideBottomBar => _setting.get(
    SettingBoxKey.hideBottomBar,
    defaultValue: true,
  );

  static BarHideType get barHideType =>
      BarHideType.values[_setting.get(
        SettingBoxKey.barHideType,
        defaultValue: BarHideType.sync.index,
      )];

  static bool get enableSearchWord =>
      _setting.get(SettingBoxKey.enableSearchWord, defaultValue: false);

  static bool get useSideBar =>
      _setting.get(SettingBoxKey.useSideBar, defaultValue: false);

  static bool get autoSideBar =>
      _setting.get(SettingBoxKey.autoSideBar, defaultValue: false);

  static double get sideBarThreshold =>
      (_setting.get(SettingBoxKey.sideBarThreshold, defaultValue: 600.0) as num)
          .toDouble();

  static bool get dynamicsShowAllFollowedUp => _setting.get(
    SettingBoxKey.dynamicsShowAllFollowedUp,
    defaultValue: false,
  );

  static bool get dynamicsShowSelfUp =>
      _setting.get(SettingBoxKey.dynamicsShowSelfUp, defaultValue: true);

  static bool get enableShowDanmaku =>
      _setting.get(SettingBoxKey.enableShowDanmaku, defaultValue: true);

  static bool get enableShowLiveDanmaku =>
      _setting.get(SettingBoxKey.enableShowLiveDanmaku, defaultValue: true);

  static bool get enableQuickFav =>
      _setting.get(SettingBoxKey.enableQuickFav, defaultValue: false);

  static bool get p1080 =>
      _setting.get(SettingBoxKey.p1080, defaultValue: true);

  /// 调色板种子色下标。
  ///
  /// 收口到合法区间：这个值会被直接拿去索引 [colorThemeTypes]，而色表皮过
  /// 好几次（删过重复色），历史值可能越界 —— 越界就是 RangeError + 启动白屏。
  static int get customColor {
    final v = _setting.get(SettingBoxKey.customColor, defaultValue: 0);
    if (v is! int) return 0;
    return (v >= 0 && v < colorThemeTypes.length) ? v : 0;
  }

  static bool get dynamicColor =>
      !Platform.isIOS &&
      _setting.get(SettingBoxKey.dynamicColor, defaultValue: false);

  /// 色彩自動輪換：默認開啟（若舊用戶已顯式開啟了動態取色且未手動設置過
  /// 本開關，則保持關閉以免覆蓋其既有選擇）。
  static bool get autoColorRotation {
    if (_setting.containsKey(SettingBoxKey.autoColorRotation)) {
      return _setting.get(SettingBoxKey.autoColorRotation, defaultValue: true)
          as bool;
    }
    if (!Platform.isIOS &&
        _setting.get(SettingBoxKey.dynamicColor, defaultValue: false) == true) {
      return false;
    }
    return true;
  }

  static int get autoColorRotationSteps {
    final v = _setting.get(
      SettingBoxKey.autoColorRotationSteps,
      defaultValue: 50,
    );
    if (v is! int) return 50;
    return v.clamp(1, 100);
  }

  static bool get autoColorRotationNeverRepeat => _setting.get(
    SettingBoxKey.autoColorRotationNeverRepeat,
    defaultValue: false,
  );

  static double? get autoColorRotationBaseHue {
    final v = _setting.get(SettingBoxKey.autoColorRotationBaseHue);
    if (v is num && v.isFinite) return v.toDouble();
    return null;
  }

  static int get autoColorRotationStepIndex {
    final v = _setting.get(
      SettingBoxKey.autoColorRotationStepIndex,
      defaultValue: 0,
    );
    if (v is! int || v < 0) return 0;
    return v;
  }

  static bool get autoColorRotationInitialized => _setting.get(
    SettingBoxKey.autoColorRotationInitialized,
    defaultValue: false,
  );

  static bool get enableSystemProxy =>
      _setting.get(SettingBoxKey.enableSystemProxy, defaultValue: false);

  /// HTTP/2 多路复用：海外高 RTT 下，HTTP/1.1 的每个并发请求都要单独建连
  /// （TCP+TLS 握手 2~3 个 RTT），官方 APP 的请求全部走 HTTP/2 长连接复用——
  /// 这是海外「评论/首页/动态全领域都慢」的最大单一原因，因此默认开启。
  /// 已显式关闭过的用户设置不受影响。
  static bool get enableHttp2 =>
      _setting.get(SettingBoxKey.enableHttp2, defaultValue: true);

  static ReplySortType get replySortType =>
      ReplySortType.values[_setting.get(
        SettingBoxKey.replySortType,
        defaultValue: ReplySortType.hot.index,
      )];

  static ReplySortType get reply2SortType =>
      ReplySortType.values[_setting.get(
        SettingBoxKey.reply2SortType,
        defaultValue: ReplySortType.time.index,
      )];

  static DynamicBadgeMode get dynamicBadgeMode =>
      DynamicBadgeMode.values[_setting.get(
        SettingBoxKey.dynamicBadgeMode,
        defaultValue: DynamicBadgeMode.number.index,
      )];

  static bool get enableMYBar =>
      _setting.get(SettingBoxKey.enableMYBar, defaultValue: true);

  static bool get enableGradientBg =>
      _setting.get(SettingBoxKey.enableGradientBg, defaultValue: false);

  static Transition get pageTransition =>
      Transition.values[_setting.get(
        SettingBoxKey.pageTransition,
        defaultValue: Transition.native.index,
      )];

  static bool get enableQuickDouble =>
      _setting.get(SettingBoxKey.enableQuickDouble, defaultValue: true);

  static bool get fullScreenGestureReverse =>
      _setting.get(SettingBoxKey.fullScreenGestureReverse, defaultValue: false);

  static bool get autoPiP =>
      _setting.get(SettingBoxKey.autoPiP, defaultValue: false);

  static bool get enableInAppPip =>
      _setting.get(SettingBoxKey.enableInAppPip, defaultValue: true);

  static bool get enableInAppPipToSystemPip =>
      _setting.get(SettingBoxKey.enableInAppPipToSystemPip, defaultValue: true);

  static bool get enableSponsorBlock =>
      _setting.get(SettingBoxKey.enableSponsorBlock, defaultValue: false);

  static bool get enableHA =>
      _setting.get(SettingBoxKey.enableHA, defaultValue: true);

  static Set<int> get danmakuBlockType => Set<int>.from(
    _setting.get(SettingBoxKey.danmakuBlockType, defaultValue: const <int>{}),
  );

  static int get danmakuWeight =>
      _setting.get(SettingBoxKey.danmakuWeight, defaultValue: 0);

  static bool get danmakuFilterEnabled =>
      _setting.get(SettingBoxKey.danmakuFilterEnabled, defaultValue: true);

  static Future<void> saveDanmakuFilterEnabled(bool value) =>
      _setting.put(SettingBoxKey.danmakuFilterEnabled, value);

  static double get danmakuShowArea =>
      _setting.get(SettingBoxKey.danmakuShowArea, defaultValue: 0.5);

  static double get danmakuOpacity =>
      _setting.get(SettingBoxKey.danmakuOpacity, defaultValue: 1.0);

  static double get danmakuFontScale => _setting.get(
    SettingBoxKey.danmakuFontScale,
    defaultValue: PlatformUtils.isMobile ? 1.0 : 1.4,
  );

  static double get danmakuDuration =>
      _setting.get(SettingBoxKey.danmakuDuration, defaultValue: 7.0);

  static double get danmakuStaticDuration =>
      _setting.get(SettingBoxKey.danmakuStaticDuration, defaultValue: 4.0);

  static double get danmakuStrokeWidth => _setting.get(
    SettingBoxKey.danmakuStrokeWidth,
    defaultValue: PlatformUtils.isMobile ? 1.5 : 2.5,
  );

  static int get danmakuFontWeight => _setting.get(
    SettingBoxKey.danmakuFontWeight,
    defaultValue: PlatformUtils.isMobile ? 5 : 6,
  );

  static bool get enableLongShowControl =>
      _setting.get(SettingBoxKey.enableLongShowControl, defaultValue: false);

  static bool get showControlsOnManualEpisodeChange => _setting.get(
    SettingBoxKey.showControlsOnManualEpisodeChange,
    defaultValue: false,
  );

  /// 点播前向缓冲上限（MB）。4MB 对 8Mbps 只有约 4 秒，海外线路一抖动就被抽干
  /// → 每隔几秒卡一下；默认提到 32MB（约 16 秒，仍受 bufferSec 夹紧）。
  /// 已显式改过此设置的用户保留自己的值，不会被覆盖。
  static double get bufferSize =>
      _setting.get(SettingBoxKey.bufferSize, defaultValue: 32.0);

  /// E2 媒体层多连接代理：0=关闭、1=不分片直连、2/4=并发分片。
  ///
  /// **默认 2**（向官方靠拢）：单连接顺序拉流在高延迟线路上吃不满带宽，缓存会被
  /// 播放追上而周期性卡顿，拖动到未缓存位置也只能单连接重拉（数秒甚至超时换线）。
  /// MediaProxy 把一次 GET 拆成 2 段并发、拖动时断旧连接、异常自动 302 回源，
  /// 因此默认开启的风险可控；仍可在设置里调回 0 关闭。
  static int get mediaProxyConns =>
      _setting.get(SettingBoxKey.mediaProxyConns, defaultValue: 2);

  /// E3 动态接口：true=走 gRPC（与官方 App 同源），失败自动回退网页接口
  static bool get dynUseGrpc =>
      _setting.get(SettingBoxKey.dynUseGrpc, defaultValue: true);

  /// A1.3 DNS over HTTPS 兜底：系统解析失败时，是否再用 DoH 试一次。
  /// 默认开启——它只在系统解析失败后才介入，正常路径不受影响。
  static bool get dnsDoh =>
      _setting.get(SettingBoxKey.dnsDoh, defaultValue: true);

  /// 数据请求是否直连（绕开本机 DnsProxy 自解析隧道）。
  ///
  /// 默认开启：自解析隧道(DnsProxy)的每条 CONNECT 都要重新自解析 + 建连 + TLS，
  /// 且上游连接不复用，实测比直连慢 2~3 倍；自解析的收益（抗 DNS 劫持）在
  /// 已经全程 HTTPS + SNI 的场景下基本没有实际意义。保留开关是为了遇到
  /// 「直连被墙、自解析能通」的极端网络时能一键切回去。
  static bool get netDirect =>
      _setting.get(SettingBoxKey.netDirect, defaultValue: true);

  static double get bufferSec =>
      _setting.get(SettingBoxKey.bufferSec, defaultValue: 16.0);

  /// 播放受阻时是否允许播放器自动换线 / 自动降画质 / 自动重开。
  ///
  /// **默认开启**，向 B 站官方客户端靠拢：官方播放器在卡顿时会主动换线/降码率，
  /// 不会让用户对着卡住的画面干等。此前默认关闭是出于「不替用户做决定」的考虑，
  /// 但实际效果是官方流畅、我们卡住 —— 现在改为默认按官方那样自愈。
  /// 想完全手动控制的用户可以在这里关掉。
  static bool get autoPlayAdjust =>
      _setting.get(SettingBoxKey.autoPlayAdjust, defaultValue: true);

  static set autoPlayAdjust(bool value) =>
      _setting.put(SettingBoxKey.autoPlayAdjust, value);

  /// 带宽撑不住当前码率时自动降低画质。**默认开启**，向 B 站官方靠拢。
  ///
  /// 「播 1~2 秒、卡 3~4 秒」这种循环的根因是**实测吞吐 < 码率**——再大的缓冲
  /// 也只能把卡顿推迟，不能消除。播放器用窗口测「内容推进秒数 ÷ 实际经过秒数」，
  /// 窗口吞吐低于阈值就按实测吞吐**一步跳到撑得住的那一档**（不是一档一档挪，
  /// 否则从 8K 降到 1080P 要好几轮、好几分钟），并从原进度继续播。
  ///
  /// 只降不升；降码率时播放界面会弹一个小窗提示「正在降码率」并给出
  /// 「关闭降码率」按钮，用户随时可以在这里（或设置页）关掉本功能。
  static bool get autoLowerQuality =>
      _setting.get(SettingBoxKey.autoLowerQuality, defaultValue: true);

  static set autoLowerQuality(bool value) =>
      _setting.put(SettingBoxKey.autoLowerQuality, value);

  /// 视频/音频直链是否走**官方 APP 同源**（gRPC `PlayView`）。
  ///
  /// 默认开启。开启后取流接口、直链令牌类型、媒体请求指纹（UA / Referer）、
  /// 候选线路顺序全部与官方 APP 一致；关闭则退回 Web 端
  /// `/x/player/wbi/playurl`（令牌只接受「Safari UA + Referer」这一种组合）。
  static bool get useAppPlayUrl =>
      _setting.get(SettingBoxKey.useAppPlayUrl, defaultValue: true);

  static set useAppPlayUrl(bool value) =>
      _setting.put(SettingBoxKey.useAppPlayUrl, value);

  /// 直播流前向缓冲区大小（MB），0 表示跟随 [bufferSize] 的两倍
  static double get liveBufferSize =>
      _setting.get(SettingBoxKey.liveBufferSize, defaultValue: 0.0);

  /// 直播流缓冲时长上限（s），0 表示不限制
  static double get liveBufferSec =>
      _setting.get(SettingBoxKey.liveBufferSec, defaultValue: 0.0);

  static Map<String, String> initBuffer([
    double playbackSpeed = 1.0,
    int? videoBitrate,
  ]) {
    final bufSec = Pref.bufferSec * playbackSpeed;
    // 前向缓冲直接决定能不能扛住限速抖动：太小 → 缓存被抽干 → 周期性卡顿。
    var bufBytes = Pref.bufferSize * 0x100000;
    // 高码率自适应：固定 32MB 对 4K（20~40Mbps）只够 6~13 秒前向缓冲，官方
    // 约 30 秒。这里按「码率 × 20 秒」给足，但不低于用户设定的缓冲大小。
    if (videoBitrate != null && videoBitrate > 0) {
      final adaptive = videoBitrate / 8 * 20;
      if (adaptive > bufBytes) {
        bufBytes = adaptive;
      }
    }
    final bufSiz = bufBytes.toStringAsFixed(0);
    // 起播阈值给一个上限：默认值算出来是 10.6 秒，意味着要等十秒出头才出画，
    // 官方 APP 的首帧要快得多。夹到 6 秒 —— 既明显缩短起播等待，又保留足够
    // 余量，不至于一开播就被抽干。
    final hysteresis = (bufSec / 1.5).clamp(1.0, 6.0);
    return {
      'cache': 'yes',
      'cache-secs': bufSec.toStringAsFixed(3),
      'demuxer-hysteresis-secs': hysteresis.toStringAsFixed(3),
      'demuxer-max-bytes': bufSiz,
      // 回退缓存只服务「往回拖」：它占的是和前进缓存同等的内存，却不提升流畅度
      // （缓存浪费治理）。官方在点播侧也把用不上的缓存单独收紧。这里固定 8MB，
      // 不跟随 bufferSize —— 把内存留给真正决定卡不卡的前向缓冲。往回拖十几秒
      // 仍然在缓存内，再远本来就要重新取流。
      'demuxer-max-back-bytes': (8 * 0x100000).toStringAsFixed(0),
    };
  }

  /// 直播流无后向缓冲，全部给前向（mpv 的 --demuxer-max-bytes 与
  /// --demuxer-max-back-bytes）。未单独设置时沿用本仓库既有默认：
  /// 前向缓冲按 [bufferSize] 夹紧在 2~8MB 后取两倍（即 4~16MB），
  /// 不跟随点播那个更大的缓冲默认值。
  static Map<String, String> initLiveBuffer() => buildLiveBuffer(
    sizeMb: liveBufferSize,
    sec: liveBufferSec,
    fallbackSizeMb: bufferSize.clamp(2.0, 8.0),
  );

  /// 构造直播流使用的 mpv 额外参数。
  ///
  /// [sizeMb] 为前向缓冲大小（MB），小于等于 0 时使用
  /// [fallbackSizeMb]（缺省为 [bufferSize]）的两倍；
  /// [sec] 为缓冲时长上限（s），小于等于 0 时不限制。
  @visibleForTesting
  static Map<String, String> buildLiveBuffer({
    double sizeMb = 0,
    double sec = 0,
    double? fallbackSizeMb,
  }) {
    final effectiveSizeMb = sizeMb > 0
        ? sizeMb
        : (fallbackSizeMb ?? bufferSize) * 2;
    final buffer = <String, String>{
      'cache': 'yes',
      'demuxer-max-bytes': (effectiveSizeMb * 0x100000).toStringAsFixed(0),
      'demuxer-max-back-bytes': '0',
    };
    if (sec > 0) {
      buffer['cache-secs'] = sec.toStringAsFixed(3);
      buffer['demuxer-hysteresis-secs'] = (sec / 1.5).toStringAsFixed(3);
    }
    return buffer;
  }

  /// C1.1 音频专用缓存档（对标官方 ijk 的音频缓存那套 FFP_PROP_INT64_AUDIO_CACHED_*）：
  /// 音频码率远低于视频（Hi-Res 也就 2Mbps 上下），按视频那套「码率 × 20 秒」算出来的
  /// 字节数对音频没有意义。这里按**时长**给足：默认缓存 60 秒音频在 2Mbps 下约 15MB，
  /// 换来切集、往回拖、弱网都不重新缓冲；字节上限固定 64MB（Hi-Res 也够四分钟以上），
  /// 不随视频缓冲设置放大，避免听音频时白占内存。
  static Map<String, String> initAudioBuffer([double playbackSpeed = 1.0]) {
    final userSec = Pref.bufferSec * playbackSpeed;
    final bufSec = userSec > 60 ? userSec : 60.0;
    return {
      'cache': 'yes',
      'cache-secs': bufSec.toStringAsFixed(3),
      'demuxer-hysteresis-secs': (Pref.bufferSec / 1.5)
          .clamp(1.0, 6.0)
          .toStringAsFixed(3),
      'demuxer-max-bytes': (64 * 0x100000).toStringAsFixed(0),
      // 音频体积小，回退缓存给足，往回拖不重新取流
      'demuxer-max-back-bytes': (16 * 0x100000).toStringAsFixed(0),
    };
  }

  static String get audioOutput => _setting.get(
    SettingBoxKey.audioOutput,
    defaultValue: AudioOutput.defaultValue,
  );

  static bool get enableAi =>
      _setting.get(SettingBoxKey.enableAi, defaultValue: false);

  static bool get enablePredictiveBack =>
      _setting.get(SettingBoxKey.enablePredictiveBack, defaultValue: true);

  static bool get enableOnlineTotal =>
      _setting.get(SettingBoxKey.enableOnlineTotal, defaultValue: false);

  static bool get autoEnterFullScreen =>
      _setting.get(SettingBoxKey.enableAutoEnter, defaultValue: false);

  static bool get enableAutoLongPressSpeed =>
      _setting.get(SettingBoxKey.enableAutoLongPressSpeed, defaultValue: false);

  static bool get enableLongPressSpeedLock =>
      _setting.get(SettingBoxKey.enableLongPressSpeedLock, defaultValue: true);

  static double get playSpeedDefault =>
      _video.get(VideoBoxKey.playSpeedDefault, defaultValue: 1.0);

  static double get longPressSpeedDefault =>
      _video.get(VideoBoxKey.longPressSpeedDefault, defaultValue: 3.0);

  static bool get defaultShowComment =>
      _setting.get(SettingBoxKey.defaultShowComment, defaultValue: false);

  static bool get swapReplyLikeDislike =>
      _setting.get(SettingBoxKey.swapReplyLikeDislike, defaultValue: false);

  static bool get remarkReplaceName =>
      _setting.get(SettingBoxKey.remarkReplaceName, defaultValue: false);

  static bool get enableTrending =>
      _setting.get(SettingBoxKey.enableHotKey, defaultValue: true);

  static bool get enableSearchRcmd =>
      _setting.get(SettingBoxKey.enableSearchRcmd, defaultValue: true);

  static bool get enableSaveLastData =>
      _setting.get(SettingBoxKey.enableSaveLastData, defaultValue: true);

  static double get defaultToastOp =>
      _setting.get(SettingBoxKey.defaultToastOp, defaultValue: 1.0);

  static PlayRepeat get playRepeat =>
      PlayRepeat.values[_video.get(
        VideoBoxKey.playRepeat,
        defaultValue: PlayRepeat.pause.index,
      )];

  static int get cacheVideoFit =>
      _video.get(VideoBoxKey.cacheVideoFit, defaultValue: 1);

  static bool get continuePlayInBackground =>
      _setting.get(SettingBoxKey.continuePlayInBackground, defaultValue: false);

  static bool get autoAudioOnlyInBackground => _setting.get(
    SettingBoxKey.autoAudioOnlyInBackground,
    defaultValue: false,
  );

  static bool get directExitOnBack =>
      _setting.get(SettingBoxKey.directExitOnBack, defaultValue: false);

  static bool get historyPause =>
      _localCache.get(LocalCacheKey.historyPause, defaultValue: false);

  static int? get quickFavId => _setting.get(SettingBoxKey.quickFavId);

  static bool get tempPlayerConf =>
      _setting.get(SettingBoxKey.tempPlayerConf, defaultValue: false);

  static Color? get reduceLuxColor {
    final int? color = _setting.get(SettingBoxKey.reduceLuxColor);
    if (color != null && color != 0xFFFFFFFF) {
      return Color(color);
    }
    return null;
  }

  static bool get showFsScreenshotBtn =>
      _setting.get(SettingBoxKey.showFsScreenshotBtn, defaultValue: true);

  static bool get showFsLockBtn =>
      _setting.get(SettingBoxKey.showFsLockBtn, defaultValue: true);

  static bool get showFsLockBtnRight =>
      _setting.get(SettingBoxKey.showFsLockBtnRight, defaultValue: false);

  static bool get silentDownImg =>
      _setting.get(SettingBoxKey.silentDownImg, defaultValue: false);

  static String get buvid {
    String? buvid = _localCache.get(LocalCacheKey.buvid);
    if (buvid == null) {
      buvid = LoginUtils.generateBuvid();
      _localCache.put(LocalCacheKey.buvid, buvid);
    }
    return buvid;
  }

  /// 设备指纹 fp_local：每安装生成一次、之后固定不变的 64 位十六进制串。
  ///
  /// 此前这两个请求头是硬编码的全 1 占位串，所有用户完全一致 —— 属于风控最
  /// 容易命中的特征。官方 APP 每个安装都不一样，这里对齐这个行为，但**不改
  /// 协议**（仍然是同样两个头、同样的长度）。
  static String get fpLocal => _fingerprintOf(LocalCacheKey.fpLocal);

  /// 设备指纹 fp_remote：与 fp_local 各自独立生成，同样每安装固定。
  static String get fpRemote => _fingerprintOf(LocalCacheKey.fpRemote);

  static String _fingerprintOf(String key) {
    String? value = _localCache.get(key);
    if (value == null) {
      const chars = '0123456789abcdef';
      value = List.generate(
        64,
        (_) => chars[Utils.random.nextInt(chars.length)],
      ).join();
      _localCache.put(key, value);
    }
    return value;
  }

  static bool get showMemberShop =>
      _setting.get(SettingBoxKey.showMemberShop, defaultValue: false);

  static SuperChatType get superChatType =>
      SuperChatType.values[_setting.get(
        SettingBoxKey.superChatType,
        defaultValue: SuperChatType.valid.index,
      )];

  static SuperChatTimeType get superChatTimeType =>
      SuperChatTimeType.values[_setting.get(
        SettingBoxKey.superChatTimeType,
        defaultValue: SuperChatTimeType.whenPersist.index,
      )];

  /// 全屏 SuperChat 不透明度（0.2–1.0）。
  static double get fullScreenSCOpacity => _setting.get(
    SettingBoxKey.fullScreenSCOpacity,
    defaultValue: 1.0,
  );

  /// 全屏 SuperChat 缩放（0.5–1.5）。
  static double get fullScreenSCScale => _setting.get(
    SettingBoxKey.fullScreenSCScale,
    defaultValue: 1.0,
  );

  static double get fullScreenSCWidth => _setting.get(
    SettingBoxKey.fullScreenSCWidth,
    defaultValue: kFullScreenSCWidth,
  );

  static bool get minimizeOnExit =>
      _setting.get(SettingBoxKey.minimizeOnExit, defaultValue: true);

  static Size get windowSize {
    final List<double>? size = (_setting.get(SettingBoxKey.windowSize) as List?)
        ?.fromCast<double>();
    return size == null ? const Size(1180.0, 720.0) : Size(size[0], size[1]);
  }

  static List<double>? get windowPosition =>
      (_setting.get(SettingBoxKey.windowPosition) as List?)?.fromCast<double>();

  static bool get isWindowMaximized =>
      _setting.get(SettingBoxKey.isWindowMaximized, defaultValue: false);

  static bool get keyboardControl =>
      _setting.get(SettingBoxKey.keyboardControl, defaultValue: true);

  static bool get pauseOnMinimize =>
      _setting.get(SettingBoxKey.pauseOnMinimize, defaultValue: false);

  static bool get showWindowTitleBar =>
      _setting.get(SettingBoxKey.showWindowTitleBar, defaultValue: true);

  static double get desktopVolume =>
      _setting.get(SettingBoxKey.desktopVolume, defaultValue: 1.0);

  static SkipType get pgcSkipType =>
      SkipType.values[_setting.get(SettingBoxKey.pgcSkipType) ??
          SkipType.skipOnce.index];

  static PlayRepeat get audioPlayMode =>
      PlayRepeat.values[_setting.get(SettingBoxKey.audioPlayMode) ??
          PlayRepeat.listOrder.index];

  static bool get enablePlayAll =>
      _setting.get(SettingBoxKey.enablePlayAll, defaultValue: true);

  static bool get enableTapDm =>
      _setting.get(SettingBoxKey.enableTapDm, defaultValue: true);

  static bool get enableTwoFingerDoubleTapDm => _setting.get(
    SettingBoxKey.enableTwoFingerDoubleTapDm,
    defaultValue: true,
  );

  static bool get showTrayIcon =>
      _setting.get(SettingBoxKey.showTrayIcon, defaultValue: true);

  static bool get setSystemBrightness =>
      _setting.get(SettingBoxKey.setSystemBrightness, defaultValue: false);

  static bool get enableAppVolume =>
      _setting.get(SettingBoxKey.enableAppVolume, defaultValue: false);

  static double get appVolume =>
      _setting.get(SettingBoxKey.appVolume, defaultValue: 1.0);

  static set appVolume(double value) =>
      _setting.put(SettingBoxKey.appVolume, value.toPrecision(3));

  static bool get enableVolumeBoost =>
      _setting.get(SettingBoxKey.enableVolumeBoost, defaultValue: false);

  /// 缓存页上次停留的模块：0 = 缓存视频，1 = 缓存音频。
  /// 用户切到哪个模块退出，下次进来还是哪个。
  static int get downloadCacheModule =>
      _setting.get(SettingBoxKey.downloadCacheModule, defaultValue: 0);

  static Future<void> setDownloadCacheModule(int value) async =>
      await _setting.put(SettingBoxKey.downloadCacheModule, value);

  static String? get downloadLocalPath =>
      _setting.get(SettingBoxKey.downloadLocalPath);

  static Future<void> setDownloadLocalPath(String? value) async {
    if (value == null || value.isEmpty) {
      await _setting.delete(SettingBoxKey.downloadLocalPath);
      return;
    }
    await _setting.put(SettingBoxKey.downloadLocalPath, value);
  }

  static String? get downloadPath => _setting.get(SettingBoxKey.downloadPath);

  static String? get liveCdnUrl => _setting.get(SettingBoxKey.liveCdnUrl);

  static bool get showBatteryLevel => _setting.get(
    SettingBoxKey.showBatteryLevel,
    defaultValue: PlatformUtils.isMobile,
  );

  static FollowOrderType get followOrderType =>
      FollowOrderType.values[_setting.get(
        SettingBoxKey.followOrderType,
        defaultValue: FollowOrderType.def.index,
      )];

  static bool get enableImgMenu =>
      _setting.get(SettingBoxKey.enableImgMenu, defaultValue: false);

  static bool get showDynDispute =>
      _setting.get(SettingBoxKey.showDynDispute, defaultValue: false);

  static double get touchSlopH => _setting.get(
    SettingBoxKey.touchSlopH,
    defaultValue: deviceTouchSlop + 6.0,
  );

  static bool get saveReply =>
      _setting.get(SettingBoxKey.saveReply, defaultValue: true);

  static bool get floatingNavBar =>
      _setting.get(SettingBoxKey.floatingNavBar, defaultValue: true);

  static bool get enableCurrentPageRefresh =>
      _setting.get(SettingBoxKey.enableCurrentPageRefresh, defaultValue: false);

  static bool get removeSafeArea =>
      _setting.get(SettingBoxKey.removeSafeArea, defaultValue: false);

  // AI 视频分析设置
  static bool get enableAiChat =>
      _setting.get(SettingBoxKey.enableAiChat, defaultValue: true);

  static set enableAiChat(bool value) =>
      _setting.put(SettingBoxKey.enableAiChat, value);
  static String get aiApiUrl =>
      _setting.get(SettingBoxKey.aiApiUrl, defaultValue: '');

  static set aiApiUrl(String value) =>
      _setting.put(SettingBoxKey.aiApiUrl, value);

  static String get aiApiKey =>
      _setting.get(SettingBoxKey.aiApiKey, defaultValue: '');

  static set aiApiKey(String value) =>
      _setting.put(SettingBoxKey.aiApiKey, value);

  static String get aiModel =>
      _setting.get(SettingBoxKey.aiModel, defaultValue: '');

  static set aiModel(String value) =>
      _setting.put(SettingBoxKey.aiModel, value);

  static List<String> get aiModelListCache {
    final raw = _setting.get(SettingBoxKey.aiModelListCache, defaultValue: '');
    if (raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return [];
    }
  }

  static set aiModelListCache(List<String> value) =>
      _setting.put(SettingBoxKey.aiModelListCache, jsonEncode(value));

  static int get aiModelListCacheTime =>
      _setting.get(SettingBoxKey.aiModelListCacheTime, defaultValue: 0);

  static set aiModelListCacheTime(int value) =>
      _setting.put(SettingBoxKey.aiModelListCacheTime, value);

  static String get aiPromptTemplates =>
      _setting.get(SettingBoxKey.aiPromptTemplates, defaultValue: '');

  static set aiPromptTemplates(String value) =>
      _setting.put(SettingBoxKey.aiPromptTemplates, value);

  static bool get uiTranslateEnabled =>
      _setting.get(SettingBoxKey.uiTranslateEnabled, defaultValue: false);

  static set uiTranslateEnabled(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateEnabled, value);

  /// 翻译引擎。默认 [TranslateProvider.builtin]（B 站官方免费模型，无需密钥）。
  ///
  /// 默认值即 [builtin]，所以旧版本升级上来的用户会自动切到官方模型，而他们
  /// 原先填的 url/key/model 原样保留、不会被覆盖 —— 切回
  /// [TranslateProvider.custom] 就能继续用。
  static TranslateProvider get uiTranslateProvider => TranslateProvider.fromName(
    _setting.get(SettingBoxKey.uiTranslateProvider),
  );

  static set uiTranslateProvider(TranslateProvider value) =>
      _setting.put(SettingBoxKey.uiTranslateProvider, value.name);

  /// 内置官方翻译模型档位。默认 [BuiltinTranslateModel.auto]（极速优先 + 智能降级）。
  static BuiltinTranslateModel get uiTranslateBuiltinModel =>
      BuiltinTranslateModel.fromName(
        _setting.get(SettingBoxKey.uiTranslateBuiltinModel),
      );

  static set uiTranslateBuiltinModel(BuiltinTranslateModel value) =>
      _setting.put(SettingBoxKey.uiTranslateBuiltinModel, value.name);

  static String get uiTranslateLang =>
      _setting.get(SettingBoxKey.uiTranslateLang, defaultValue: 'zh-CN');

  static set uiTranslateLang(String value) =>
      _setting.put(SettingBoxKey.uiTranslateLang, value);

  /// 「选择应用语言」下方那枚开关：true = 跟随系统语言（默认，每次启动把应用
  /// 语言对齐到系统语言）；false = 锁定自选语言（不再自动切换，以用户选的为准）。
  static bool get uiTranslateLangFollowSystem =>
      _setting.get(SettingBoxKey.uiTranslateLangFollowSystem, defaultValue: true);

  static set uiTranslateLangFollowSystem(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateLangFollowSystem, value);

  /// 肖伯纳字母（en-Shaw）拼写标准：`'readlex'`（默认，左侧）或 `'ga'`
  /// （通用美式，右侧）。
  static String get uiTranslateShavianStandard {
    final v = _setting.get(
      SettingBoxKey.uiTranslateShavianStandard,
      defaultValue: 'readlex',
    );
    return v == 'ga' ? 'ga' : 'readlex';
  }

  static set uiTranslateShavianStandard(String value) => _setting.put(
    SettingBoxKey.uiTranslateShavianStandard,
    value == 'ga' ? 'ga' : 'readlex',
  );

  /// 肖伯纳字母转写引擎缓存版本：低于当前版本时只清 `en-Shaw` 缓存桶。
  static int get uiTranslateShavianCacheVersion =>
      (_setting.get(
                SettingBoxKey.uiTranslateShavianCacheVersion,
                defaultValue: 0,
              )
              as int)
          .toInt();

  static set uiTranslateShavianCacheVersion(int value) =>
      _setting.put(SettingBoxKey.uiTranslateShavianCacheVersion, value);

  /// 每个字幕分块的句子数（10-40，默认 20）。
  static int get subtitleChunkSize =>
      (_setting.get(SettingBoxKey.subtitleChunkSize, defaultValue: 20) as int)
          .clamp(10, 40)
          .toInt();

  static set subtitleChunkSize(int value) => _setting.put(
    SettingBoxKey.subtitleChunkSize,
    value.clamp(10, 40).toInt(),
  );

  /// 直连翻译并发数（1-5，默认 5）。
  static int get subtitleConcurrency =>
      (_setting.get(SettingBoxKey.subtitleConcurrency, defaultValue: 5) as int)
          .clamp(1, 5)
          .toInt();

  static set subtitleConcurrency(int value) => _setting.put(
    SettingBoxKey.subtitleConcurrency,
    value.clamp(1, 5).toInt(),
  );

  /// 每个字幕分块前置的原文句数（0-8，默认 4）：保持人名称谓一致，
  /// 又不改变被计时的待译句子。
  static int get subtitleContextOverlap => (_setting.get(
    SettingBoxKey.subtitleContextOverlap,
    defaultValue: 4,
  ) as int).clamp(0, 8).toInt();

  static set subtitleContextOverlap(int value) => _setting.put(
    SettingBoxKey.subtitleContextOverlap,
    value.clamp(0, 8).toInt(),
  );

  /// 实时字幕是「译满 60 秒才开播」还是「边播边追」（默认后者）。
  static bool get subtitleTranslationWaitForComplete => _setting.get(
    SettingBoxKey.subtitleTranslationWaitForComplete,
    defaultValue: false,
  );

  static set subtitleTranslationWaitForComplete(bool value) => _setting.put(
    SettingBoxKey.subtitleTranslationWaitForComplete,
    value,
  );

  /// 实时字幕缓冲不足时是否自动暂停视频（默认开启）。
  static bool get subtitleTranslationAutoPauseForBuffer => _setting.get(
    SettingBoxKey.subtitleTranslationAutoPauseForBuffer,
    defaultValue: true,
  );

  static set subtitleTranslationAutoPauseForBuffer(bool value) => _setting.put(
    SettingBoxKey.subtitleTranslationAutoPauseForBuffer,
    value,
  );

  /// 实时字幕「缓冲到多少秒才自动继续播放」：默认 15，范围 5~120（可调）。
  static int get subtitleTranslationResumeAheadSeconds {
    final v = _setting.get(
      SettingBoxKey.subtitleTranslationResumeAheadSeconds,
      defaultValue: 15,
    );
    return (v is int ? v : 15).clamp(5, 120);
  }

  static set subtitleTranslationResumeAheadSeconds(int value) => _setting.put(
    SettingBoxKey.subtitleTranslationResumeAheadSeconds,
    value.clamp(5, 120),
  );

  static bool get subtitleTranslationPrefetchNext =>
      subtitleTranslationPrefetchCount > 0;

  static set subtitleTranslationPrefetchNext(bool value) =>
      subtitleTranslationPrefetchCount = value ? 1 : 0;

  /// 播放列表预翻译的后续分P数量（0-5；旧布尔开关自动迁移）。
  static int get subtitleTranslationPrefetchCount {
    final stored = _setting.get(
      SettingBoxKey.subtitleTranslationPrefetchCount,
    );
    if (stored is num) return stored.toInt().clamp(0, 5).toInt();
    final legacy = _setting.get(
      SettingBoxKey.subtitleTranslationPrefetchNext,
      defaultValue: true,
    );
    final migrated = legacy == false ? 0 : 1;
    _setting.put(SettingBoxKey.subtitleTranslationPrefetchCount, migrated);
    return migrated;
  }

  static set subtitleTranslationPrefetchCount(int value) => _setting.put(
    SettingBoxKey.subtitleTranslationPrefetchCount,
    value.clamp(0, 5).toInt(),
  );

  /// 字幕翻译代理（可选）：每行 ip:port[:user:pass]，空 = 纯直连。
  static String get subtitleTranslationProxies =>
      _setting.get(SettingBoxKey.subtitleTranslationProxies, defaultValue: '');

  static set subtitleTranslationProxies(String value) =>
      _setting.put(SettingBoxKey.subtitleTranslationProxies, value.trim());

  static String get subtitleTranslationProxyType => _setting.get(
    SettingBoxKey.subtitleTranslationProxyType,
    defaultValue: 'http',
  );

  static set subtitleTranslationProxyType(String value) => _setting.put(
    SettingBoxKey.subtitleTranslationProxyType,
    value == 'socks5' ? 'socks5' : 'http',
  );

  /// 官方 AI 原声翻译声轨是否跟随界面语言自动选中。
  ///
  /// 只在**稿件本身下发了对应语言的官方声轨**时才生效，匹配不上就保持原声，
  /// 绝不退而求其次挑「最接近的一门语言」（见 `VideoDetailController._autoTrackLang`）。
  static bool get audioTrackFollowUiLang =>
      _setting.get(SettingBoxKey.audioTrackFollowUiLang, defaultValue: true);

  static set audioTrackFollowUiLang(bool value) =>
      _setting.put(SettingBoxKey.audioTrackFollowUiLang, value);

  /// 点开视频时是否**自动**在后台预翻译字幕（3.8.8）。
  ///
  /// 默认开：视频在加载时字幕就在后台翻，用户看到画面时译文往往已就绪。
  /// 关掉后自动预翻译不再启动，需要用户自己在封面/播放页手动点「翻译字幕」。
  ///
  /// 只影响「自动」这一层，翻译功能本身（手动点按钮）不受影响。
  ///
  /// **老用户升级后这个键不存在 → 取默认 true**，也就是保持 3.8.7 的行为
  /// （那时候根本没有这个开关、自动预翻译一直开着）。改动这个默认值前先想清楚：
  /// 它会静默改变所有老用户的行为。
  static bool get uiTranslateAutoSubtitle =>
      _setting.get(SettingBoxKey.uiTranslateAutoSubtitle, defaultValue: true);

  static set uiTranslateAutoSubtitle(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateAutoSubtitle, value);

  /// 点开视频时是否**自动**在后台预翻译弹幕（3.8.8）。
  ///
  /// 默认开。关掉后**所有自动预翻译都不再启动**（3.8.9 起，弹幕分段载入时的
  /// 整段批量预翻译也一并关掉）；弹幕翻译功能本身仍由播放页那个弹幕开关控制，
  /// 只是不再自动替你发起。
  ///
  /// **老用户升级后这个键不存在 → 取默认 true**，保持 3.8.7 的行为。
  static bool get uiTranslateAutoDanmaku =>
      _setting.get(SettingBoxKey.uiTranslateAutoDanmaku, defaultValue: true);

  static set uiTranslateAutoDanmaku(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateAutoDanmaku, value);

  static String get uiTranslateModel =>
      _setting.get(SettingBoxKey.uiTranslateModel, defaultValue: '');

  static set uiTranslateModel(String value) =>
      _setting.put(SettingBoxKey.uiTranslateModel, value);

  static String get uiTranslateApiUrl =>
      _setting.get(SettingBoxKey.uiTranslateApiUrl, defaultValue: '');

  static set uiTranslateApiUrl(String value) =>
      _setting.put(SettingBoxKey.uiTranslateApiUrl, value);

  static String get uiTranslateApiKey =>
      _setting.get(SettingBoxKey.uiTranslateApiKey, defaultValue: '');

  static set uiTranslateApiKey(String value) =>
      _setting.put(SettingBoxKey.uiTranslateApiKey, value);

  static bool get uiTranslateThinking =>
      _setting.get(SettingBoxKey.uiTranslateThinking, defaultValue: false);

  static set uiTranslateThinking(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateThinking, value);

  static Map<String, String> get uiTranslateCache {
    final raw = _setting.get(SettingBoxKey.uiTranslateCache, defaultValue: '');
    if (raw is! String || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  static set uiTranslateCache(Map<String, String> value) =>
      _setting.put(SettingBoxKey.uiTranslateCache, jsonEncode(value));

  /// 「界面语言搜索词 -> 简体中文检索词」的反向缓存。
  ///
  /// 独立于 [uiTranslateCache]（那份是「中文原文 -> 界面语言译文」）：
  /// 搜索时要把用户输入的界面语言词翻回简体中文，方向相反，键值不能混。
  static Map<String, String> get uiTranslateQueryCache {
    final raw = _setting.get(
      SettingBoxKey.uiTranslateQueryCache,
      defaultValue: '',
    );
    if (raw is! String || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  static set uiTranslateQueryCache(Map<String, String> value) =>
      _setting.put(SettingBoxKey.uiTranslateQueryCache, jsonEncode(value));

  static int get uiTranslatePromptRevision =>
      _setting.get(SettingBoxKey.uiTranslatePromptRevision, defaultValue: 0);

  static set uiTranslatePromptRevision(int value) =>
      _setting.put(SettingBoxKey.uiTranslatePromptRevision, value);

  /// 术语表上次检查更新时间（毫秒）。
  static int get glossaryLastChecked =>
      _setting.get(SettingBoxKey.glossaryLastChecked, defaultValue: 0);

  static set glossaryLastChecked(int value) =>
      _setting.put(SettingBoxKey.glossaryLastChecked, value);
/// 被用户关闭的术语表 id 集合。
///
/// 存「关掉的」而不是「开着的」：这样以后新增词表默认就是启用的，
/// 不需要为老用户做迁移。
static Set<String> get glossaryDisabledTables =>
    (_setting.get(SettingBoxKey.glossaryDisabledTables, defaultValue: <String>[]) as List)
        .map((e) => e.toString())
        .toSet();

static set glossaryDisabledTables(Set<String> value) =>
    _setting.put(SettingBoxKey.glossaryDisabledTables, value.toList());

/// 术语表「默认关闭」是否已落到存储里。
///
/// 用户要求所有词表默认关闭、由用户自己打开。这里用一个一次性标记实现：
/// 首次读取时把当前全部词表写入 disabled 集合，之后完全尊重用户的选择。
static bool get glossaryDefaultsApplied =>
    _setting.get(SettingBoxKey.glossaryDefaultsApplied, defaultValue: false);

static set glossaryDefaultsApplied(bool value) =>
    _setting.put(SettingBoxKey.glossaryDefaultsApplied, value);

  /// 远端术语表清单地址。默认用官方发布的清单，用户可改镜像。
  static String get glossaryManifestUrl {
    final v = _setting.get(SettingBoxKey.glossaryManifestUrl);
    return (v is String && v.isNotEmpty) ? v : _defaultGlossaryManifestUrl;
  }

  static const String _defaultGlossaryManifestUrl =
      'https://raw.githubusercontent.com/SiqYin/PiliBabel/main/docs/glossary-manifest.json';

  static set glossaryManifestUrl(String value) =>
      _setting.put(SettingBoxKey.glossaryManifestUrl, value);

  /// 升级告知是否已经弹过。**只用一次**：0.3.x 升到 1.0 会看到一次，
  /// 之后（哪怕是 1.0.0 → 1.0.1）都不再弹。
  ///
  /// 用布尔量而不是记录版本号：要满足的需求是「只出现一次」，判据是「有没有弹过」，
  /// 与「上次是什么版本」无关，少一个需要维护和比较的字段。
  static bool get uiTranslateUpgradeNoticeShown => _setting.get(
    SettingBoxKey.uiTranslateUpgradeNoticeShown,
    defaultValue: false,
  );

  static set uiTranslateUpgradeNoticeShown(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateUpgradeNoticeShown, value);
  static bool get uiTranslateOnboarded =>
      _setting.get(SettingBoxKey.uiTranslateOnboarded, defaultValue: false);

  static set uiTranslateOnboarded(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateOnboarded, value);

  /// 首页「封面上的两个按钮」说明弹窗是否已经弹过。与
  /// [uiTranslateUpgradeNoticeShown] 一样只记「弹过没有」，不记版本号。
  static bool get coverButtonsHintShown => _setting.get(
    SettingBoxKey.coverButtonsHintShown,
    defaultValue: false,
  );

  static set coverButtonsHintShown(bool value) =>
      _setting.put(SettingBoxKey.coverButtonsHintShown, value);

      /// 内置官方模型（Index-Translate）故障弹窗已被用户「明白了」过。
      /// 官方接口恢复正常时自动清掉，所以下一次故障仍会再提示一次。
      static bool get uiTranslateOutageDismissed => _setting.get(
      SettingBoxKey.uiTranslateOutageDismissed,
      defaultValue: false,
      );
      static set uiTranslateOutageDismissed(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateOutageDismissed, value);

      /// 用户是在官方接口故障弹窗里被引导切到自备 API 的（不是自己主动换的）。
      /// 只有它为真时，才会在官方接口恢复后提示「是否切回」；用户选择保留自备
      /// 配置后立刻置回 false，避免每次启动都提示。
      static bool get uiTranslateOutageSwitched => _setting.get(
      SettingBoxKey.uiTranslateOutageSwitched,
      defaultValue: false,
      );
      static set uiTranslateOutageSwitched(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateOutageSwitched, value);

  static int get angleDegrees =>
      _setting.get(SettingBoxKey.angleDegrees, defaultValue: 30);

  static double get playerVolume => // mobile
      _setting.get(SettingBoxKey.playerVolume, defaultValue: 100.0);

  static double get maxVolume => // desktop
      _setting.get(SettingBoxKey.maxVolume, defaultValue: 2.0);

  static int _videoPictureParameter(String key) {
    final value = _setting.get(key, defaultValue: 0);
    final number = value is num ? value.round() : int.tryParse('$value') ?? 0;
    return number.clamp(-100, 100).toInt();
  }

  static int get videoBrightness =>
      _videoPictureParameter(SettingBoxKey.videoBrightness);

  static int get videoContrast =>
      _videoPictureParameter(SettingBoxKey.videoContrast);

  static int get videoSaturation =>
      _videoPictureParameter(SettingBoxKey.videoSaturation);

  static int get videoGamma => _videoPictureParameter(SettingBoxKey.videoGamma);

  static int get videoHue => _videoPictureParameter(SettingBoxKey.videoHue);

  static int get audioDelayMs {
    final value = _setting.get(SettingBoxKey.audioDelayMs, defaultValue: 0);
    final number = value is num ? value.round() : int.tryParse('$value') ?? 0;
    return number.clamp(-1000, 1000).toInt();
  }

  static List? get liveStream => _setting.get(SettingBoxKey.liveStream);

  static String? get appFont => _setting.get(SettingBoxKey.appFont);

  /// 应用字体**实际生效**的字体族名，由 [appFont] 的存储值解析而来。
  ///
  /// 未设置过（null）时返回内置的霞鹜文楷；显式选择「系统默认」时返回 null。
  /// 渲染路径一律用这个 getter，不要直接用 [appFont]，
  /// 否则旧版本升级上来的用户拿不到内置字体。
  static String? get appFontFamily => AppFont.resolve(appFont);

  static bool get enableDocProvider =>
      _setting.get(SettingBoxKey.enableDocProvider, defaultValue: false);

  static const int defaultLocalHistoryMaxCount = 200;

  static int get localHistoryMaxCount {
    final value = _setting.get(
      SettingBoxKey.localHistoryMaxCount,
      defaultValue: defaultLocalHistoryMaxCount,
    );
    final count = value is num
        ? value.toInt()
        : int.tryParse('$value') ?? defaultLocalHistoryMaxCount;
    return count > 0 ? count : defaultLocalHistoryMaxCount;
  }

  static Map<String, String> get customAppFont => Map<String, String>.from(
    _setting.get(
      SettingBoxKey.customAppFont,
      defaultValue: const <String, String>{},
    ),
  );

  /// 已导入字体的显示名：字体族名 → 从字体文件解析出的名字
  static Map<String, String> get customAppFontNames => Map<String, String>.from(
    _setting.get(
      SettingBoxKey.customAppFontNames,
      defaultValue: const <String, String>{},
    ),
  );

  // ── 布局风格与动效 ──
  static int get appUiStyle =>
      _setting.get(SettingBoxKey.appUiStyle, defaultValue: 0);
  static set appUiStyle(int value) =>
      _setting.put(SettingBoxKey.appUiStyle, value);

  static bool get hasExplicitMotionLevel =>
      _setting.containsKey(SettingBoxKey.motionLevel);

  static int get motionLevel =>
      _setting.get(SettingBoxKey.motionLevel, defaultValue: 0);
  static set motionLevel(int value) =>
      _setting.put(SettingBoxKey.motionLevel, value);

  static bool get motionBlurEnabled =>
      _setting.get(SettingBoxKey.motionBlurEnabled, defaultValue: true);
  static set motionBlurEnabled(bool value) =>
      _setting.put(SettingBoxKey.motionBlurEnabled, value);

  static int get glassIntensity =>
      _setting.get(SettingBoxKey.glassIntensity, defaultValue: 1);
  static set glassIntensity(int value) =>
      _setting.put(SettingBoxKey.glassIntensity, value);

  static bool get enableLiveUpdates =>
      _setting.get(SettingBoxKey.enableLiveUpdates, defaultValue: true);
  static set enableLiveUpdates(bool value) =>
      _setting.put(SettingBoxKey.enableLiveUpdates, value);

  static bool get motionFollowSystemReduce =>
      _setting.get(SettingBoxKey.motionFollowSystemReduce, defaultValue: true);
  static set motionFollowSystemReduce(bool value) =>
      _setting.put(SettingBoxKey.motionFollowSystemReduce, value);

  static bool get uiTranslateUnifiedTerms =>
      _setting.get(SettingBoxKey.uiTranslateUnifiedTerms, defaultValue: true);
  static set uiTranslateUnifiedTerms(bool value) =>
      _setting.put(SettingBoxKey.uiTranslateUnifiedTerms, value);

  static bool get lowSpecDeviceChecked =>
      _setting.get(SettingBoxKey.lowSpecDeviceChecked, defaultValue: false);
  static set lowSpecDeviceChecked(bool value) =>
      _setting.put(SettingBoxKey.lowSpecDeviceChecked, value);

  static bool get lowSpecMotionPromptPending => _setting.get(
    SettingBoxKey.lowSpecMotionPromptPending,
    defaultValue: false,
  );
  static set lowSpecMotionPromptPending(bool value) =>
      _setting.put(SettingBoxKey.lowSpecMotionPromptPending, value);

  static bool get lowSpecMotionPromptShown =>
      _setting.get(SettingBoxKey.lowSpecMotionPromptShown, defaultValue: false);
  static set lowSpecMotionPromptShown(bool value) =>
      _setting.put(SettingBoxKey.lowSpecMotionPromptShown, value);
}
