import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/grpc/bilibili/main/community/reply/v1.pb.dart'
    show ReplyInfo;
import 'package:PiliPlus/grpc/video.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/login.dart';
import 'package:PiliPlus/models/common/account_type.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models/pgc_lcf.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/models_new/pgc/pgc_rank/pgc_rank_item_model.dart';
import 'package:PiliPlus/models_new/popular/popular_precious/data.dart';
import 'package:PiliPlus/models_new/popular/popular_series_list/list.dart';
import 'package:PiliPlus/models_new/popular/popular_series_one/data.dart';
import 'package:PiliPlus/models_new/triple/pgc_triple.dart';
import 'package:PiliPlus/models_new/triple/ugc_triple.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/models_new/video/video_note_list/data.dart';
import 'package:PiliPlus/models_new/video/video_play_info/data.dart';
import 'package:PiliPlus/models_new/video/video_play_info/subtitle.dart';
import 'package:PiliPlus/models_new/video/video_relation/data.dart';
import 'package:PiliPlus/models_new/video/video_shot/data.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/app_sign.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/recommend_filter.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/feed_cold_start.dart';
import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/subtitle_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/parse_int.dart';
import 'package:PiliPlus/utils/wbi_sign.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:protobuf/protobuf.dart';
import 'package:PiliPlus/utils/feed_idx.dart';

class HotVideoListData {
  const HotVideoListData({
    required this.list,
    required this.noMore,
    required this.rawCount,
  });

  final List<HotVideoItemModel> list;
  final bool noMore;
  final int rawCount;
}

/// view层根据 status 判断渲染逻辑
abstract final class VideoHttp {
  static List<RegExp> zoneRegExp = Pref.compileBanWord(Pref.banWordForZone);
  static bool enableFilter = zoneRegExp.isNotEmpty;

  // 首页推荐视频
  static Future<LoadingState<List<RcmdVideoItemModel>>> rcmdVideoList({
    required int ps,
    required int freshIdx,
    bool desktop = false,
  }) async {
    final Map<String, Object> params;
    if (desktop) {
      // 桌面端：沿用同一个公开网页接口，改用哔哩哔哩官方 Windows 客户端
      // 首页实际发送的参数组合，不涉及私有接口与设备指纹。
      params = <String, Object>{
        'plat': 1,
        'feed_version': 'V1',
        'ps': ps,
        'fresh_idx': freshIdx,
        'fresh_type': freshIdx == 0 ? 0 : 4,
        'x_num': 3,
        'y_num': 4,
        'pc_wx_install': 0,
        'pc_wx_gm_install': 0,
      };
    } else {
      params = <String, Object>{
        'version': 1,
        'feed_version': 'V8',
        'homepage_ver': 1,
        'ps': ps,
        'fresh_idx': freshIdx,
        'brush': freshIdx,
        'fresh_type': 4,
      };
    }
    final res = await Request().get(
      Api.recommendListWeb,
      queryParameters: await WbiSign.makSign(params),
    );
    if (res.data['code'] == 0) {
      List<RcmdVideoItemModel> list = <RcmdVideoItemModel>[];
      for (final i in res.data['data']['item']) {
        final mid = safeToInt(i['owner']?['mid']);
        //过滤掉live与ad，以及拉黑用户
        if (i['goto'] == 'av' &&
            (i['owner'] != null &&
                (!GlobalData().blackMids.contains(i['owner']['mid']) ||
                    RecommendFilter.isWhitelisted(mid)))) {
          RcmdVideoItemModel videoItem = RcmdVideoItemModel.fromJson(i);
          if (!RecommendFilter.filter(videoItem)) {
            list.add(videoItem);
          }
        }
      }
      return Success(list);
    } else {
      return Error(res.data['message']);
    }
  }

  // 添加额外的loginState变量模拟未登录状态
  static Future<LoadingState<List<RcmdVideoItemAppModel>>> rcmdVideoListApp({
    required int freshIdx,
    bool coldStart = false,
  }) async {
    final params = {
      // B4.1 对齐官方 feed 参数：open_event 是本次进程第一次取 feed 才置 1
      'open_event': coldStart ? 1 : FeedColdStart.consumeOpenEvent(),
      'login_event': FeedColdStart.consumeLoginEvent(),
      'build': 2001100,
      'c_locale': 'zh_CN',
      'channel': 'master',
      'column': 4,
      'device': 'pad',
      'device_name': 'android',
      'device_type': 0,
      'disable_rcmd': 0,
      'flush': 5,
      'fnval': 976,
      'fnver': 0,
      'force_host': 2, //使用https
      'fourk': 1,
      'guidance': 0,
      'https_url_req': 0,
      'idx': FeedIdx.pick(freshIdx),
      'mobi_app': 'android_hd',
      'network': 'wifi',
      'platform': 'android',
      'player_net': 1,
      'pull': freshIdx == 0 ? 'true' : 'false',
      'qn': 32,
      'recsys_mode': 0,
      's_locale': 'zh_CN',
      'splash_id': '',
      'statistics': Constants.statistics,
      'voice_balance': 0,
    };
    final res = await Request().get(
      coldStart ? Api.feedColdStart : Api.recommendListApp,
      queryParameters: params,
      options: Options(
        headers: {
          'buvid': LoginHttp.buvid,
          'fp_local': Pref.fpLocal,
          'fp_remote': Pref.fpRemote,
          'session_id': '11111111',
          'env': 'prod',
          'app-key': 'android_hd',
          'User-Agent': Constants.userAgent,
          'x-bili-trace-id': Constants.traceId,
          'x-bili-aurora-eid': '',
          'x-bili-aurora-zone': '',
          'bili-http-engine': 'cronet',
        },
      ),
    );

    if (res.data['code'] == 0) {
      final list = <RcmdVideoItemAppModel>[];
      final bool removeBlockedRcmd = Pref.removeBlockedRcmd;
      // B4.2 冷启动接口与首页 feed 同构，兼容两种字段名；解析不出来就返回空，
      // 调用方会退回正常首页请求，不会因此显示空列表。
      final raw = coldStart
          ? (res.data['data']?['items'] ?? res.data['data']?['item'])
          : res.data['data']['items'];
      if (raw is! List) {
        return Success(list);
      }
      // B4.1：记住服务端返回的最后一条 idx，供下一次「加载更多」使用。
      if (!coldStart && raw.isNotEmpty) {
        FeedIdx.record((raw.last as Map?)?['idx']);
      }
      for (final i in raw) {
        final upMid = safeToInt(i['args']?['up_id']);
        final isWhitelisted = RecommendFilter.isWhitelisted(upMid);
        // 屏蔽推广和拉黑用户
        if (i['card_goto'] != 'ad_av' &&
            i['card_goto'] != 'ad_web_s' &&
            i['ad_info'] == null &&
            (i['args'] != null &&
                (!GlobalData().blackMids.contains(i['args']['up_id']) ||
                    isWhitelisted))) {
          if (enableFilter &&
              !isWhitelisted &&
              i['args']?['tname'] != null &&
              zoneRegExp.hasMatch(i['args']['tname'])) {
            continue;
          }
          if (removeBlockedRcmd && !isWhitelisted && i['can_play'] != 1) {
            continue;
          }
          RcmdVideoItemAppModel videoItem = RcmdVideoItemAppModel.fromJson(i);
          if (!RecommendFilter.filter(videoItem)) {
            list.add(videoItem);
          }
        }
      }
      return Success(list);
    } else {
      return Error(res.data['message']);
    }
  }

