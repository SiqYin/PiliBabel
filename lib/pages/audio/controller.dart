import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';

import 'dart:async';
import 'dart:io' show Platform;

import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/grpc/audio.dart';
import 'package:PiliPlus/grpc/bilibili/app/listener/v1.pb.dart'
    show
        Author,
        BKArchive,
        DetailItem,
        PlayURLResp,
        PlaylistSource,
        PlayInfo,
        ThumbUpReq_ThumbType,
        ListOrder,
        DashItem,
        ResponseUrl;
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/constants.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/audio_normalization.dart';
import 'package:PiliPlus/models/common/video/audio_quality.dart';
import 'package:PiliPlus/models/video/play/url.dart' as http_model show Volume;
import 'package:PiliPlus/pages/common/common_intro_controller.dart'
    show FavMixin;
import 'package:PiliPlus/pages/dynamics_repost/view.dart';
import 'package:PiliPlus/pages/main_reply/view.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart'
    show kMaxVolume;
import 'package:PiliPlus/pages/sponsor_block/block_mixin.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/triple_mixin.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/services/service_locator.dart';
import 'package:PiliPlus/services/shutdown_timer_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/connectivity_utils.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/media_proxy.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/share_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:fixnum/fixnum.dart' show Int64;
import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/pages/download/utils/audio_cache_quality.dart';
import 'package:PiliPlus/pages/download/utils/cache_target.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/services/download/audio_cache_service.dart';
import 'package:PiliPlus/services/download/local_download_service.dart';
import 'package:PiliPlus/common/design/design.dart';

