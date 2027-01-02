import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:io';

import 'package:PiliPlus/models/common/video/audio_quality.dart';
import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/models/common/video/live_quality.dart';
import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/models/common/video/video_quality.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/widgets/cdn_node_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/cdn_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/ordered_multi_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/plugin/pl_player/models/audio_output_type.dart';
import 'package:PiliPlus/plugin/pl_player/models/hwdec_type.dart';
import 'package:PiliPlus/services/service_locator.dart';
import 'package:PiliPlus/utils/cdn_region.dart';
import 'package:PiliPlus/utils/filtering_text.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/media_proxy.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/design/design.dart';

List<SettingsModel> get videoSettings => [
  SwitchModel(
    title: uiTx('开启硬解'),
    subtitle: uiTx('以较低功耗播放视频，若异常卡死请关闭'),
    leading: const Icon(Icons.flash_on_outlined),
    setKey: SettingBoxKey.enableHA,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('免登录1080P'),
    subtitle: uiTx('免登录查看1080P视频'),
    leading: const Icon(Icons.hd_outlined),
    setKey: SettingBoxKey.p1080,
    defaultVal: true,
  ),
  NormalModel(
    title: uiTx('B站定向流量支持'),
    subtitle: uiTx('若套餐含B站定向流量，则会自动使用。可查阅运营商的流量记录确认。'),
    leading: const Icon(Icons.perm_data_setting_outlined),
    getTrailing: (theme) => IgnorePointer(
      child: Transform.scale(
        scale: 0.8,
        alignment: Alignment.centerRight,
        child: Switch(
          value: true,
          onChanged: (_) {},
          thumbIcon: WidgetStateProperty.all(
            const Icon(Icons.lock_outline_rounded),
          ),
        ),
      ),
    ),
  ),
  NormalModel(
    title: uiTx('CDN 设置'),
    leading: const Icon(MdiIcons.cloudPlusOutline),
    getSubtitle: () => uiTxP('当前使用：{0}，部分 CDN 可能失效，如无法播放请尝试切换{1}', [
      VideoUtils.effectiveCdnDesc(),
      Pref.useAppPlayUrl
          ? uiTx(
              '（已开启「直链取流与官方 APP 一致」：点播直链不改写主机，'
              '此处指定的节点对点播不生效，仍对直播/下载生效；'
              '点播改用下面的「线路地区」挑选线路）',
            )
          : '',
    ]),
    onTap: _showCDNDialog,
  ),
  NormalModel(
    title: uiTx('线路地区'),
    leading: const Icon(Icons.public),
    getSubtitle: () {
      final detected = CdnRegionResolver.detected;
      if (CdnRegionResolver.isManual) {
        return uiTxP('手动指定：{0}', [uiTx(Pref.cdnRegion.desc)]);
      }
      // 海外用户必须优先海外线路，否则视频流会被大陆镜像饿死
      // （画面卡住、丢帧而声音照常）。识别结果直接决定这件事，所以展示出来。
      return detected == null
          ? uiTx('自动识别（尚未识别，将按其他地区处理）')
          : uiTxP('自动识别：{0}', [uiTx(detected.desc)]);
    },
    onTap: _showCdnRegionDialog,
  ),
  NormalModel(
    title: uiTx('直播 CDN 设置'),
    leading: const Icon(MdiIcons.cloudPlusOutline),
    getSubtitle: () => uiTxP('当前使用：{0}', [Pref.liveCdnUrl ?? uiTx('默认')]),
    onTap: _showLiveCDNDialog,
  ),
  SwitchModel(
    title: uiTx('CDN 测速'),
    leading: const Icon(Icons.speed),
    subtitle: uiTx('测速通过模拟加载视频实现，注意流量消耗，结果仅供参考'),
    setKey: SettingBoxKey.cdnSpeedTest,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('音频不跟随 CDN 设置'),
    subtitle: uiTx('直接采用备用 URL，可解决部分视频无声'),
    leading: const Icon(MdiIcons.musicNotePlus),
    setKey: SettingBoxKey.disableAudioCDN,
    defaultVal: false,
    onChanged: (value) => VideoUtils.disableAudioCDN = value,
  ),
  SwitchModel(
    title: uiTx('直链取流与官方 APP 一致'),
    subtitle: uiTx(
      '默认开启：视频/音频直链改用官方 APP 的取流接口（gRPC PlayView），'
      '并按 APP 的方式请求（APP UA、不带 Referer、不改写主机）。'
      '线路按「线路地区」在 B 站下发的候选里挑选。'
      '关闭则退回网页端取流（网页端直链只认「Safari UA + Referer」这一种组合，'
      '部分海外线路会因此 403 或限速）',
    ),
    leading: const Icon(Icons.app_shortcut_outlined),
    setKey: SettingBoxKey.useAppPlayUrl,
    defaultVal: true,
  ),
  if (Platform.isAndroid || Platform.isIOS)
    NormalModel(
      title: uiTx('半屏默认画质'),
      leading: const Icon(Icons.video_settings_outlined),
      getSubtitle: () {
        final qa = Pref.defaultVideoQaHalfScreen;
        if (qa == null) {
          return uiTxP('跟随全屏画质（WiFi {0}｜蜂窝 {1}）', [
            VideoQuality.fromCode(Pref.defaultVideoQa).desc,
            VideoQuality.fromCode(Pref.defaultVideoQaCellular).desc,
          ]);
        }
        // 半屏实际画质 = min(半屏设置, 当前网络的全屏画质)，被夹持时提示实际值
        final clamped = [
          if (Pref.defaultVideoQa < qa)
            uiTxP('WiFi 下实际 {0}', [
              VideoQuality.fromCode(Pref.defaultVideoQa).desc,
            ]),
          if (Pref.defaultVideoQaCellular < qa)
            uiTxP('蜂窝下实际 {0}', [
              VideoQuality.fromCode(Pref.defaultVideoQaCellular).desc,
            ]),
        ];
        final desc = VideoQuality.fromCode(qa).desc;
        // desc 已是译文（VideoQuality.desc 走 getter 翻译），这里只译模板
        return clamped.isEmpty
            ? uiTxP('当前画质：{0}', [desc])
            : uiTxP('当前画质：{0}（{1}）', [desc, clamped.join('｜')]);
      },
      onTap: _showVideoQaHalfScreenDialog,
    ),
  NormalModel(
    title: uiTx('全屏默认画质'),
    leading: const Icon(Icons.video_settings_outlined),
    getSubtitle: () =>
        uiTxP('当前画质：{0}', [VideoQuality.fromCode(Pref.defaultVideoQa).desc]),
    onTap: _showVideoQaDialog,
  ),
  NormalModel(
    title: uiTx('全屏蜂窝网络画质'),
    leading: const Icon(Icons.video_settings_outlined),
    getSubtitle: () => uiTxP('当前画质：{0}', [
      VideoQuality.fromCode(Pref.defaultVideoQaCellular).desc,
    ]),
    onTap: _showVideoCellularQaDialog,
  ),
  NormalModel(
    title: uiTx('默认音质'),
    leading: const Icon(Icons.music_video_outlined),
    getSubtitle: () =>
        uiTxP('当前音质：{0}', [AudioQuality.fromCode(Pref.defaultAudioQa).desc]),
    onTap: _showAudioQaDialog,
  ),
  NormalModel(
    title: uiTx('蜂窝网络音质'),
    leading: const Icon(Icons.music_video_outlined),
    getSubtitle: () => uiTxP('当前音质：{0}', [
      AudioQuality.fromCode(Pref.defaultAudioQaCellular).desc,
    ]),
    onTap: _showAudioCellularQaDialog,
  ),
  NormalModel(
    title: uiTx('直播默认画质'),
    leading: const Icon(Icons.video_settings_outlined),
    getSubtitle: () =>
        uiTxP('当前画质：{0}', [LiveQuality.fromCode(Pref.liveQuality)?.desc]),
    onTap: _showLiveQaDialog,
  ),
  NormalModel(
    title: uiTx('蜂窝网络直播默认画质'),
    leading: const Icon(Icons.video_settings_outlined),
    getSubtitle: () => uiTxP('当前画质：{0}', [
      LiveQuality.fromCode(Pref.liveQualityCellular)?.desc,
    ]),
    onTap: _showLiveCellularQaDialog,
  ),
  NormalModel(
    title: uiTx('首选解码格式'),
    leading: const Icon(Icons.movie_creation_outlined),
    getSubtitle: () => uiTxP('首选解码格式：{0}，请根据设备支持情况与需求调整', [
      Pref.preferCodecs.map((i) => i.name).join(', '),
    ]),
    onTap: _showCodecsDialog,
  ),
  NormalModel(
    title: uiTx('蜂窝网络首选解码格式'),
    leading: const Icon(Icons.movie_creation_outlined),
    getSubtitle: () => uiTxP('首选解码格式：{0}，请根据设备支持情况与需求调整', [
      Pref.preferCodecsCellular.map((i) => i.name).join(', '),
    ]),
    onTap: _showCellularCodecsDialog,
  ),
  if (kDebugMode || Platform.isAndroid)
    NormalModel(
      title: uiTx('音频输出设备'),
      leading: const Icon(Icons.speaker_outlined),
      getSubtitle: () => uiTxP('当前：{0}', [Pref.audioOutput]),
      onTap: _showAudioOutputDialog,
    ),
  SwitchModel(
    title: uiTx('允许与其他应用同时播放'),
    subtitle:
        '开启后支持与其他应用的音频同时播放。'
        '${Platform.isIOS ? '\n开启后锁屏/通知栏/控制中心/车载不会显示正在播放的歌曲且不支持线控和Siri切歌（测试功能）' : ''}',
    leading: const Icon(Icons.compare_arrows_outlined),
    setKey: SettingBoxKey.mixWithOthers,
    defaultVal: false,
    onChanged: (value) {
      audioSessionHandler?.reconfigure();
    },
  ),
  NormalModel(
    title: uiTx('缓冲大小'),
    leading: const Icon(Icons.storage_outlined),
    getSubtitle: () =>
        '${uiTx('当前')}${uiColonSep()}${Pref.bufferSize}MB${uiTx('。点播视频的前向和后向缓冲区大小（此选项即 mpv 的 --demuxer-max-bytes，--demuxer-max-back-bytes）。直播流请设置下方的直播缓冲大小')}',
    onTap: _showBufferSizeDialog,
  ),
  NormalModel(
    title: uiTx('缓冲时长'),
    leading: const Icon(Icons.av_timer),
    getSubtitle: () =>
        '${uiTx('当前')}${uiColonSep()}${Pref.bufferSec}s${uiTx('。点播视频的实际缓冲为大小与时长二者的最小值（此选项即 mpv 的 --cache-secs）。直播流该选项无效，请设置下方的直播缓冲时长')}',
    onTap: _showBufferSecDialog,
  ),
  NormalModel(
    title: uiTx('媒体层多连接代理'),
    leading: const Icon(Icons.multiple_stop_outlined),
    getSubtitle: () => Pref.mediaProxyConns <= 1
        ? uiTx('已关闭：内核单连接拉流。开启后由 App 把音视频流拆成多条连接并发下载，弱网或高延迟下起播/拖动更快')
        : uiTxP('当前：{0} 条连接（视频与音频都生效，默认开启）', [Pref.mediaProxyConns]),
    onTap: _showMediaProxyDialog,
  ),
  NormalModel(
    title: uiTx('直播缓冲大小'),
    leading: const Icon(Icons.storage_outlined),
    getSubtitle: () => Pref.liveBufferSize > 0
        ? '${uiTx('当前')}${uiColonSep()}${Pref.liveBufferSize}MB'
        : uiTxP('当前：跟随缓冲大小（{0}MB）。仅对直播流生效，小于等于 0 时使用缓冲大小的 2 倍（此选项即 mpv 的 --demuxer-max-bytes）', [
            (Pref.bufferSize * 2).toStringAsFixed(0),
          ]),
    onTap: _showLiveBufferSizeDialog,
  ),
  NormalModel(
    title: uiTx('直播缓冲时长'),
    leading: const Icon(Icons.av_timer),
    getSubtitle: () => Pref.liveBufferSec > 0
        ? '${uiTx('当前')}${uiColonSep()}${Pref.liveBufferSec}s'
        : '${uiTx('当前')}${uiColonSep()}${uiTx('不限制')}${uiTx('。仅对直播流生效，大于 0 时可限制直播缓冲时长以降低延迟（此选项即 mpv 的 --cache-secs）')}',
    onTap: _showLiveBufferSecDialog,
  ),
  NormalModel(
    title: uiTx('自动同步'),
    leading: const Icon(Icons.sync_rounded),
    getSubtitle: () => '当前：${Pref.autosync}（此项即mpv的--autosync）',
    onTap: _showAutoSyncDialog,
  ),
  NormalModel(
    title: uiTx('视频同步'),
    leading: const Icon(Icons.view_timeline_outlined),
    getSubtitle: () => '当前：${Pref.videoSync}（此项即mpv的--video-sync）',
    onTap: _showVideoSyncDialog,
  ),
  NormalModel(
    title: uiTx('硬解模式'),
    leading: const Icon(Icons.memory_outlined),
    getSubtitle: () => '当前：${Pref.hardwareDecoding}（此项即mpv的--hwdec）',
    onTap: _showHwDecDialog,
  ),
];