  // 最热视频
  static Future<LoadingState<HotVideoListData>> hotVideoList({
    required int pn,
    required int ps,
  }) async {
    final res = await Request().get(
      Api.hotList,
      queryParameters: {'pn': pn, 'ps': ps},
    );
    if (res.data['code'] == 0) {
      final data = res.data['data'];
      final rawList = data is Map ? data['list'] as List? : null;
      final noMore =
          (data is Map && data['no_more'] == true) ||
          rawList == null ||
          rawList.isEmpty;
      List<HotVideoItemModel> list = <HotVideoItemModel>[];
      if (rawList != null) {
        final applyFullFilter = RecommendFilter.applyFilterToHotVideos;
        for (final i in rawList) {
          final mid = safeToInt(i['owner']?['mid']);
          final isWhitelisted = RecommendFilter.isWhitelisted(mid);
          // 分区关键词过滤（始终生效，上游原始行为）
          if (enableFilter &&
              !isWhitelisted &&
              i['tname'] != null &&
              zoneRegExp.hasMatch(i['tname'])) {
            continue;
          }
          if (applyFullFilter) {
            // 开关开启：全局黑名单 + 完整过滤（时长、播放量、点赞率、标题关键词、推荐屏蔽用户）
            if (!isWhitelisted &&
                GlobalData().blackMids.contains(i['owner']['mid'])) {
              continue;
            }
            final item = HotVideoItemModel.fromJson(i);
            if (!RecommendFilter.filterAll(item)) list.add(item);
          } else {
            list.add(HotVideoItemModel.fromJson(i));
          }
        }
      }
      return Success(
        HotVideoListData(
          list: list,
          noMore: noMore,
          rawCount: rawList?.length ?? 0,
        ),
      );
    } else {
      return Error(res.data['message']);
    }
  }