class AudioController extends GetxController
    with
        GetTickerProviderStateMixin,
        TripleMixin,
        FavMixin,
        BlockConfigMixin,
        BlockMixin,
        AudioNormalizationMixin {
  late Int64 id;
  late Int64 oid;
  late List<Int64> subId;
  late int itemType;
  Int64? extraId;
  late final PlaylistSource from;
  late final String heroTag;
  @override
  late final bool isUgc = itemType == 1;

  final audioItem = Rxn<DetailItem>();

  Future<void>? _initPlayerFuture;
  int _openGen = 0;
  @override
  Player? player;
  final RxBool playerReady = false.obs;
  late int cacheAudioQa;

  /// 起播加载提示（null = 不显示）。
  ///
  /// 以前这里什么都不显示：取流慢、线路拉不动的时候，界面上只有两个 00:00，
  /// 用户根本看不出是在加载还是已经废了。现在加载/换线/重取都会写一句，
  /// 起播成功即清空。
  final RxnString loadHint = RxnString();

  /// 本次取流拿到的全部候选地址（主地址 + 备用 CDN），起播失败就顺次换下一条。
  List<String> _candidates = const [];
  int _candidateIndex = 0;

  /// 当前打开地址用的音量归一化参数，换线重开时要原样带上。
  http_model.Volume? _trackVolume;

  /// 全部候选都失败后「重新取流」的次数上限，防止在坏线路上无限重试。
  int _refetchRetries = 0;

  /// 起播看门狗：超过这个时长还没有任何媒体信息就认为这条线路拉不动。
  static const Duration _startTimeout = Duration(seconds: 10);

  /// `player.open(...)` 超时：避免底层 `lock.synchronized` 卡死时拖垮整条换线链路。
  static const Duration _openTimeout = Duration(seconds: 6);

  /// 重新取流的最大次数。
  static const int _maxRefetch = 2;

  Timer? _startWatchdog;

  /// 媒体是否已经真的起来（拿到时长或进入播放）。为 false 时才算「起播失败」。
  bool _playerStarted = false;

  /// 用户当前是否希望处于播放态（用于 open(play:) 与超时兜底对齐，避免竞态反转）。
  bool _wantPlaying = true;

  bool _failoverInFlight = false;
  DateTime? _lastFailoverAt;

  /// 最近一次 open 的时间。用来忽略「刚切走的那条流」在拆卸时冒出来的错误，
  /// 否则换线时会被对方的尾部报错推着连跳好几条候选。
  DateTime? _openedAt;

  /// 当前播放 URL 的令牌来源，决定媒体请求指纹。
  ///
  /// 音频 URL 有两个来源，指纹要求正好相反（实测，弄错必 403）：
  ///
  /// * [_TokenOrigin.app]——由本页 gRPC `bilibili.app.listener.v1.Listener/PlayURL`
  ///   自取流，或从视频页跳转时透传的视频页 `audioUrl`（视频页自己也是 gRPC
  ///   `PlayView` 的 APP 同源直链）。要**不带** Referer，UA 用官方 APP 的。
  /// * [_TokenOrigin.web]——`/x/player/wbi/playurl` 的 Web 令牌。要
  ///   `Referer: https://www.bilibili.com`，且 `upos-*-mirror*ov` 这类海外主机
  ///   只认 Safari/macOS 的 UA。
  ///
  /// 之前这里无论来源一律用 Web 指纹，导致 APP 令牌被带上非空 Referer，
  /// CDN 直接 403 ——表现就是听视频加载不出来、进度条时长恒为 00:00。
  _TokenOrigin _tokenOrigin = _TokenOrigin.app;

  /// 本次取流拿到的全部音频轨道。音质切换靠它在同一批轨道里换id 重新起播，
  /// 不必重新取流——与官方听视频的音质切换行为一致。
  List<DashItem> _audios = const [];

  /// 当前这批轨道里实际可用的音质，供UI 显示切换面板。
  /// durl 源下没有多轨，这里会被清空、面板随即消失；用 Rx 是因为取流不是
  /// 每次都发生，但 UI 必须跟着变。
  final RxList<AudioQuality> availableAudioQualities =
      RxList<AudioQuality>();

  /// 当前选中的音质。
  final Rx<AudioQuality> currentAudioQa = Pref.defaultAudioQuality.obs;

  /// 当前播放的媒体是否为本地已缓存文件（从缓存音频列表进入时是 file:// 直链）。
  /// 为 true 时页面不再提供「缓存音频」入口，避免把同一音频再缓存一遍。
  /// 切到播放列表里的其它网络曲目后会自动恢复为 false。
  final RxBool isFileSource = false.obs;

  late bool isDragging = false;
  final RxInt position = RxInt(0);
  final RxInt duration = RxInt(0);

  /// 服务端下发的总时长（秒）。CDN 分片被截断时 mpv 只会看到断点处的时长，
  /// 拿它当权威值，避免进度条凭空缩短、以及把提前 EOF 误判成「播完了」。
  int _apiDurationSeconds = 0;

  /// 最近一次打开的音频地址：提前 EOF 时用它重取一次（新连接通常落到别的节点）。
  String? _lastAudioUrl;

  /// 提前 EOF 的续播次数，防止在坏节点上反复重试。
  int _truncationRetries = 0;

  late final AnimationController animController;

  List<StreamSubscription>? _subscriptions;

  int? index;
  List<DetailItem>? playlist;

  late double speed = 1.0;

  late final Rx<PlayRepeat> playMode = Pref.audioPlayMode.obs;

  @override
  late final isLogin = Accounts.main.isLogin;

  Duration? _start;
  VideoDetailController? _videoDetailController;

  String? _prev;
  String? _next;
  bool get reachStart => _prev == null;

  ListOrder order = ListOrder.ORDER_NORMAL;

  double? _lastVolume;
  late final RxDouble desktopVolume = RxDouble(Pref.desktopVolume);

  void toggleVolume() {
    if (_lastVolume == null) {
      _lastVolume = desktopVolume.value;
      setVolume(0, clearLastVolme: false);
    } else {
      setVolume(_lastVolume!);
    }
  }

  void setVolume(double volume, {bool clearLastVolme = true}) {
    if (clearLastVolme) {
      _lastVolume = null;
    }
    desktopVolume.value = volume;
    setVolumeCapped(player, volume);
  }

  void syncVolume([_]) {
    final volume = desktopVolume.value;
    if (PlPlayerController.instance case final instance?) {
      instance
        ..volume.value = volume
        ..setVolumeCapped(instance.videoPlayerController, volume);
    }
    GStorage.setting.put(SettingBoxKey.desktopVolume, volume.toPrecision(3));
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    oid = Int64(args['oid']);
    final id = args['id'];
    this.id = id != null ? Int64(id) : oid;
    subId = (args['subId'] as List<int>?)?.map(Int64.new).toList() ?? [oid];
    itemType = args['itemType'];
    from = args['from'];
    heroTag = args['heroTag'];
    _start = args['start'];
    final int? extraId = args['extraId'];
    if (extraId != null) {
      this.extraId = Int64(extraId);
    }
    if (args['heroTag'] case String heroTag) {
      try {
        _videoDetailController = Get.find<VideoDetailController>(tag: heroTag);
      } catch (_) {}
    }

    _queryPlayList(isInit: true);

    // 听视频是本页**自己的**播放链路，不继承视频页的任何加载结果。
    //
    // 历史上这里会接手视频页透传的 `audioUrl` 直接 open。问题在于：那条直链是
    // 视频页那一次取流的产物，视频加载不出来时它要么根本没拿到，要么是一张在当前
    // 线路上拉不动（甚至已过期）的地址；照着它开，听视频就跟着视频一起死——
    // 而听视频恰恰是「视频放不出来」时的退路。所以网络源一律自己重新取流（一次
    // gRPC，几百毫秒），只把本地缓存文件直链当例外放行。
    final String? localSource = switch (args['audioUrl']) {
      final String url when url.startsWith('file:') => url,
      _ => null,
    };
    if (localSource != null) {
      isFileSource.value = true;
      final offlineTitle = args['offlineTitle'] as String?;
      if (offlineTitle != null && offlineTitle.isNotEmpty) {
        final offlineCover = args['offlineCover'] as String? ?? '';
        final offlineOwnerName = args['offlineOwnerName'] as String?;
        final offlineDurationSec = (args['offlineDurationSec'] as int?) ?? 0;
        if (offlineDurationSec > 0) {
          _apiDurationSeconds = offlineDurationSec;
          duration.value = offlineDurationSec * 1000;
        }
        audioItem.value = DetailItem(
          arc: BKArchive(
            oid: oid,
            title: offlineTitle,
            cover: offlineCover,
            duration: Int64(offlineDurationSec),
          ),
          owner: (offlineOwnerName != null && offlineOwnerName.isNotEmpty)
              ? Author(name: offlineOwnerName)
              : null,
        );
      }
      // 缓存音频：本地文件没有取流过程，音质只能沿用缓存时记下的那一档
      if (args['audioQa'] case final int qaCode) {
        currentAudioQa.value = AudioQuality.values.firstWhere(
          (e) => e.code == qaCode,
          orElse: () => Pref.defaultAudioQuality,
        );
      }
      _querySponsorBlock();
      _onOpenMedia(
        localSource,
        tokenOrigin: _TokenOrigin.app,
        volume: _videoDetailController?.volume,
      );
    }
    videoPlayerServiceHandler
      ?..onPlay = onPlay
      ..onPause = onPause
      ..onSeek = onSeek
      // 耳机播放/暂停键靠这个查询真实状态：本页用的是自己的 media_kit Player，
      // 没有 PlPlayerController 实例，handler 里那份「上报给系统」的 playing
      // 在这条路上不会被更新。
      ..isPlaying = isPlaying;

    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    if (shutdownTimerService.isActive) {
      shutdownTimerService
        ..onPause = onPause
        ..isPlaying = isPlaying;
    }

    // 网络源自己取流：不等连通性探测（那只是为了挑音质档位），请求立刻发出去。
    if (localSource == null) {
      _startPlayback();
    }
  }

  bool isPlaying() {
    return player?.state.playing ?? false;
  }

  /// 进页面后的第一步：自己取流、自己起播。与视频页完全无关。
  Future<void> _startPlayback() async {
    _wantPlaying = true;
    _querySponsorBlock();
    loadHint.value = '正在加载音频';
    await _queryPlayUrl();
  }

  /// 音质偏好要按当前网络类型取（蜂窝与 WiFi 是两档设置）。
  ///
  /// 只用于「在候选轨道里挑哪一条」，不参与任何加载判断，所以取流与它并行跑。
  Future<int> _resolveCacheAudioQa() async {
    try {
      final isWiFi = await ConnectivityUtils.isWiFi;
      return isWiFi ? Pref.defaultAudioQa : Pref.defaultAudioQaCellular;
    } catch (_) {
      return Pref.defaultAudioQa;
    }
  }

  Future<void>? onPlay() {
    _wantPlaying = true;
    animController.forward();
    audioSessionHandler?.setActive(true);
    return player?.play();
  }

  /// 单曲循环/单元素列表循环用到。
  ///
  /// 顺序很关键：media_kit 的 [Player.play] **只有在 `state.completed` 仍为 true**
  /// 时才会做真正的重播三步（seek(0) → playlist-pos=0 → 取消暂停）；而
  /// [Player.seek] 会把 `state.completed` 置为 false。所以"先 seek 再 play"会让
  /// play 退化成只把 pause 置 false 的空操作——EOF 时播放器本来就停在非暂停的
  /// idle 上（pause 已是 false），于是界面显示"正在播放"、进度条 00:00，声音却
  /// 永远不来，这就是「播完归零却不自动播」的成因。
  /// 因此这里直接 play()，让库自己走完成态重播；再用一次校验兜底。
  Future<void> _restartFromBeginning() async {
    final p = player;
    if (p == null) {
      return;
    }
    position.value = 0;
    try {
      await p.play();
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 250));
    if (p.state.playing &&
        p.state.position <= const Duration(milliseconds: 600)) {
      return; // 已经真的从头播起来了
    }
    // 兜底：completed 已被别的路径清掉时 play() 仍可能是空操作；先把 pause 置
    // true（保证随后的 play() 一定有实际动作），再回到起点起播。
    try {
      await p.pause();
      await p.seek(Duration.zero);
      await p.play();
    } catch (_) {}
  }

  Future<void>? onPause() {
    _wantPlaying = false;
    animController.reverse();
    audioSessionHandler?.setActive(false);
    return player?.pause();
  }

  Future<void>? onSeek(Duration duration) {
    if (kDebugMode) debugPrint('AudioController: onSeek to $duration');
    _videoDetailController?.syncPositionFromAudio(duration);
    return player?.seek(duration);
  }

  void _updateCurrItem(DetailItem item) {
    audioItem.value = item;
    hasLike.value = item.stat.hasLike_7;
    coinNum.value = item.stat.hasCoin_8 ? 2 : 0;
    hasFav.value = item.stat.hasFav;
    videoPlayerServiceHandler?.onVideoDetailChange(
      item,
      (subId.firstOrNull ?? oid).toInt(),
      heroTag,
    );
  }

  Future<void> _queryPlayList({
    bool isInit = false,
    bool isLoadPrev = false,
    bool isLoadNext = false,
  }) async {
    final res = await AudioGrpc.audioPlayList(
      id: id,
      oid: isInit ? oid : null,
      subId: isInit ? subId : null,
      itemType: isInit ? itemType : null,
      from: isInit ? from : null,
      next: isLoadPrev
          ? _prev
          : isLoadNext
          ? _next
          : null,
      extraId: extraId,
      order: order,
    );
    if (res case Success(:final response)) {
      if (isInit) {
        late final paginationReply = response.paginationReply;
        _prev = response.reachStart ? null : paginationReply.prev;
        _next = response.reachEnd ? null : paginationReply.next;
        final index = response.list.indexWhere((e) => e.item.oid == oid);
        if (index != -1) {
          this.index = index;
          _updateCurrItem(response.list[index]);
          playlist = response.list;
        }
      } else if (isLoadPrev) {
        _prev = response.reachStart ? null : response.paginationReply.prev;
        if (response.list.isNotEmpty) {
          index += response.list.length;
          playlist?.insertAll(0, response.list);
        }
      } else if (isLoadNext) {
        _next = response.reachEnd ? null : response.paginationReply.next;
        if (response.list.isNotEmpty) {
          playlist?.addAll(response.list);
        }
      }
    } else if (!isFileSource.value) {
      res.toast();
    }
  }

  @pragma('vm:notify-debugger-on-exception')
  void _querySponsorBlock() {
    if (isUgc && enableSponsorBlock) {
      try {
        final bvid = IdUtils.av2bv(oid.toInt());
        final cid = subId.first.toInt();
        querySponsorBlock(bvid: bvid, cid: cid);
      } catch (_) {}
    }
  }

  Future<bool> _queryPlayUrl({bool reResolve = false}) async {
    _querySponsorBlock();
    // 音质偏好与取流并行：偏好只决定「选哪条轨道」，不该挡在取流前面。
    final qaFuture = _resolveCacheAudioQa();
    // C2 切集预取：命中就用预取结果，不再重新取流；没命中照常请求
    final cached = reResolve
        ? null
        : _prefetchCache.remove(_prefetchKey(itemType, oid, subId));
    final LoadingState<PlayURLResp> res;
    if (cached != null) {
      cacheAudioQa = await qaFuture;
      res = Success(cached);
    } else {
      final fetching = AudioGrpc.audioPlayUrl(
        itemType: itemType,
        oid: oid,
        subId: subId,
      );
      cacheAudioQa = await qaFuture;
      res = await fetching;
    }
    if (res case Success(:final response)) {
      // 必须回传解析结果：之前这里无条件 return true，导致取流失败被上层
      // playIndex/playNext 当成成功，继续跑后续状态更新。
      return _onPlay(response);
    } else {
      loadHint.value = null;
      res.toast();
      return false;
    }
  }

  /// 解析取流响应并起播。返回是否真的拿到了可播放的地址。
  ///
  /// 原来这里对 playInfo 为空 / audios 为空 / durls 为空三种情况都是静默
  /// `return`，而 [_queryPlayUrl] 无论解析成败都 `return true`，于是失败被
  /// 完全吞掉：界面 player 已建但 duration 永远是 0，显示 00:00，用户看不到
  /// 任何错误。现在逐个分支都明确反馈。
  bool _onPlay(PlayURLResp data) {
    _apiDurationSeconds = 0;
    final PlayInfo? playInfo = data.playerInfo.values.firstOrNull;
    if (playInfo == null) {
      loadHint.value = null;
      SmartDialog.showToast(uiTx('音频取流失败：未返回可播放信息'));
      return false;
    }
    http_model.Volume? volume;
    if (playInfo.hasVolume()) {
      final volumeInfo = playInfo.volume;
      volume = http_model.Volume(
        measuredI: volumeInfo.measuredI,
        measuredLra: volumeInfo.measuredLra,
        measuredTp: volumeInfo.measuredTp,
        measuredThreshold: volumeInfo.measuredThreshold,
        targetOffset: volumeInfo.targetOffset,
        targetI: volumeInfo.targetI,
        targetTp: volumeInfo.targetTp,
      );
    }
    if (playInfo.hasPlayDash()) {
      final playDash = playInfo.playDash;
      final audios = playDash.audio;
      if (audios.isEmpty) {
        loadHint.value = null;
        SmartDialog.showToast(uiTx('音频取流失败：未返回音频轨道'));
        return false;
      }
      // 服务端直接给了总时长，先填上。这样即使后续起播失败，界面也能显示真实
      // 时长而不是 00:00 —— 之前 duration 只等mpv 的 stream.duration 事件，
      // 一旦CDN 403 就永远是 0。
      if (playDash.duration > 0) {
        _apiDurationSeconds = playDash.duration;
        duration.value = playDash.duration;      }
      // 记下整批轨道，供音质切换时直接换轨道重播，不再二次取流。
      _audios = List.of(audios);
      _refreshAvailableQualities();
      final audio = _pickAudioTrack(cacheAudioQa);
      // listener gRPC 与视频 PlayView 同为 APP 同源直链，令牌与主机、指纹绑定，
      // 必须按官方下发顺序直接用第一条，不能挑海外候选或改写主机（v0.1.8 教训）。
      // 主地址起不来时再顺次换备用地址（见 [_fallbackToNextLine]）。
      _openWithCandidates(
        _orderedCandidates(audio.playUrls),
        volume: volume,
        recreatePlayer: _refetchRetries > 0,
      );
      return true;
    } else if (playInfo.hasPlayUrl()) {
      final playUrl = playInfo.playUrl;
      final durls = playUrl.durl;
      if (durls.isEmpty) {
        loadHint.value = null;
        SmartDialog.showToast(uiTx('音频取流失败：未返回音频地址'));
        return false;
      }
      final durl = durls.first;
      position.value = 0;
      // durl 是单文件、不可再切音质，清空轨道列表让面板回到不可选状态。
      _audios = const [];
      availableAudioQualities.clear();
      _openWithCandidates(
        _orderedCandidates(durl.playUrls),
        volume: volume,
        recreatePlayer: _refetchRetries > 0,
      );
      return true;
    }
    loadHint.value = null;
    SmartDialog.showToast(uiTx('音频取流失败：返回格式不受支持'));
    return false;
  }

  /// 把一次取流拿到的地址排成候选顺序：首选仍是 [VideoUtils.getCdnUrl] 挑出来的
  /// 那一条（海外用户会挑境外可用候选，大陆用户就是 B 站按 IP 就近的第一条），
  /// 其余地址原序跟在后面当备用线路。
  List<String> _orderedCandidates(Iterable<String> urls) {
    final list = urls.where((e) => e.isNotEmpty).toList();
    if (list.length < 2) return list;
    final first = VideoUtils.getCdnUrl(list, nativeOrder: true);
    return [first, ...list.where((e) => e != first)];
  }

  /// 打开一组候选地址里的第 [index] 条。
  ///
  /// 候选列表来自同一次取流（主地址 + 备用 CDN），都是 B 站为这台主机单独签发的
  /// 直链，换一条不会让签名失效——所以坏线路可以换，不能改写主机。
  Future<void> _openWithCandidates(
    List<String> candidates, {
    http_model.Volume? volume,
    bool recreatePlayer = false,
  }) async {
    if (candidates.isEmpty) {
      return;
    }
    _candidates = List<String>.of(candidates);
    _refetchRetries = 0;
    await _openCandidate(0, volume: volume, recreatePlayer: recreatePlayer);
  }

  /// 打开候选列表里的第 [index] 条并挂起起播看门狗。
  Future<void> _openCandidate(
    int index, {
    http_model.Volume? volume,
    bool recreatePlayer = false,
  }) async {
    if (index < 0 || index >= _candidates.length) return;
    _candidateIndex = index;
    _trackVolume = volume ?? _trackVolume;
    _playerStarted = false;
    loadHint.value = '正在加载音频';
    try {
      await _onOpenMedia(
        _candidates[index],
        tokenOrigin: _tokenOrigin,
        volume: volume,
        recreatePlayer: recreatePlayer,
      );
    } catch (e) {
      // open 本身失败（播放器被占/内核异常）：挂起起播看门狗按超时路径统一处理。
      _armStartWatchdog();
      if (kDebugMode) {
        debugPrint('AudioController: open media failed: $e');
      }
    }
  }

  /// 起播看门狗：到点还没拿到任何媒体信息就认为这条地址拉不动。
  ///
  /// 之前这里没有任何超时判断：地址过期或落到一台连不上的 CDN 上时，mpv 会
  /// 一直重连，界面上既没有声音也没有报错，就是「听视频加载不出来」。
  void _armStartWatchdog() {
    _startWatchdog?.cancel();
    _startWatchdog = Timer(_startTimeout, () {
      _startWatchdog = null;
      if (isClosed || _playerStarted) return;
      _fallbackToNextLine();
    });
  }

  void _markStarted() {
    _playerStarted = true;
    _refetchRetries = 0;
    _startWatchdog?.cancel();
    _startWatchdog = null;
    loadHint.value = null;
  }

  /// 起播失败：先换下一条候选地址，全换完再重新取流（拿新令牌/新主机）。
  Future<void> _fallbackToNextLine() async {
    if (isClosed || _failoverInFlight) return;
    // 本地缓存文件只有一条地址，换线没有意义
    if (isFileSource.value) {
      loadHint.value = null;
      return;
    }
    final now = DateTime.now();
    final last = _lastFailoverAt;
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      return;
    }
    _lastFailoverAt = now;
    _failoverInFlight = true;
    try {
      if (_candidateIndex + 1 < _candidates.length) {
        SmartDialog.showToast(uiTx('音频加载失败，正在切换备用线路'));
        await _openCandidate(
          _candidateIndex + 1,
          volume: _trackVolume,
          recreatePlayer: true,
        );
        return;
      }
      if (_refetchRetries < _maxRefetch) {
        _refetchRetries++;
        SmartDialog.showToast(uiTx('音频加载失败，正在重新获取播放地址'));
        loadHint.value = '正在重新获取播放地址';
        final ok = await _queryPlayUrl(reResolve: true);
        if (!ok) loadHint.value = null;
        return;
      }
      _startWatchdog?.cancel();
      _startWatchdog = null;
      loadHint.value = null;
      SmartDialog.showToast(uiTx('音频加载失败，请检查网络后重试'));
    } finally {
      _failoverInFlight = false;
    }
  }

  /// 在可用轨道里挑不高于 [target] 的最高音质；全都高于 [target] 时退到全局兜底
  /// （[IterableExt.findClosestTarget] 内部 `?? reduce`），不会返回空。
  DashItem _pickAudioTrack(int target) {
    return _audios.findClosestTarget(
      (e) => e.id <= target,
      (a, b) => a.id > b.id ? a : b,
    );
  }

  /// 依据当前这批轨道刷新可切换的音质列表（UI 读它决定显示哪几档）。
  void _refreshAvailableQualities() {
    final ids = _audios.map((e) => e.id).toSet();
    final list = AudioQuality.values.where((e) => ids.contains(e.code)).toList()
      ..sort((a, b) => b.code.compareTo(a.code));
    availableAudioQualities.value = list;
    // 预设为最高可用档，与官方「进页面即给最好音质」一致；用户改过则沿用。
    if (list.isNotEmpty) {
      final want = Pref.defaultAudioQa;
      currentAudioQa.value = list.firstWhere(
        (e) => e.code == want,
        orElse: () => list.first,
      );
    }
  }

  bool get canSwitchAudioQa => availableAudioQualities.length > 1;

  /// 切换音质：在同一批 DASH 轨道里换一条重播，保持播放位置。
  ///
  /// 官方听视频的音质切换同样只换轨道、不重新取流。切换后保留当前进度，
  /// 避免每次切音质都从头开始。
  Future<void> setAudioQa(AudioQuality qa) async {
    if (qa == currentAudioQa.value) return;
    if (_audios.isEmpty) {
      SmartDialog.showToast(uiTx('当前音源不支持切换音质'));
      return;
    }
    final track = _audios.where((e) => e.id == qa.code).firstOrNull;
    if (track == null) {
      SmartDialog.showToast(uiTx('该音质不可用'));
      return;
    }
    final resumeAt = position.value;
    currentAudioQa.value = qa;
    Pref.setDefaultAudioQuality(qa);
    await _openWithCandidates(
      _orderedCandidates(track.playUrls),
      volume: _trackVolume,
    );
    if (resumeAt > 0) {
      // 不同音质轨的时长可能有微小差异，seek 前确认媒体已就绪
      await Future.delayed(const Duration(milliseconds: 200));
      onSeek(Duration(seconds: resumeAt));
    }
  }

  Future<void> _onOpenMedia(
    String url, {
    _TokenOrigin tokenOrigin = _TokenOrigin.app,
    http_model.Volume? volume,
    bool isTruncationRetry = false,
    bool recreatePlayer = false,
  }) async {
    final gen = ++_openGen;
    _lastAudioUrl = url;
    // file:// 直链 = 播的是缓存音频里的本地文件；此时不再提供缓存入口
    isFileSource.value = url.startsWith('file:');
    isDragging = false;
    if (!isTruncationRetry) {
      _truncationRetries = 0;
      if (_start == null) {
        position.value = 0;
      }
    }
    if (recreatePlayer && player != null) {
      await _recreatePlayer();
    } else {
      await _initPlayerIfNeeded();
    }
    if (gen != _openGen || isClosed) return;
    // 音频也走多连接分片（E2）：先确保本机代理就绪，再拼地址；起不来就直连。
    if (!isFileSource.value && Pref.mediaProxyConns > 1) {
      await MediaProxy.ensureStarted();
    }
    if (gen != _openGen || isClosed) return;
    final p = player;
    if (p == null) return;
    // 音频 extras：只放滤镜等不含未转义逗号的参数；stream-lavf-o 必须在 open 前
    // 通过 setProperty 下发，避免 media_kit 拼接 Media.extras 时按逗号误拆。
    final extras = <String, String>{};
    audioFilterExtras(volume, map: extras);
    _tokenOrigin = tokenOrigin;
    final isApp = tokenOrigin == _TokenOrigin.app;
    final startPos = _start;
    _start = null;
    if (!isFileSource.value) {
      final lavfOpt = VideoUtils.isAkamaiUrl(url)
          ? 'reconnect=1,reconnect_streamed=1,reconnect_delay_max=2,multiple_requests=1,request_size=4194304'
          : 'reconnect=1,reconnect_streamed=1,reconnect_delay_max=2,multiple_requests=1';
      try {
        p
          ..setProperty('stream-lavf-o', lavfOpt)
          ..setProperty('http-persistent', 'yes');
      } catch (_) {}
    } else {
      try {
        p
          ..setProperty('stream-lavf-o', '')
          ..setProperty('vid', 'no');
      } catch (_) {}
    }
    p.setMediaHeader(
      // APP 令牌用官方 APP 的 UA；Web 令牌用 Safari UA——upos 的海外主机
      // （upos-*-mirror*ov）只认 Safari/macOS，其他 UA 一律 403。
      userAgent: isApp ? Constants.userAgent : BrowserUa.pc,
      // mpv 无法清除 referer 选项，所以 APP 令牌这里传空字符串而不是 null：
      // 空值等于「不发 Referer」，正是 APP 同源直链要求的指纹。
      referer: isApp ? '' : HttpString.baseUrl,
    );
    // 在真正调用 open 前再记录 _openedAt 并启动看门狗，避免 Player.create() 耗光宽限期。
    _openedAt = DateTime.now();
    _armStartWatchdog();
    try {
      await p
          .open(
            Media(
              _mediaUrl(url),
              start: startPos,
              extras: extras.isEmpty ? null : extras,
            ),
            play: _wantPlaying,
          )
          .timeout(_openTimeout);
      if (_wantPlaying) {
        audioSessionHandler?.setActive(true);
      }
    } catch (e) {
      if (gen != _openGen || isClosed) return;
      _playerStarted = false;
      if (kDebugMode) {
        debugPrint('AudioController: player.open failed/timed out: $e');
      }
      unawaited(_fallbackToNextLine());
    }
  }

  /// 音频源与视频共用同一套传输优化（E2）：多连接分片。
  ///
  /// 音频此前完全没接 MediaProxy，单连接顺序拉流在高延迟线路上很容易被播放追上
  /// （表现为卡一下）、拖动到未缓存位置要数秒甚至超时。`MediaProxy.wrap` 在关闭、
  /// 只连一条、异常或非 http 源时原样返回，所以这里可以直接用。
  String _mediaUrl(String url) => MediaProxy.wrap(
    url,
    scope: 'audio',
    noReferer: _tokenOrigin == _TokenOrigin.app,
  );

  Future<void> _recreatePlayer() async {
    final oldPlayer = player;
    _subscriptions?.forEach((e) => e.cancel());
    _subscriptions?.clear();
    _subscriptions = null;
    player = null;
    playerReady.value = false;
    _initPlayerFuture = null;
    if (oldPlayer != null) {
      try {
        oldPlayer
          ..setProperty('mute', 'yes')
          ..setProperty('pause', 'yes');
      } catch (_) {}
      unawaited(oldPlayer.dispose().catchError((_) {}));
    }
    await _initPlayerIfNeeded();
  }

  Future<void> _initPlayerIfNeeded() {
    if (player != null) {
      playerReady.value = true;
      return Future.value();
    }
    final inFlight = _initPlayerFuture;
    if (inFlight != null) return inFlight;

    final future = _createPlayer();
    _initPlayerFuture = future;
    return future.whenComplete(() {
      if (_initPlayerFuture == future) {
        _initPlayerFuture = null;
      }
    });
  }

  Future<void> _createPlayer() async {
    final initialVolume = PlatformUtils.isDesktop
        ? desktopVolume.value
        : (Pref.enableAppVolume ? 1.0 : Pref.playerVolume / 100);
    final Player created;
    try {
      created = await Player.create(
        configuration: PlayerConfiguration(
          options: {
            if (Platform.isAndroid) 'ao': Pref.audioOutput,
            'volume': (initialVolume <= 1.0 ? initialVolume * 100 : 100.0)
                .toString(),
            'volume-max': kMaxVolume.toString(),
            // C1.1 音频走专用缓存档（按时长给足，不按视频码率那套放大）
            ...Pref.initAudioBuffer(),
          },
        ),
      );
      if (initialVolume > 1.0) {
        await setVolumeCapped(created, initialVolume);
      }
    } catch (e, s) {
      // 建播放器失败（内核初始化不了、音频输出被占）必须允许下次重试。
      playerReady.value = false;
      if (kDebugMode) {
        debugPrint('AudioController: create player failed: $e\n$s');
      }
      return;
    }
    if (isClosed) {
      try {
        created
          ..setProperty('mute', 'yes')
          ..setProperty('pause', 'yes');
      } catch (_) {}
      unawaited(created.dispose().catchError((_) {}));
      return;
    }
    player = created;
    playerReady.value = true;
    _bindPlayerStreams();
  }

  @visibleForTesting
  void attachForTesting({
    required Player testPlayer,
    VideoDetailController? videoDetailController,
  }) {
    player = testPlayer;
    playerReady.value = true;
    _videoDetailController = videoDetailController;
    heroTag = videoDetailController?.heroTag ?? '';
    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _bindPlayerStreams();
  }

  @visibleForTesting
  void armWatchdogForTesting() {
    _playerStarted = false;
    loadHint.value = '正在加载音频';
    _armStartWatchdog();
  }

  /// 判断 libmpv 报错是否为真正的网络/起播致命错误（过滤选项解析、解码器提示等噪音）。
  @visibleForTesting
  static bool isFatalOpenError(String error) {
    final lower = error.toLowerCase();
    const ignored = [
      'error parsing option',
      'option not found',
      'error setting option',
      'unregistered id',
      'could not open codec',
      'cannot find codec',
      'error running',
    ];
    for (final s in ignored) {
      if (lower.contains(s)) return false;
    }
    const fatal = [
      'failed to open',
      'can not open',
      'cannot open',
      'http error',
      '403',
      '404',
      '410',
      '502',
      '503',
      '504',
      'tcp:',
      'tls:',
      'connection refused',
      'connection reset',
      'timed out',
      'name or service not known',
      'no route to host',
      'stream ends prematurely',
      'error reading http response',
      'invalid data found',
      'i/o error',
      'protocol not found',
      'server returned',
      'ffurl_read',
    ];
    for (final s in fatal) {
      if (lower.contains(s)) return true;
    }
    return false;
  }

  @visibleForTesting
  Future<void> openMediaForTesting(String url) => _onOpenMedia(url);

  @visibleForTesting
  bool get hasStartedForTesting => _playerStarted;

  void _bindPlayerStreams() {
    final boundPlayer = player!;
    final stream = boundPlayer.stream;
    _subscriptions = [
      stream.position.listen((position) {
        if (player != boundPlayer || isClosed) return;
        if (position > Duration.zero) _markStarted();
        if (isDragging) return;
        final seconds = position.inSeconds;
        if (seconds != this.position.value) {
          this.position.value = seconds;
          _videoDetailController?.syncPositionFromAudio(position);
          videoPlayerServiceHandler?.onPositionChange(position);
        }
      }),
      stream.duration.listen((duration) {
        if (player != boundPlayer || isClosed) return;
        final secs = duration.inSeconds;
        // 拿到时长说明这条线路真的拉通了，起播看门狗可以收工。
        if (secs > 0) _markStarted();
        // 服务端给的时长是权威值：流被截断时 mpv 报的是断点处的「时长」，
        // 无条件覆盖会让进度条凭空缩短，播到断点即 EOF。
        this.duration.value =
            (_apiDurationSeconds > 0 && secs < _apiDurationSeconds)
            ? _apiDurationSeconds
            : secs;
      }),
      stream.buffer.listen((buffer) {
        if (player != boundPlayer || isClosed) return;
        if (buffer > Duration.zero) _markStarted();
      }),
      stream.playing.listen((playing) {
        if (player != boundPlayer || isClosed) return;
        final PlayerStatus playerStatus;
        if (playing) {
          // 不在 playing=true 时提前调用 _markStarted()：media_kit 在 open()
          // 期间尚未收到任何媒体数据时就会先发一次合成 playing=true，提前消掉
          // 看门狗会让坏线路既不切备线又一直停在加载态。
          animController.forward();
          playerStatus = PlayerStatus.playing;
        } else {
          animController.reverse();
          playerStatus = PlayerStatus.paused;
        }
        videoPlayerServiceHandler?.onStatusChange(playerStatus, false, false);
      }),
      // 起播阶段 mpv 报错（地址 403、主机连不上、DNS 失败等）：换下一条候选。
      // 已经在播之后的零星错误不在这里处理，交给下面的 completed/提前 EOF 逻辑；
      // 刚 open 完的几百毫秒内也不受理——那是上一条流被拆掉时的尾部报错。
      stream.error.listen((error) {
        if (player != boundPlayer || isClosed) return;
        if (kDebugMode) {
          debugPrint('AudioController: stream error: $error');
        }
        if (_playerStarted || isClosed) {
          return;
        }
        if (!isFatalOpenError(error)) {
          return;
        }
        final openedAt = _openedAt;
        if (openedAt != null &&
            DateTime.now().difference(openedAt) <
                const Duration(milliseconds: 800)) {
          return;
        }
        _fallbackToNextLine();
      }),
      stream.completed.listen((completed) async {
        if (player != boundPlayer || isClosed) return;
        // completed:false 是 seek 之后库主动发出的"离开完成态"事件，不能当作
        // "本集播完"去上报状态，否则每次循环/拖动都会把媒体会话刷成已完成。
        if (!completed) {
          return;
        }
        // 拖拽进度条期间 player 可能短暂报 completed（seek 到末尾附近），
        // 不能当成真的播完去跳下一条或暂停。
        if (isDragging) {
          return;
        }
        // 提前 EOF：mpv 看到的时长明显短于服务端下发的总时长，说明这条流被截断了，
        // 不是真的播完（用户看到的就是「播到某一刻自动暂停、再点播放跳回 00:00 不动」）。
        // 重取一次地址并从断点前一点续播；同一条流反复截断时最多重试 2 次。
        final apiSeconds = _apiDurationSeconds;
        final seenSeconds = boundPlayer.state.duration.inSeconds;
        if (apiSeconds > 0 &&
            seenSeconds > 0 &&
            seenSeconds < apiSeconds * 0.98 &&
            _truncationRetries < 2 &&
            _lastAudioUrl != null) {
          _truncationRetries++;
          final resume = position.value > 2 ? position.value - 2 : 0;
          SmartDialog.showToast(uiTx('音频流提前结束，正在重新加载'));
          await _onOpenMedia(
            _lastAudioUrl!,
            isTruncationRetry: true,
            recreatePlayer: true,
          );
          if (resume > 0) {
            await Future.delayed(const Duration(milliseconds: 300));
            onSeek(Duration(seconds: resume));
          }
          return;
        }
        final dur = boundPlayer.state.duration;
        if (dur > Duration.zero) {
          _videoDetailController?.syncPositionFromAudio(dur);
        }
        videoPlayerServiceHandler?.onStatusChange(
          PlayerStatus.completed,
          false,
          false,
        );
        if (shutdownTimerService.isWaiting) {
          shutdownTimerService.handleWaiting();
        } else {
          switch (playMode.value) {
            case PlayRepeat.pause:
              break;
            case PlayRepeat.listOrder:
              playNext();
              break;
            case PlayRepeat.singleCycle:
              _restartFromBeginning();
              break;
            case PlayRepeat.listCycle:
              if (!playNext()) {
                if (index != null && index != 0 && playlist != null) {
                  playIndex(0);
                } else {
                  _restartFromBeginning();
                }
              }
              break;
            case PlayRepeat.autoPlayRelated:
              break;
          }
        }
      }),
    ];
  }

  @override
  Future<void> actionLikeVideo() async {
    if (!isLogin) {
      SmartDialog.showToast(uiTx('账号未登录'));
      return;
    }
    final newVal = !hasLike.value;
    final res = await AudioGrpc.audioThumbUp(
      oid: oid,
      subId: subId,
      itemType: itemType,
      type: newVal
          ? ThumbUpReq_ThumbType.LIKE
          : ThumbUpReq_ThumbType.CANCEL_LIKE,
    );
    if (res case Success(:final response)) {
      hasLike.value = newVal;
      try {
        audioItem.value!.stat
          ..hasLike_7 = newVal
          ..like += newVal ? 1 : -1;
        audioItem.refresh();
      } catch (_) {}
      SmartDialog.showToast(response.message);
    } else {
      res.toast();
    }
  }

  @override
  Future<void> actionTriple() async {
    if (!isLogin) {
      SmartDialog.showToast(uiTx('账号未登录'));
      return;
    }
    final res = await AudioGrpc.audioTripleLike(
      oid: oid,
      subId: subId,
      itemType: itemType,
    );
    if (res case Success(:final response)) {
      hasLike.value = true;
      if (response.coinOk && !hasCoin) {
        coinNum.value = 2;
        GlobalData().afterCoin(2);
        try {
          audioItem.value!.stat
            ..hasCoin_8 = true
            ..coin += 2;
          audioItem.refresh();
        } catch (_) {}
      }
      hasFav.value = true;
      if (!hasCoin) {
        SmartDialog.showToast(uiTx('投币失败'));
      } else {
        SmartDialog.showToast(uiTx('三连成功'));
      }
    } else {
      res.toast();
    }
  }

  @override
  int get copyright => audioItem.value?.arc.copyright ?? 1;

  @override
  Future<void> onPayCoin(int coin, bool coinWithLike) async {
    final res = await AudioGrpc.audioCoinAdd(
      oid: oid,
      subId: subId,
      itemType: itemType,
      num: coin,
      thumbUp: coinWithLike,
    );
    if (res.isSuccess) {
      final updateLike = !hasLike.value && coinWithLike;
      if (updateLike) {
        hasLike.value = true;
      }
      coinNum.value += coin;
      try {
        final stat = audioItem.value!.stat
          ..hasCoin_8 = true
          ..coin += coin;
        if (updateLike) {
          stat
            ..hasLike_7 = true
            ..like += 1;
        }
        audioItem.refresh();
      } catch (_) {}
      GlobalData().afterCoin(coin);
    } else {
      res.toast();
    }
  }

  @override
  void showFavBottomSheet(BuildContext context, {bool isLongPress = false}) {
    if (!isLogin) {
      SmartDialog.showToast(uiTx('账号未登录'));
      return;
    }
    if (enableQuickFav) {
      if (!isLongPress) {
        actionFavVideo(isQuick: true);
      } else {
        PageUtils.showFavBottomSheet(context: context, ctr: this);
      }
    } else if (!isLongPress) {
      PageUtils.showFavBottomSheet(context: context, ctr: this);
    }
  }

  void showReply() {
    MainReplyPage.toMainReplyPage(
      oid: oid.toInt(),
      replyType: isUgc ? 1 : 14,
      heroTag: heroTag,
    );
  }

  void actionShareVideo(BuildContext context) {
    final audioUrl = isUgc
        ? '${HttpString.baseUrl}/video/${IdUtils.av2bv(oid.toInt())}'
        : '${HttpString.baseUrl}/audio/au$oid';
    showExpressiveDialog(
      context: context,
      builder: (_) => SimpleDialog(
        clipBehavior: Clip.hardEdge,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          DialogOption(
            child: Text(uiTx('复制链接'), style: const TextStyle(fontSize: 14)),
            onPressed: () {
              Get.back();
              Utils.copyText(audioUrl);
            },
          ),
          DialogOption(
            child: Text(uiTx('其它app打开'), style: const TextStyle(fontSize: 14)),
            onPressed: () {
              Get.back();
              PageUtils.launchURL(audioUrl);
            },
          ),
          DialogOption(
            child: Text(uiTx('分享视频'), style: const TextStyle(fontSize: 14)),
            onPressed: () {
              Get.back();
              if (audioItem.value case DetailItem(:final arc, :final owner)) {
                ShareUtils.shareText(
                  '${arc.title} '
                  'UP主: ${owner.name}'
                  ' - $audioUrl',
                );
              }
            },
          ),
          if (isLogin)
            DialogOption(
              child: Text(uiTx('分享至动态'), style: const TextStyle(fontSize: 14)),
              onPressed: () {
                Get.back();
                if (audioItem.value case DetailItem(:final arc, :final owner)) {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (context) => RepostPanel(
                      rid: oid.toInt(),
                      dynType: isUgc ? 8 : 256,
                      pic: arc.cover,
                      title: arc.title,
                      uname: owner.name,
                    ),
                  );
                }
              },
            ),
          if (isUgc && isLogin)
            DialogOption(
              child: Text(uiTx('分享至消息'), style: const TextStyle(fontSize: 14)),
              onPressed: () {
                Get.back();
                if (audioItem.value case DetailItem(:final arc, :final owner)) {
                  try {
                    PageUtils.pmShare(
                      context,
                      content: {
                        "id": oid.toString(),
                        "title": arc.title,
                        "headline": arc.title,
                        "source": 5,
                        "thumb": arc.cover,
                        "author": owner.name,
                        "author_id": owner.mid.toString(),
                      },
                    );
                  } catch (e) {
                    SmartDialog.showToast(e.toString());
                  }
                }
              },
            ),
        ],
      ),
    );
  }

  bool _isEffectivelyPlaying(Player p) {
    try {
      final raw = p.getProperty('pause').trim();
      if (raw == 'yes') return false;
      if (raw == 'no') return true;
    } catch (_) {}
    return p.state.playing;
  }

  Future<void>? playOrPause() async {
    final p = player;
    if (p == null) return;
    final targetPlaying = !_isEffectivelyPlaying(p);
    _wantPlaying = targetPlaying;
    if (targetPlaying) {
      animController.forward();
    } else {
      animController.reverse();
    }
    audioSessionHandler?.setActive(targetPlaying);
    try {
      await (targetPlaying ? p.play() : p.pause()).timeout(
        const Duration(seconds: 2),
      );
    } on TimeoutException {
      // 显式 play()/pause() 无反转风险：若底层锁被慢线路阻塞，直接经 FFI 设置目标态。
      try {
        p.setProperty('pause', targetPlaying ? 'no' : 'yes');
      } catch (_) {}
    } catch (_) {}
  }

  bool playPrev() {
    if (index != null && playlist != null && player != null) {
      final prev = index! - 1;
      if (prev >= 0) {
        playIndex(prev);
        return true;
      }
    }
    return false;
  }

  bool playNext() {
    if (audioItem.rawValue case DetailItem(:final parts)) {
      if (parts.length > 1) {
        final subId = this.subId.firstOrNull;
        final nextIndex = parts.indexWhere((e) => e.subId == subId) + 1;
        if (nextIndex != 0 && nextIndex < parts.length) {
          final nextPart = parts[nextIndex];
          oid = nextPart.oid;
          this.subId = [nextPart.subId];
          _queryPlayUrl().then((res) {
            if (res) {
              _videoDetailController = null;
            }
          });
          return true;
        }
      }
    }
    if (index != null && playlist != null && player != null) {
      final next = index! + 1;
      if (next < playlist!.length) {
        if (next == playlist!.length - 1 && _next != null) {
          _queryPlayList(isLoadNext: true);
        }
        playIndex(next);
        return true;
      }
    }
    return false;
  }

  void playIndex(int index, {List<Int64>? subId}) {
    if (index == this.index && subId == null) return;
    _wantPlaying = true;
    this.index = index;
    final audioItem = playlist![index];
    final item = audioItem.item;
    oid = item.oid;
    this.subId =
        subId ??
        (item.subId.isNotEmpty ? item.subId : [audioItem.parts.first.subId]);
    itemType = item.itemType;
    _queryPlayUrl().then((res) {
      if (res) {
        _videoDetailController = null;
        _updateCurrItem(audioItem);
      }
    });
    // C2.1 切集预取：切到这一集的同时把下一集的取流结果先取回来
    unawaited(_prefetchNext(index));
  }

  /// C2 切集预取缓存：键是 itemType|oid|subId，最多留 2 条，防止无限增长
  static final Map<String, PlayURLResp> _prefetchCache =
      <String, PlayURLResp>{};

  static String _prefetchKey(int itemType, Int64 oid, List<Int64> subId) =>
      '$itemType|$oid|${subId.join(',')}';

  /// C2.1 对标官方 NativePreloaderEventListener：对下一条音频做预取（取流结果连同
  /// 头部信息一起缓存），切过去时 [_queryPlayUrl] 直接命中，不再重新取流。
  /// 只预取一条（当前集的下一集），失败静默，绝不影响正在播的这一集。
  Future<void> _prefetchNext(int index) async {
    try {
      final list = playlist;
      if (list == null || index + 1 >= list.length) {
        return;
      }
      final nextItem = list[index + 1];
      final item = nextItem.item;
      final nextOid = item.oid;
      final nextSubId =
          item.subId.isNotEmpty ? item.subId : [nextItem.parts.first.subId];
      final nextType = item.itemType;
      final key = _prefetchKey(nextType, nextOid, nextSubId);
      if (_prefetchCache.containsKey(key)) {
        return;
      }
      final res = await AudioGrpc.audioPlayUrl(
        itemType: nextType,
        oid: nextOid,
        subId: nextSubId,
      );
      if (res case Success(:final response)) {
        if (_prefetchCache.length >= 2) {
          _prefetchCache.remove(_prefetchCache.keys.first);
        }
        _prefetchCache[key] = response;
      }
    } catch (_) {
      // 预取失败不影响当前播放
    }
  }

  void setSpeed(double speed) {
    if (player case final player?) {
      this.speed = speed;
      player.setRate(speed);
      videoPlayerServiceHandler?.onSpeedChange(speed);
    }
  }

  @override
  (Object, int) get getFavRidType => (oid, isUgc ? 2 : 12);

  @override
  void updateFavCount(int count) {
    try {
      audioItem.value!.stat
        ..hasFav = count > 0
        ..favourite += count;
      audioItem.refresh();
    } catch (_) {}
  }

  Future<void> loadPrev(BuildContext context) async {
    if (_prev == null) return;
    final length = playlist!.length;
    await _queryPlayList(isLoadPrev: true);
    if (length != playlist!.length && context.mounted) {
      (context as Element).markNeedsBuild();
    }
  }

  Future<void> loadNext(BuildContext context) async {
    if (_next == null) return;
    final length = playlist!.length;
    await _queryPlayList(isLoadNext: true);
    if (length != playlist!.length && context.mounted) {
      (context as Element).markNeedsBuild();
    }
  }

  void onChangeOrder(ListOrder value) {
    if (order != value) {
      order = value;
      _queryPlayList(isInit: true);
    }
  }

  @override
  BlockConfigMixin get blockConfig => this;

  @override
  int get currPosInMilliseconds => player?.state.position.inMilliseconds ?? 0;

  @override
  int? get timeLength => player?.state.duration.inMilliseconds ?? 0;

  @override
  Future<void>? seekTo(
    Duration duration, {
    required bool isSeek,
    bool userInitiated = true,
  }) =>
      onSeek(duration);

  @override
  bool get autoPlay => true;

  @override
  bool get preInitPlayer => true;

  /// 下载用的稿源信息。
  ///
  /// 优先用视频页那份详情（aid/bvid/cid/封面最全）；拿不到时退到本页自己的播放
  /// 列表条目——听视频页不该因为视频那边没准备好，就连音频都下载不了。
  ({String title, int avid, String bvid, int cid, int duration, String? ownerName, String? cover})?
  _downloadTarget() {
    VideoDetailData? detail;
    try {
      detail = Get.find<UgcIntroController>(tag: heroTag).videoDetail.value;
    } catch (e, s) {
      if (kDebugMode) {
        debugPrint('audio download: $e\n\n$s');
      }
    }
    final item = audioItem.value;
    final title = detail?.title ?? item?.arc.title;
    if (title == null || title.isEmpty) {
      return null;
    }
    final avid = detail?.aid ?? oid.toInt();
    return (
      title: title,
      avid: avid,
      bvid: detail?.bvid ?? IdUtils.av2bv(avid),
      cid: detail?.cid ?? subId.firstOrNull?.toInt() ?? avid,
      duration: detail?.duration ?? item?.arc.duration.toInt() ?? 0,
      ownerName: detail?.owner?.name ?? item?.owner.name,
      cover: detail?.pic ?? _audioItemCover(),
    );
  }

  String? _audioItemCover() {
    final item = audioItem.value;
    if (item == null) {
      return _videoDetailController?.cover.value;
    }
    final cover = item.arc.cover;
    return cover.isNotEmpty ? cover : _videoDetailController?.cover.value;
  }

  /// 缓存音频：把当前音轨按所选音质单独存成原格式音频文件。
  Future<void> onDownloadAudio(BuildContext context) async {
    final target = _downloadTarget();
    if (target == null) {
      SmartDialog.showToast(uiTx('音频信息还没加载好，稍后再试'));
      return;
    }
    final quality = await showAudioCacheQualityPicker(context);
    if (quality == null) {
      return;
    }
    await Get.find<AudioCacheService>().download(
      avid: target.avid,
      bvid: target.bvid,
      cid: target.cid,
      title: target.title,
      cover: target.cover ?? '',
      durationMs: target.duration * 1000,
      quality: quality,
    );
  }

  /// 下载音频到本地：按所选音质，把当前音轨存成用户自己下载文件夹里的原格式
  /// 音频文件（与「缓存音频」的区别只在落点：那个写进 App 的缓存区、进缓存
  /// 列表；这个写进用户选的文件夹、在「离线缓存 → 下载音频」里可查）。
  Future<void> onDownloadAudioLocal(BuildContext context) async {
    final target = _downloadTarget();
    if (target == null) {
      SmartDialog.showToast(uiTx('音频信息还没加载好，稍后再试'));
      return;
    }
    // 没配过下载位置就直接弹系统文件管理器选一个，不把用户甩去设置页。
    if (!await ensureLocalDownloadPath()) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    final quality = await showAudioCacheQualityPicker(
      context,
      title: '下载音频到本地',
    );
    if (quality == null) {
      return;
    }
    await Get.find<LocalDownloadService>().downloadAudio(
      avid: target.avid,
      bvid: target.bvid,
      cid: target.cid,
      title: target.title,
      quality: quality,
      ownerName: target.ownerName,
      cover: target.cover,
    );
  }

  @override
  void onClose() {
    _openGen++;
    _startWatchdog?.cancel();
    _startWatchdog = null;
    MediaProxy.cancelScope('audio');
    if (Get.currentRoute != '/audio') {
      PlPlayerController.instance?.resumeFromAudioPage();
    }
    shutdownTimerService
      ..onPause = null
      ..isPlaying = null
      ..reset();
    videoPlayerServiceHandler
      ?..onPlay = null
      ..onPause = null
      ..onSeek = null
      ..isPlaying = null
      ..onVideoDetailDispose(heroTag);
    _subscriptions?.forEach((e) => e.cancel());
    _subscriptions?.clear();
    _subscriptions = null;
    final oldPlayer = player;
    player = null;
    playerReady.value = false;
    _initPlayerFuture = null;
    if (oldPlayer != null) {
      try {
        oldPlayer
          ..setProperty('mute', 'yes')
          ..setProperty('pause', 'yes');
      } catch (_) {}
      unawaited(oldPlayer.dispose().catchError((_) {}));
    }
    animController.dispose();
    super.onClose();
  }
}

/// 直链令牌的签发来源，决定媒体请求指纹。见 [_TokenOrigin] 的说明。
enum _TokenOrigin {
  /// 官方 APP 同源直链（gRPC `Listener/PlayURL` 或 `PlayView`）。
  app,
}

extension on DashItem {
  Iterable<String> get playUrls sync* {
    yield baseUrl;
    yield* backupUrl;
  }
}

extension on ResponseUrl {
  Iterable<String> get playUrls sync* {
    yield url;
    yield* backupUrl;
  }
}