Future<void> _showCdnRegionDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<CdnRegion>(
    context: context,
    builder: (context) => SelectDialog<CdnRegion>(
      title: uiTx('线路地区'),
      value: Pref.cdnRegion,
      // SelectDialog 只对 title 做翻译，选项文本要自己过一遍 uiTx
      values: CdnRegion.values.map((e) => (e, uiTx(e.desc))).toList(),
    ),
  );
  if (res == null) {
    return;
  }
  Pref.cdnRegion = res;
  if (res == CdnRegion.auto) {
    // 选「自动识别」时立刻重识别一次，让用户马上看到识别结果
    final detected = await CdnRegionResolver.ensureDetected(force: true);
    SmartDialog.showToast(
      detected == null
          ? uiTx('识别失败，将按其他地区处理')
          : '${uiTx('已识别为')}${uiColonSep()}${uiTx(detected.desc)}',
    );
  }
  setState();
}

Future<void> _showCDNDialog(BuildContext context, VoidCallback setState) async {
  final res = await showExpressiveDialog<CdnSelectResult>(
    context: context,
    builder: (context) => const CdnSelectDialog(),
  );
  if (res != null) {
    await applyCdnSelectResult(res);
    setState();
  }
}

Future<void> _showLiveCDNDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  String host = Pref.liveCdnUrl ?? '';
  String? res = await showExpressiveDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('输入CDN host')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            initialValue: host,
            autofocus: true,
            onChanged: (value) => host = value,
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            icon: const Icon(Icons.travel_explore_outlined, size: 18),
            label: Text(uiTx('从节点列表选择')),
            onPressed: () async {
              final node = await showExpressiveDialog<String>(
                context: context,
                builder: (context) => const CdnNodeDialog(isLive: true),
              );
              if (node != null && context.mounted) {
                Navigator.pop(context, node);
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () => Get.back(result: host),
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
  if (res != null) {
    if (res.isEmpty) {
      res = null;
      await GStorage.setting.delete(SettingBoxKey.liveCdnUrl);
    } else {
      if (!res.startsWith('http')) {
        res = 'https://$res';
      }
      await GStorage.setting.put(SettingBoxKey.liveCdnUrl, res);
    }
    VideoUtils.liveCdnUrl = res;
    setState();
  }
}

Future<void> _showVideoQaDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('全屏默认画质'),
      value: Pref.defaultVideoQa,
      values: VideoQuality.values.map((e) => (e.code, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.defaultVideoQa, res);
    setState();
  }
}

Future<void> _showVideoQaHalfScreenDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final currentQa = Pref.defaultVideoQaHalfScreen;
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('半屏默认画质'),
      value: currentQa ?? -1,
      values: [
        (-1, '跟随全屏画质'),
        ...VideoQuality.values.map((e) => (e.code, e.desc)),
      ],
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.defaultVideoQaHalfScreen, res);
    setState();
  }
}

Future<void> _showVideoCellularQaDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('全屏蜂窝网络画质'),
      value: Pref.defaultVideoQaCellular,
      values: VideoQuality.values.map((e) => (e.code, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(
      SettingBoxKey.defaultVideoQaCellular,
      res,
    );
    setState();
  }
}

Future<void> _showAudioQaDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('默认音质'),
      value: Pref.defaultAudioQa,
      values: AudioQuality.values.map((e) => (e.code, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.defaultAudioQa, res);
    setState();
  }
}

Future<void> _showAudioCellularQaDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('蜂窝网络音质'),
      value: Pref.defaultAudioQaCellular,
      values: AudioQuality.values.map((e) => (e.code, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(
      SettingBoxKey.defaultAudioQaCellular,
      res,
    );
    setState();
  }
}

Future<void> _showLiveQaDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('直播默认画质'),
      value: Pref.liveQuality,
      values: LiveQuality.values.map((e) => (e.code, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.liveQuality, res);
    setState();
  }
}