  // 视频流
  @pragma('vm:notify-debugger-on-exception')
  static Future<LoadingState<PlayUrlModel>> videoUrl({
    int? avid,
    String? bvid,
    required int cid,
    required int qn,
    dynamic epid,
    dynamic seasonId,
    required bool tryLook,
    required VideoType videoType,
    String? language,
    bool voiceBalance = false,
    // 调用方必须确认自己的媒体请求指纹与 APP 令牌匹配（APP 令牌要求**不带**
    // Referer）。下载器与 CDN 测速都固定用「Safari UA + Referer」发请求、
    // 而且都会改写主机，只能吃 Web 令牌，所以它们传 false。
    bool allowAppSource = true,
    /// 1 = 单文件（视频音频已封装，可直接播放），4048 = DASH。
    int fnval = 4048,
  }) async {
    // 直链改走**官方 APP 同源**（gRPC PlayView）。
    //
    // 为什么要两个请求并行：PlayView 只给直链，**不带**字幕语言列表、上次播放
    // 进度（继续播放）、试看标记、clip 信息；这些只有 Web 端 playurl 有。所以
    // 直链用 APP 的、元数据用 Web 的——两边同时发，延迟取较大者，不比原来慢。
    //
    // 触发条件：UGC + 开关打开 + 拿得到 aid。另外「免登录 1080P」是靠 Web 端
    // 的 try_look 实现的，未登录时保持原样走 Web。
    //
    // **指定了语言（官方 AI 原声翻译声轨）时绝不能走 APP**：`PlayViewReq` 没有
    // 任何语言参数，APP 下发的 `dash.audio` 永远是原声，而 `_mergeAppSource`
    // 只把 Web 的 `language`/`curLanguage` 当元数据搬过来 —— 结果是界面显示
    // 「已切 English」、耳朵里还是中文。声轨的换流必须由 Web 的 `cur_language`
    // 完成，而两边直链的令牌指纹相反（APP 不带 Referer / Web 必须带），
    // 也不能「视频用 APP、音频用 Web」地混。
    // 用户显式选择了自定义 CDN 主机或非默认 CDN 服务时，必须走 Web 直链：
    // APP 同源直链签名绑定主机、不能改写主机（改写必 403），只有 Web 直链才能
    // 按所选 CDN 改写主机。否则「CDN 设置」对点播不生效 —— 用户会感觉「没选
    // CDN、线路还是慢」（issue #10）。默认用户（未改动 CDN）不受影响。
    final explicitCdn =
        Pref.customCDNUrl != null ||
        Pref.defaultCDNService != CDNService.backupUrl;
    final canUseAppSource =
        allowAppSource &&
        Pref.useAppPlayUrl &&
        !explicitCdn &&
        videoType == .ugc &&
        (avid != null || bvid != null) &&
        !(tryLook && !Accounts.main.isLogin) &&
        (language == null || language.isEmpty);

    if (canUseAppSource) {
      int? aid = avid;
      if (aid == null && bvid != null) {
        try {
          aid = IdUtils.bv2av(bvid);
        } catch (_) {
          aid = null;
        }
      }
      if (aid != null) {
        final appFuture = _appVideoUrl(
          aid: aid,
          cid: cid,
          qn: qn,
          voiceBalance: voiceBalance,
        );
        final webFuture = _webVideoUrl(
          avid: avid,
          bvid: bvid,
          cid: cid,
          qn: qn,
          epid: epid,
          seasonId: seasonId,
          tryLook: tryLook,
          videoType: videoType,
          language: language,
          voiceBalance: voiceBalance,
        );
        final webRes = await webFuture;
        final appRes = await appFuture;

        PlayUrlModel? webModel;
        if (webRes case Success(:final response)) {
          webModel = response;
        }
        if (appRes case Success(:final response)
            when response.dash?.video?.isNotEmpty == true) {
          return Success(_mergeAppSource(app: response, web: webModel));
        }
        // APP 直链拿不到（未登录 / 无权限 / 接口异常 / 只有试看）→ 完全退回原有
        // Web 行为；Web 也失败的话，把 Web 的错误原样交给上层，和以前一样。
        return webRes;
      }
    }

    return _webVideoUrl(
      avid: avid,
      bvid: bvid,
      cid: cid,
      qn: qn,
      epid: epid,
      seasonId: seasonId,
      tryLook: tryLook,
      videoType: videoType,
      language: language,
      voiceBalance: voiceBalance,
      fnval: fnval,
    );
  }

  /// 官方 APP 取流（gRPC `PlayView`）。失败或无可用直链时返回 [Error]，
  /// 由 [videoUrl] 回退到 Web 取流。
  static Future<LoadingState<PlayUrlModel>> _appVideoUrl({
    required int aid,
    required int cid,
    required int qn,
    required bool voiceBalance,
  }) async {
    final res = await VideoGrpc.playView(
      aid: aid,
      cid: cid,
      qn: qn,
      voiceBalance: voiceBalance,
    );
    if (res case Success(:final response)) {
      return Success(PlayUrlModel.fromPlayViewReply(response));
    }
    // 失败分支只可能是 Error / Loading（都是 LoadingState<Never>），与 T 无关
    return res is Error ? res : LoadingState.loading();
  }

  /// 直链用 APP 的，元数据用 Web 的。
  ///
  /// 注意**不能混用两边的直链**：Web 直链的令牌要求带 Referer，APP 直链要求不带
  /// （见 `PlayUrlModel.isAppSource`），混在一起播必然有一半 403。所以这里只搬
  /// 元数据字段，`dash`/`supportFormats`/`acceptQuality` 全部保持 APP 的那一份。
  static PlayUrlModel _mergeAppSource({
    required PlayUrlModel app,
    PlayUrlModel? web,
  }) {
    if (web == null) {
      return app;
    }
    // 总时长在多处被直接解引用（`data.timeLength!`），APP 端万一没给就补 Web 的
    final appTimeLength = app.timeLength;
    if (appTimeLength == null || appTimeLength <= 0) {
      app.timeLength = web.timeLength;
    }
    return app
      ..language = web.language
      ..curLanguage = web.curLanguage
      ..acceptDesc = web.acceptDesc
      ..clipInfoList = web.clipInfoList
      ..lastPlayCid = web.lastPlayCid
      ..lastPlayTime = web.lastPlayTime
      ..volume ??= web.volume;
  }