Future<void> _showLiveCellularQaDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<int>(
    context: context,
    builder: (context) => SelectDialog<int>(
      title: uiTx('蜂窝网络直播默认画质'),
      value: Pref.liveQualityCellular,
      values: LiveQuality.values.map((e) => (e.code, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.liveQualityCellular, res);
    setState();
  }
}

Future<void> _showCodecsDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<List<VideoDecodeFormatType>>(
    context: context,
    builder: (context) => OrderedMultiSelectDialog<VideoDecodeFormatType>(
      title: uiTx('首选解码格式'),
      initValues: Pref.preferCodecs,
      values: {for (final e in VideoDecodeFormatType.values) e: e.name},
    ),
  );
  if (res != null && res.isNotEmpty) {
    await GStorage.setting.put(
      SettingBoxKey.preferCodecs,
      res.map((i) => i.name).toList(),
    );
    setState();
  }
}

Future<void> _showCellularCodecsDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<List<VideoDecodeFormatType>>(
    context: context,
    builder: (context) => OrderedMultiSelectDialog<VideoDecodeFormatType>(
      title: uiTx('蜂窝网络首选解码格式'),
      initValues: Pref.preferCodecsCellular,
      values: {for (final e in VideoDecodeFormatType.values) e: e.name},
    ),
  );
  if (res != null && res.isNotEmpty) {
    await GStorage.setting.put(
      SettingBoxKey.preferCodecsCellular,
      res.map((i) => i.name).toList(),
    );
    setState();
  }
}

Future<void> _showAudioOutputDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<List<String>>(
    context: context,
    builder: (context) => OrderedMultiSelectDialog<String>(
      title: uiTx('音频输出设备'),
      initValues: Pref.audioOutput.split(','),
      values: {
        for (final e in AudioOutput.values) e.name: e.label,
      },
    ),
  );
  if (res != null && res.isNotEmpty) {
    await GStorage.setting.put(
      SettingBoxKey.audioOutput,
      res.join(','),
    );
    setState();
  }
}

Future<void> _showMediaProxyDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<String>(
    context: context,
    builder: (context) => SelectDialog<String>(
      title: uiTx('媒体层多连接代理'),
      value: '${Pref.mediaProxyConns}',
      values: const [
        ('0', '关闭（默认）'),
        ('1', '1 条连接'),
        ('2', '2 条连接'),
        ('4', '4 条连接'),
      ].map((e) => (e.$1, uiTx(e.$2))).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(
      SettingBoxKey.mediaProxyConns,
      int.tryParse(res) ?? 0,
    );
    if (Pref.mediaProxyConns > 1) {
      await MediaProxy.ensureStarted();
    }
    setState();
  }
}

Future<void> _showVideoSyncDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<String>(
    context: context,
    builder: (context) => SelectDialog<String>(
      title: uiTx('视频同步'),
      value: Pref.videoSync,
      values: const [
        'audio',
        'display-resample',
        'display-resample-vdrop',
        'display-resample-desync',
        'display-tempo',
        'display-vdrop',
        'display-adrop',
        'display-desync',
        'desync',
      ].map((e) => (e, e)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.videoSync, res);
    setState();
  }
}