  static Future<LoadingState<PlayUrlModel>> _webVideoUrl({
    int? avid,
    String? bvid,
    required int cid,
    required int qn,
    dynamic epid,
    dynamic seasonId,
    required bool tryLook,
    required VideoType videoType,
    String? language,
    bool voiceBalance = false,
    int fnval = 4048,
  }) async {
    final dmImgStr = Utils.base64EncodeRandomString(16, 64);
    final dmCoverImgStr = Utils.base64EncodeRandomString(32, 128);
    final params = await WbiSign.makSign({
      'avid': ?avid,
      'bvid': ?bvid,
      'ep_id': ?epid,
      'season_id': ?seasonId,
      'cid': cid,
      'qn': qn,
      // 获取所有格式的视频
      'fnval': fnval,
      'fourk': 1,
      'fnver': 0,
      'voice_balance': voiceBalance ? 1 : 0,
      'gaia_source': 'pre-load',
      'isGaiaAvoided': true,
      'web_location': 1315873,
      // 免登录查看1080p
      if (tryLook) 'try_look': 1,
      'dm_img_list': '[]',
      'dm_img_str': dmImgStr,
      'dm_cover_img_str': dmCoverImgStr,
      'dm_img_inter': '{"ds":[],"wh":[0,0,0],"of":[0,0,0]}',
      'cur_language': ?language,
    });

    try {
      final res = await Request().get(
      videoType.api,
      queryParameters: params,
      // playurl 响应体大（全清晰度+全部备用线路），海外拉取慢，
      // 全局 10s receiveTimeout 极易超时 → “获取播放地址失败”，故单独放宽。
      options: Options(
        receiveTimeout: const Duration(milliseconds: 30000),
        sendTimeout: const Duration(milliseconds: 15000),
      ),
    );

      if (res.data['code'] == 0) {
        late PlayUrlModel data;
        switch (videoType) {
          case .ugc:
            data = PlayUrlModel.fromJson(res.data['data']);

          case .pgc:
            final result = res.data['result'];
            data = PlayUrlModel.fromJson(result['video_info'])
              ..lastPlayTime =
                  result['play_view_business_info']?['user_status']?['watch_progress']?['current_watch_progress'];

          case .pugv:
            final result = res.data['data'];
            data = PlayUrlModel.fromJson(result)
              ..lastPlayTime =
                  result['play_view_business_info']?['user_status']?['watch_progress']?['current_watch_progress'];
        }
        return Success(data);
      } else if (epid != null && videoType == .ugc) {
        return await _webVideoUrl(
          avid: avid,
          bvid: bvid,
          cid: cid,
          qn: qn,
          epid: epid,
          seasonId: seasonId,
          tryLook: tryLook,
          videoType: .pgc,
          language: language,
          voiceBalance: voiceBalance,
        );
      }
      return Error(_parseVideoErr(res.data['code'], res.data['message']));
    } catch (e, s) {
      return Error('$e\n\n$s');
    }
  }

  static String _parseVideoErr(int? code, String? msg) {
    return switch (code) {
      -404 => uiTx('视频不存在或已被删除'),
      87008 => uiTxP('当前视频可能是专属视频，可能需包月充电观看({0})', [msg]),
      _ => uiTxP('错误({0}): {1}', [code, msg]),
    };
  }