Future<void> _showHwDecDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<List<String>>(
    context: context,
    builder: (context) => OrderedMultiSelectDialog<String>(
      title: uiTx('硬解模式'),
      initValues: Pref.hardwareDecoding.split(','),
      values: {
        for (final e in HwDecType.values) e.hwdec: '${e.hwdec}\n${e.desc}',
      },
    ),
  );
  if (res != null && res.isNotEmpty) {
    await GStorage.setting.put(
      SettingBoxKey.hardwareDecoding,
      res.join(','),
    );
    setState();
  }
}

void _showAutoSyncDialog(BuildContext context, VoidCallback setState) {
  String autosync = Pref.autosync.toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('自动同步')),
      content: TextFormField(
        autofocus: true,
        initialValue: autosync,
        keyboardType: TextInputType.number,
        onChanged: (value) => autosync = value,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            try {
              // validate
              int.parse(autosync);
              Get.back();
              await GStorage.setting.put(SettingBoxKey.autosync, autosync);
              setState();
            } catch (e) {
              SmartDialog.showToast(e.toString());
            }
          },
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
}

void _showDecimalDialog(
  BuildContext context,
  VoidCallback setState, {
  required String key,
  required double defVal,
  required String title,
  required String? suffix,
}) {
  String value = (GStorage.setting.get(key) ?? defVal).toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextFormField(
        autofocus: true,
        initialValue: value,
        keyboardType: const .numberWithOptions(decimal: true),
        onChanged: (val) => value = val,
        inputFormatters: FilteringText.decimal,
        decoration: suffix == null ? null : InputDecoration(suffixText: suffix),
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            try {
              final val = double.parse(value);
              Get.back();
              await GStorage.setting.put(key, val);
              setState();
            } catch (e) {
              SmartDialog.showToast(e.toString());
            }
          },
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
}

void _showBufferSizeDialog(BuildContext context, VoidCallback setState) =>
    _showDecimalDialog(
      context,
      setState,
      key: SettingBoxKey.bufferSize,
      defVal: Pref.bufferSize,
      title: uiTx('缓冲大小'),
      suffix: 'MB',
    );

void _showBufferSecDialog(BuildContext context, VoidCallback setState) =>
    _showDecimalDialog(
      context,
      setState,
      key: SettingBoxKey.bufferSec,
      defVal: Pref.bufferSec,
      title: uiTx('缓冲时长'),
      suffix: 's',
    );

void _showLiveBufferSizeDialog(BuildContext context, VoidCallback setState) =>
    _showDecimalDialog(
      context,
      setState,
      key: SettingBoxKey.liveBufferSize,
      defVal: Pref.liveBufferSize,
      title: uiTx('直播缓冲大小'),
      suffix: 'MB',
    );

void _showLiveBufferSecDialog(BuildContext context, VoidCallback setState) =>
    _showDecimalDialog(
      context,
      setState,
      key: SettingBoxKey.liveBufferSec,
      defVal: Pref.liveBufferSec,
      title: uiTx('直播缓冲时长'),
      suffix: 's',
    );