  // 视频信息 标题、简介
  static Future<LoadingState<VideoDetailData>> videoIntro({
    required String bvid,
  }) async {
    final res = await Request().get(
      Api.videoIntro,
      queryParameters: await WbiSign.makSign({'bvid': bvid}),
    );
    if (res.data['code'] == 0) {
      return Success(VideoDetailData.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<VideoRelation>> videoRelation({
    required String bvid,
  }) async {
    final res = await Request().get(
      Api.videoRelation,
      queryParameters: {'aid': IdUtils.bv2av(bvid), 'bvid': bvid},
    );
    if (res.data['code'] == 0) {
      return Success(VideoRelation.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  // 相关视频
  static Future<LoadingState<List<HotVideoItemModel>?>> relatedVideoList({
    required String bvid,
  }) async {
    final res = await Request().get(
      Api.relatedList,
      queryParameters: {'bvid': bvid},
    );
    if (res.data['code'] == 0) {
      final items = (res.data['data'] as List?)?.map(
        (i) => HotVideoItemModel.fromJson(i),
      );
      final list = RecommendFilter.applyFilterToRelatedVideos
          ? items?.where((i) => !RecommendFilter.filterAll(i)).toList()
          : items?.toList();
      return Success(list);
    } else {
      return Error(res.data['message']);
    }
  }

  // 获取点赞/投币/收藏状态 pgc
  static Future<LoadingState<PgcLCF>> pgcLikeCoinFav({
    required Object epId,
  }) async {
    final res = await Request().get(
      Api.pgcLikeCoinFav,
      queryParameters: {'ep_id': epId},
    );
    if (res.data['code'] == 0) {
      return Success(PgcLCF.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  // 投币（视频 avtype: 1，专栏 avtype: 2；专栏必须传 upid 即作者 mid）
  static Future<LoadingState<void>> coinVideo({
    required Object aid,
    required int multiply,
    int selectLike = 0,
    int avtype = 1,
    Object? upid,
    String? referer,
  }) async {
    final hasAccessKey = !Accounts.main.accessKey.isNullOrEmpty;
    final options = Options(
      contentType: Headers.formUrlEncodedContentType,
      headers: hasAccessKey
          ? null
          : {
              'origin': 'https://www.bilibili.com',
              'referer': ?referer,
              'user-agent': BrowserUa.pc,
            },
    );
    final res = await Request().post(
      hasAccessKey ? Api.coinVideo : Api.coinVideoWeb,
      data: {
        'aid': aid.toString(),
        'multiply': multiply.toString(),
        'select_like': selectLike.toString(),
        'avtype': avtype.toString(),
        if (upid != null) 'upid': upid.toString(),
        if (!hasAccessKey) 'csrf': Accounts.main.csrf,
      },
      options: options,
    );
    if (res.data['code'] == 0) {
      return const Success(null);
    } else {
      return Error(res.data['message']);
    }
  }

  // 一键三连 pgc
  static Future<LoadingState<PgcTriple>> pgcTriple({
    required Object epId,
    Object? seasonId,
  }) async {
    final res = await Request().post(
      Api.pgcTriple,
      data: {'ep_id': epId, 'csrf': Accounts.main.csrf},
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          'origin': 'https://www.bilibili.com',
          'referer':
              'https://www.bilibili.com/bangumi/play/${seasonId == null ? "ep$epId" : "ss$seasonId"}',
          'user-agent': BrowserUa.pc,
        },
      ),
    );
    if (res.data['code'] == 0) {
      return Success(PgcTriple.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  // 一键三连
  static Future<LoadingState<UgcTriple>> ugcTriple({
    required String bvid,
  }) async {
    final res = await Request().post(
      Api.ugcTriple,
      data: {
        'aid': IdUtils.bv2av(bvid),
        'eab_x': 2,
        'ramval': 0,
        'source': 'web_normal',
        'ga': 1,
        'csrf': Accounts.main.csrf,
        'spmid': '333.788.0.0',
        'statistics': '{"appId":100,"platform":5}',
      },
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          'origin': 'https://www.bilibili.com',
          'referer': 'https://www.bilibili.com/video/$bvid',
          'user-agent': BrowserUa.pc,
        },
      ),
    );
    if (res.data['code'] == 0) {
      return Success(UgcTriple.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  // （取消）点赞
  static Future<LoadingState<String>> likeVideo({
    required String bvid,
    required bool type,
  }) async {
    final hasAccessKey = !Accounts.main.accessKey.isNullOrEmpty;
    final options = Options(
      contentType: Headers.formUrlEncodedContentType,
      headers: hasAccessKey
          ? null
          : {
              'origin': 'https://www.bilibili.com',
              'referer': 'https://www.bilibili.com/video/$bvid',
              'user-agent': BrowserUa.pc,
            },
    );
    final res = await Request().post(
      hasAccessKey ? Api.likeVideo : Api.likeVideoWeb,
      data: hasAccessKey
          ? {'aid': IdUtils.bv2av(bvid).toString(), 'like': type ? '0' : '1'}
          : {
              'aid': IdUtils.bv2av(bvid).toString(),
              'like': type ? '1' : '2',
              'csrf': Accounts.main.csrf,
            },
      options: options,
    );
    if (res.data['code'] == 0) {
      return Success(res.data['data']?['toast'] as String? ?? uiTx('点赞成功'));
    } else {
      return Error(res.data['message']);
    }
  }

  // （取消）点踩
  static Future<LoadingState<void>> dislikeVideo({
    required String bvid,
    required bool type,
  }) async {
    if (Accounts.main.accessKey.isNullOrEmpty) {
      return Error(uiTx('请退出账号后重新登录'));
    }
    final res = await Request().post(
      Api.dislikeVideo,
      data: {
        'aid': IdUtils.bv2av(bvid).toString(),
        'dislike': type ? '0' : '1',
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data is! String && res.data['code'] == 0) {
      return const Success(null);
    } else {
      return Error(res.data is String ? res.data : res.data['message']);
    }
  }

  // 推送不感兴趣反馈
  static Future<LoadingState<void>> feedDislike({
    required String goto,
    required int id,
    int? reasonId,
    int? feedbackId,
  }) async {
    if (Accounts.get(AccountType.recommend).accessKey.isNullOrEmpty) {
      return Error(uiTx('请退出账号后重新登录'));
    }
    assert((reasonId != null) ^ (feedbackId != null));
    final res = await Request().get(
      Api.feedDislike,
      queryParameters: {
        'goto': goto,
        'id': id,
        'reason_id': ?reasonId,
        'feedback_id': ?feedbackId,
        'build': 1,
        'mobi_app': 'android',
      },
    );
    if (res.data['code'] == 0) {
      return const Success(null);
    } else {
      return Error(res.data['message']);
    }
  }

  // 推送不感兴趣取消
  static Future<LoadingState<void>> feedDislikeCancel({
    required String goto,
    required int id,
    int? reasonId,
    int? feedbackId,
  }) async {
    if (Accounts.get(AccountType.recommend).accessKey.isNullOrEmpty) {
      return Error(uiTx('请退出账号后重新登录'));
    }
    final res = await Request().get(
      Api.feedDislikeCancel,
      queryParameters: {
        'goto': goto,
        'id': id,
        'reason_id': ?reasonId,
        'feedback_id': ?feedbackId,
        'build': 1,
        'mobi_app': 'android',
      },
    );
    if (res.data['code'] == 0) {
      return const Success(null);
    } else {
      return Error(res.data['message']);
    }
  }

  // 发表评论 replyAdd

  // type	num	评论区类型代码	必要	类型代码见表
  // oid	num	目标评论区id	必要
  // root	num	根评论rpid	非必要	二级评论以上使用
  // parent	num	父评论rpid	非必要	二级评论同根评论id 大于二级评论为要回复的评论id
  // message	str	发送评论内容	必要	最大1000字符
  // plat	num	发送平台标识	非必要	1：web端 2：安卓客户端  3：ios客户端  4：wp客户端
  static Future<LoadingState<ReplyInfo?>> replyAdd({
    required int type,
    required int oid,
    required String message,
    int? root,
    int? parent,
    List? pictures,
    bool syncToDynamic = false,
    Map<String, int>? atNameToMid,
  }) async {
    final data = {
      'type': type,
      'oid': oid,
      if (root != null && root != 0) 'root': root,
      if (parent != null && parent != 0) 'parent': parent,
      'message': message,
      if (atNameToMid?.isNotEmpty == true)
        'at_name_to_mid': jsonEncode(atNameToMid), // {"name":uid}
      if (pictures != null) 'pictures': jsonEncode(pictures),
      if (syncToDynamic) 'sync_to_dynamic': 1,
      'csrf': Accounts.main.csrf,
    };
    final res = await Request().post(
      Api.replyAdd,
      data: data,
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) {
      try {
        final replyInfo = RequestUtils.replyCast(res.data['data']['reply']);
        GStorage.reply?.put(
          replyInfo.id.toString(),
          (replyInfo.deepCopy()
                ..unknownFields.clear()
                ..clearTrackInfo())
              .writeToBuffer(),
        );
        return Success(replyInfo);
      } catch (e, s) {
        Utils.reportError(e, s);
        return const Success(null);
      }
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<void>> replyDel({
    required int type, //replyType
    required int oid,
    required int rpid,
  }) async {
    final res = await Request().post(
      Api.replyDel,
      data: {
        'type': type, //type.index
        'oid': oid,
        'rpid': rpid,
        'csrf': Accounts.main.csrf,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) {
      GStorage.reply?.delete(rpid.toString());
      return const Success(null);
    } else {
      return Error(uiTx('请退出账号后重新登录'));
    }
  }

  // 操作用户关系
  static Future<LoadingState<void>> relationMod({
    required int mid,
    required int act,
    required int reSrc,
  }) async {
    final res = await Request().post(
      Api.relationMod,
      queryParameters: {
        'statistics': '{"appId":100,"platform":5}',
        'x-bili-device-req-json':
            '{"platform":"web","device":"pc","spmid":"333.1387"}',
      },
      data: {
        'fid': mid,
        'act': act,
        're_src': reSrc,
        'gaia_source': 'web_main',
        'spmid': '333.1387',
        'extend_content': jsonEncode({
          "entity": "user",
          "entity_id": mid,
          'fp': BrowserUa.pc,
        }),
        'csrf': Accounts.main.csrf,
      },
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          'origin': 'https://space.bilibili.com',
          'referer': 'https://space.bilibili.com/$mid/dynamic',
          'user-agent': BrowserUa.pc,
        },
      ),
    );
    if (res.data['code'] == 0) {
      if (act == 5) {
        // block
        Pref.setBlackMid(mid);
      } else if (act == 6) {
        // unblock
        Pref.removeBlackMid(mid);
      }
      return const Success(null);
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<void> roomEntryAction({required Object roomId}) {
    return Request().post(
      Api.roomEntryAction,
      queryParameters: {'csrf': Accounts.heartbeat.csrf},
      data: {'room_id': roomId, 'platform': 'pc'},
    );
  }

  static Future<void> historyReport({
    required Object aid,
    required Object type,
  }) {
    return Request().post(
      Api.historyReport,
      data: {'aid': aid, 'type': type, 'csrf': Accounts.heartbeat.csrf},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  // 视频播放进度
  static Future<void> heartBeat({
    Object? aid,
    Object? bvid,
    required Object cid,
    required Object progress,
    Object? epid,
    Object? seasonId,
    Object? subType,
    required VideoType videoType,
  }) {
    final isPugv = videoType == VideoType.pugv;
    return Request().post(
      Api.heartBeat,
      data: {
        if (isPugv) 'aid': ?aid else 'bvid': ?bvid,
        'cid': cid,
        'epid': ?epid,
        'sid': ?seasonId,
        'type': videoType.type,
        'sub_type': ?subType,
        'played_time': progress,
        'csrf': Accounts.heartbeat.csrf,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  static Future<void> medialistHistory({
    required int desc,
    required Object oid,
    required Object upperMid,
  }) {
    return Request().post(
      Api.mediaListHistory,
      data: {
        'desc': desc,
        'oid': oid,
        'upper_mid': upperMid,
        'csrf': Accounts.heartbeat.csrf,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  // 添加追番
  static Future<LoadingState<String>> pgcAdd({int? seasonId}) async {
    final res = await Request().post(
      Api.pgcAdd,
      data: {'season_id': seasonId, 'csrf': Accounts.main.csrf},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) {
      return Success(res.data['result']['toast']);
    } else {
      return Error(res.data['message']);
    }
  }

  // 取消追番
  static Future<LoadingState<String>> pgcDel({int? seasonId}) async {
    final res = await Request().post(
      Api.pgcDel,
      data: {'season_id': seasonId, 'csrf': Accounts.main.csrf},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) {
      return Success(res.data['result']['toast']);
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<String>> pgcUpdate({
    required String seasonId,
    required int status,
  }) async {
    final res = await Request().post(
      Api.pgcUpdate,
      data: {
        'season_id': seasonId,
        'status': status,
        'csrf': Accounts.main.csrf,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) {
      return Success(res.data['result']['toast']);
    } else {
      return Error(res.data['message']);
    }
  }

  // 查看视频同时在看人数
  static Future<LoadingState<String>> onlineTotal({
    int? aid,
    String? bvid,
    required int cid,
  }) async {
    assert(aid != null || bvid != null);
    final res = await Request().get(
      Api.onlineTotal,
      queryParameters: {'aid': aid, 'bvid': bvid, 'cid': cid},
    );
    if (res.data['code'] == 0) {
      return Success(res.data['data']['total']);
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<AiConclusionData>> aiConclusion({
    required String bvid,
    required int cid,
    int? upMid,
  }) async {
    final params = await WbiSign.makSign({
      'bvid': bvid,
      'cid': cid,
      'up_mid': ?upMid,
    });
    final res = await Request().get(Api.aiConclusion, queryParameters: params);
    final int? code = res.data['code'];
    if (code == 0) {
      final int? dataCode = res.data['data']?['code'];
      if (dataCode == 0) {
        return Success(AiConclusionData.fromJson(res.data['data']));
      } else {
        return Error(null, code: dataCode);
      }
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<PlayInfoData>> playInfo({
    String? aid,
    String? bvid,
    required int cid,
    dynamic seasonId,
    dynamic epId,
    CancelToken? cancelToken,
  }) async {
    // 番剧（pgc）卡片可能只有 ep_id 或只有 season_id，没有 aid/bvid；
    // 后台任务会尽量把 ep_id 反查出来，但拿不到时仍应带上 season_id 试一次，
    // 而不是在 debug 构建里直接 assert 崩掉。
    assert(aid != null || bvid != null || epId != null || seasonId != null);
    final res = await Request().get(
      Api.playInfo,
      queryParameters: await WbiSign.makSign({
        'aid': ?aid,
        'bvid': ?bvid,
        'cid': cid,
        'season_id': ?seasonId,
        'ep_id': ?epId,
      }),
      options: Options(
        headers: {
          // 全局 UA 是浏览器（Safari/Mac），但这个接口的风控校验的是完整
          // 浏览器指纹：缺 Referer 会被判为"伪装浏览器"直接拒掉（每个视频
          // 必现，表现为进视频页先弹"服务器异常"+URL，播放因走 APP 同源
          // 不受影响，但字幕/分段/续播信息全丢）。桌面 web 请求这个接口
          // 时带的就是视频页 Referer，这里对齐。
          'referer': 'https://www.bilibili.com/',
        },
      ),
      cancelToken: cancelToken,
    );
    if (res.data['code'] == 0) {
      return Success(PlayInfoData.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  /// B 站 `subtitle_url` 是协议相对地址（`//host/...`），而 `subtitle_url_v2`
  /// 常常已经是完整的 `https://...`。以前一律拼 `https:`，v2 会变成
  /// `https:https://...` 直接请求失败。
  static String _absoluteSubtitleUrl(String subtitleUrl) {
    final url = subtitleUrl.trim();
    if (url.startsWith('//')) return 'https:$url';
    // v2 地址偶尔是大写 scheme；不区分大小写才不会拼出 `https://HTTPS://...`。
    final lower = url.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return url;
    }
    return 'https://$url';
  }

  static Future<String?> getSubtitles(
    String subtitleUrl, {
    SubtitleFormat format = .vtt,
  }) async {
    final res = await Request().get(_absoluteSubtitleUrl(subtitleUrl));
    if (res.data?['body'] case List list) {
      switch (format) {
        case .json:
          throw UnimplementedError();
        case .vtt:
          return compute<List, String>(SubtitleUtils.json2Vtt, list);
        case .srt:
          return compute<List, String>(SubtitleUtils.json2Srt, list);
      }
    }
    return null;
  }

  /// 主地址优先、v2 兜底。任一地址返回可用内容就停止。
  static Future<String?> getSubtitlesFor(
    Subtitle sub, {
    SubtitleFormat format = .vtt,
  }) async {
    for (final url in sub.subtitleUrlCandidates) {
      try {
        final result = await getSubtitles(url, format: format);
        if (result != null && result.trim().isNotEmpty) return result;
      } catch (_) {
        // 单个地址失败不该让整条字幕轨判死。
      }
    }
    return null;
  }

  static final _fillerWords = RegExp(
    r'(嗯+|啊+|额+|呃+|那个|就是说|然后呢|对吧|是吧|对不对|你知道吗|反正就是|基本上|说实话)',
  );

  /// Fetch raw subtitle body JSON list from URL.
  static Future<List?> fetchSubtitleBody(
    String subtitleUrl, {
    CancelToken? cancelToken,
  }) async {
    final res = await Request().get(
      _absoluteSubtitleUrl(subtitleUrl),
      cancelToken: cancelToken,
    );
    return res.data?['body'] as List?;
  }

  /// 同一条字幕轨的主/v2 地址依次尝试，返回第一个有内容的 body。
  static Future<List?> fetchSubtitleBodyFor(
    Subtitle sub, {
    CancelToken? cancelToken,
  }) async {
    for (final url in sub.subtitleUrlCandidates) {
      try {
        final body = await fetchSubtitleBody(url, cancelToken: cancelToken);
        if (body != null && body.isNotEmpty) return body;
      } catch (_) {
        // 单个地址失败不该让整条字幕轨判死。
      }
    }
    return null;
  }

  /// Preprocess subtitle body JSON for AI analysis.
  /// Returns (compressed text, isTooLong).
  static ({String text, bool isTooLong}) preprocessSubtitlesForAi(
    List body,
  ) {
    final sb = StringBuffer();
    // Check if any subtitle exceeds 1 hour to determine format
    final hasHour = body.isNotEmpty && (body.last['from'] as num) >= 3600;
    for (final item in body) {
      final from = item['from'] as num;
      final content = (item['content'] as String?)?.trim() ?? '';
      if (content.isEmpty) continue;
      final h = from ~/ 3600;
      final m = (from % 3600) ~/ 60;
      final s = (from % 60).toInt();
      final ts = hasHour
          ? '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
          : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
      sb.writeln('[$ts] $content');
    }

    // Second level: remove filler words
    var text = sb.toString().replaceAll(_fillerWords, '');
    // Collapse multiple blank lines
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();

    return (text: text, isTooLong: text.length > 20000);
  }

  static bool _canAddRank(Map i) {
    final isWhitelisted = RecommendFilter.isWhitelisted(
      safeToInt(i['owner']?['mid']),
    );
    if (isWhitelisted) {
      return true;
    }
    // 分区关键词过滤（始终生效，上游原始行为）
    return !(enableFilter &&
        i['tname'] != null &&
        zoneRegExp.hasMatch(i['tname']));
  }

  // 视频排行
  static Future<LoadingState<List<HotVideoItemModel>>> getRankVideoList(
    int rid,
  ) async {
    final res = await Request().get(
      Api.getRankApi,
      queryParameters: await WbiSign.makSign({'rid': rid, 'type': 'all'}),
    );
    if (res.data['code'] == 0) {
      List<HotVideoItemModel> list = <HotVideoItemModel>[];
      final applyFullFilter = RecommendFilter.applyFilterToRankVideos;
      for (final i in res.data['data']['list']) {
        if (!_canAddRank(i)) continue;
        final isWhitelisted = RecommendFilter.isWhitelisted(
          safeToInt(i['owner']?['mid']),
        );
        if (applyFullFilter) {
          // 开关开启：全局黑名单 + 完整过滤（时长、播放量、点赞率、标题关键词、推荐屏蔽用户）
          if (!isWhitelisted && GlobalData().blackMids.contains(i['owner']['mid'])) {
            continue;
          }
          final item = HotVideoItemModel.fromJson(i);
          if (!RecommendFilter.filterAll(item)) list.add(item);
        } else {
          list.add(HotVideoItemModel.fromJson(i));
          // final List? others = i['others'];
          // if (others != null && others.isNotEmpty) {
          //   for (final j in others) {
          //     if (_canAddRank(j)) {
          //       list.add(HotVideoItemModel.fromJson(j));
          //     }
          //   }
          // }
        }
      }
      return Success(list);
    } else {
      return Error(res.data['message']);
    }
  }

  // pgc 排行
  static Future<LoadingState<List<PgcRankItemModel>?>> pgcRankList({
    int day = 3,
    required int seasonType,
  }) async {
    final res = await Request().get(
      Api.pgcRank,
      queryParameters: await WbiSign.makSign({
        'day': day,
        'season_type': seasonType,
      }),
    );
    if (res.data['code'] == 0) {
      final items = res.data['result']?['list'] as List?;
      if (items == null) return const Success(null);
      final applyFilter = RecommendFilter.applyFilterToRankVideos;
      return Success(
        items
            .where(
              (e) =>
                  !applyFilter ||
                  !RecommendFilter.filterTitle(e['title'] ?? ''),
            )
            .map((e) => PgcRankItemModel.fromJson(e))
            .toList(),
      );
    } else {
      return Error(res.data['message']);
    }
  }

  // pgc season 排行
  static Future<LoadingState<List<PgcRankItemModel>?>> pgcSeasonRankList({
    int day = 3,
    required int seasonType,
  }) async {
    final res = await Request().get(
      Api.pgcSeasonRank,
      queryParameters: await WbiSign.makSign({
        'day': day,
        'season_type': seasonType,
      }),
    );
    if (res.data['code'] == 0) {
      final items = res.data['data']?['list'] as List?;
      if (items == null) return const Success(null);
      final applyFilter = RecommendFilter.applyFilterToRankVideos;
      return Success(
        items
            .where(
              (e) =>
                  !applyFilter ||
                  !RecommendFilter.filterTitle(e['title'] ?? ''),
            )
            .map((e) => PgcRankItemModel.fromJson(e))
            .toList(),
      );
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<VideoNoteData>> getVideoNoteList({
    dynamic oid,
    dynamic uperMid,
    required int page,
  }) async {
    final res = await Request().get(
      Api.archiveNoteList,
      queryParameters: {
        'csrf': Accounts.main.csrf,
        'oid': oid,
        'oid_type': 0,
        'pn': page,
        'ps': 10,
        'uper_mid': ?uperMid,
      },
    );
    if (res.data['code'] == 0) {
      return Success(VideoNoteData.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<List<PopularSeriesListItem>?>>
  popularSeriesList() async {
    final res = await Request().get(
      Api.popularSeriesList,
      queryParameters: await WbiSign.makSign({'web_location': 333.934}),
    );
    if (res.data['code'] == 0) {
      return Success(
        (res.data['data']?['list'] as List<dynamic>?)
            ?.map(
              (e) => PopularSeriesListItem.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      );
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<PopularSeriesOneData>> popularSeriesOne({
    required int number,
  }) async {
    final res = await Request().get(
      Api.popularSeriesOne,
      queryParameters: await WbiSign.makSign({
        'number': number,
        'web_location': 333.934,
      }),
    );
    if (res.data['code'] == 0) {
      return Success(PopularSeriesOneData.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<PopularPreciousData>> popularPrecious({
    required int page,
  }) async {
    final res = await Request().get(
      Api.popularPrecious,
      queryParameters: await WbiSign.makSign({
        'page_size': 100,
        'page': page,
        'web_location': 333.934,
      }),
    );
    if (res.data['code'] == 0) {
      return Success(PopularPreciousData.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<PlayUrlModel>> tvPlayUrl({
    required int cid,
    required int objectId, // aid, epid
    required int playurlType, // ugc 1, pgc 2
    int? qn,
  }) async {
    final accessKey = Accounts.get(AccountType.video).accessKey;
    final params = {
      'access_key': ?accessKey,
      'actionKey': 'appkey',
      'cid': cid,
      'fourk': 1,
      'is_proj': 1,
      'mobile_access_key': ?accessKey,
      'object_id': objectId,
      'mobi_app': 'android',
      'platform': 'android',
      'playurl_type': playurlType,
      'protocol': 0,
      'qn': qn ?? 80,
    };
    AppSign.appSign(params);
    final res = await Request().get(Api.tvPlayUrl, queryParameters: params);
    if (res.data['code'] == 0) {
      return Success(PlayUrlModel.fromJson(res.data['data']));
    } else {
      return Error(res.data['message']);
    }
  }

  static Future<LoadingState<VideoShotData>> videoshot({
    required String bvid,
    required int cid,
  }) async {
    final res = await Request().get(
      Api.videoshot,
      queryParameters: {
        // 'aid': IdUtils.bv2av(_bvid),
        'bvid': bvid,
        'cid': cid,
        'index': 1,
      },
      options: Options(
        headers: {
          'user-agent': BrowserUa.pc,
          'referer': 'https://www.bilibili.com/video/$bvid',
        },
      ),
    );
    if (res.data['code'] == 0) {
      final data = VideoShotData.fromJson(res.data['data']);
      if (data.index.isNotEmpty) {
        return Success(data);
      } else {
        return const Error(null);
      }
    }
    return Error(res.data['message']);
  }
}
