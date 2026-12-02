import 'dart:convert';

import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models_new/history/data.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/models_new/history/tab.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/zh_search_compat.dart';
import 'package:get/get.dart';

/// 未登录时的本地观看记录服务。
///
/// 数据持久化在 `GStorage.localHistory`（Hive `Box<String>`），
/// key 格式与服务端删除接口一致：`${business}_${kid}`，value 为 JSON 字符串。
/// 内存中维护按 `viewAt` 降序排列的缓存列表，上限由 `Pref.localHistoryMaxCount` 控制（默认 200 条）。
abstract final class LocalHistoryService {
  static List<HistoryItemModel>? _cache;

  static List<HistoryTab> get _tabs => [
    HistoryTab(type: 'archive', name: '视频'),
    HistoryTab(type: 'live', name: '直播'),
    HistoryTab(type: 'article', name: '专栏'),
  ];

  static String itemKey(HistoryItemModel item) =>
      '${item.history.business}_${item.kid}';

  static List<HistoryItemModel> _ensureLoaded() {
    if (_cache != null) return _cache!;
    final box = GStorage.localHistory;
    final items = <HistoryItemModel>[];
    for (final raw in box.values) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final item = HistoryItemModel.fromJson(decoded);
          if (item.kid != null &&
              item.history.oid != null &&
              item.history.business != null) {
            item.videos ??= 1;
            item.title ??= '';
            item.viewAt ??= 0;
            items.add(item);
          }
        }
      } catch (_) {}
    }
    items.sort((a, b) => (b.viewAt ?? 0).compareTo(a.viewAt ?? 0));
    _cache = items;
    return items;
  }

  static HistoryItemModel _clone(HistoryItemModel item) =>
      HistoryItemModel.fromJson(item.toJson());

  static bool _matchesType(HistoryItemModel item, String type) {
    final business = item.history.business;
    return switch (type) {
      'all' => true,
      'archive' =>
        business == 'archive' || business == 'pgc' || business == 'cheese',
      'live' => business == 'live',
      'article' => business?.contains('article') == true,
      _ => business == type,
    };
  }

  static void _notifyMineController() {
    if (!Accounts.history.isLogin && Get.isRegistered<MineController>()) {
      Get.find<MineController>().refreshLocalHistory();
    }
  }

  static Future<void> _persistItem(HistoryItemModel item) {
    return GStorage.localHistory.put(
      itemKey(item),
      jsonEncode(item.toJson()),
    );
  }

  /// 记录或更新一条本地观看记录（仅在未登录且未暂停历史记录时生效）。
  static Future<void> record(HistoryItemModel item) async {
    if (Accounts.history.isLogin || Pref.historyPause) return;
    if (item.kid == null ||
        item.history.oid == null ||
        item.history.business == null) {
      return;
    }

    final list = _ensureLoaded();
    final key = itemKey(item);
    final existingIdx = list.indexWhere((e) => itemKey(e) == key);
    final existing = existingIdx != -1 ? list.removeAt(existingIdx) : null;

    final sameEpisode = existing != null &&
        (item.history.cid == null ||
            existing.history.cid == null ||
            item.history.cid == existing.history.cid);
    item
      ..title = (item.title?.isNotEmpty == true)
          ? item.title
          : (existing?.title ?? '')
      ..cover = (item.cover?.isNotEmpty == true) ? item.cover : existing?.cover
      ..authorName = (item.authorName?.isNotEmpty == true)
          ? item.authorName
          : existing?.authorName
      ..authorMid ??= existing?.authorMid
      ..duration = (item.duration != null && item.duration! > 0)
          ? item.duration
          : existing?.duration
      ..videos ??= existing?.videos ?? 1
      ..progress ??= sameEpisode ? existing.progress : 0
      ..viewAt ??= DateTime.now().millisecondsSinceEpoch ~/ 1000;

    list.insert(0, item);
    await _persistItem(item);
    await trimToLimit();
    _notifyMineController();
  }

  /// 更新已有本地记录的播放进度（单位：秒，`-1` 表示已看完）。
  static Future<void> updateProgress({
    dynamic aid,
    String? bvid,
    dynamic cid,
    dynamic epid,
    dynamic seasonId,
    VideoType? videoType,
    required int progress,
  }) async {
    if (Accounts.history.isLogin || Pref.historyPause) return;

    final int? aidInt = _toInt(aid);
    final int? cidInt = _toInt(cid);
    final int? epidInt = _toInt(epid);
    final int? seasonIdInt = _toInt(seasonId);

    final list = _ensureLoaded();
    int idx = -1;
    if (videoType == VideoType.pgc || videoType == VideoType.pugv) {
      final targetBusiness = videoType == VideoType.pgc ? 'pgc' : 'cheese';
      idx = list.indexWhere(
        (e) =>
            e.history.business == targetBusiness &&
            ((seasonIdInt != null && e.kid == seasonIdInt) ||
                (epidInt != null && e.history.epid == epidInt) ||
                (aidInt != null && e.history.oid == aidInt)),
      );
    } else {
      idx = list.indexWhere(
        (e) =>
            e.history.business == 'archive' &&
            ((aidInt != null && e.history.oid == aidInt) ||
                (bvid != null && bvid.isNotEmpty && e.history.bvid == bvid)),
      );
    }

    if (idx == -1) return;

    final item = list.removeAt(idx);
    int normalizedProgress = progress;
    if (normalizedProgress > 0 &&
        item.duration != null &&
        item.duration! > 0 &&
        normalizedProgress > item.duration!) {
      normalizedProgress = item.duration!;
    }
    item
      ..progress = normalizedProgress
      ..viewAt = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (cidInt != null && cidInt > 0) {
      item.history.cid = cidInt;
    }
    if (epidInt != null && epidInt > 0) {
      item.history.epid = epidInt;
    }

    list.insert(0, item);
    await _persistItem(item);
    _notifyMineController();
  }

  /// 查询本地观看记录中已保存的播放进度（单位：毫秒），用于未登录续播。
  /// 已看完（`-1`）或未记录时返回 `null`（从头播放）。
  static int? getSavedProgressMs({
    int? aid,
    String? bvid,
    int? cid,
    int? epid,
    int? seasonId,
    VideoType? videoType,
  }) {
    if (Accounts.history.isLogin) return null;
    final list = _ensureLoaded();
    HistoryItemModel? matched;
    if (videoType == VideoType.pgc || videoType == VideoType.pugv) {
      final targetBusiness = videoType == VideoType.pgc ? 'pgc' : 'cheese';
      for (final e in list) {
        if (e.history.business == targetBusiness &&
            ((epid != null && e.history.epid == epid) ||
                (seasonId != null && e.kid == seasonId && epid == null) ||
                (aid != null && e.history.oid == aid && epid == null))) {
          matched = e;
          break;
        }
      }
    } else {
      for (final e in list) {
        if (e.history.business == 'archive' &&
            ((aid != null && e.history.oid == aid) ||
                (bvid != null && bvid.isNotEmpty && e.history.bvid == bvid))) {
          if (cid != null &&
              cid > 0 &&
              e.history.cid != null &&
              e.history.cid != cid) {
            return null;
          }
          matched = e;
          break;
        }
      }
    }
    final progress = matched?.progress;
    if (progress == null || progress <= 0) return null;
    return progress * Duration.millisecondsPerSecond;
  }

  /// 分页读取本地观看记录。
  static HistoryData getHistory({
    String type = 'all',
    int? max,
    int? viewAt,
    int pageSize = 20,
  }) {
    final filtered = _ensureLoaded()
        .where((e) => _matchesType(e, type))
        .toList();

    int startIndex = 0;
    if (viewAt != null) {
      final cursorIdx = filtered.indexWhere(
        (e) => e.viewAt == viewAt && (max == null || e.history.oid == max),
      );
      if (cursorIdx != -1) {
        startIndex = cursorIdx + 1;
      } else {
        startIndex = filtered.indexWhere((e) => (e.viewAt ?? 0) < viewAt);
        if (startIndex == -1) {
          startIndex = filtered.length;
        }
      }
    }

    final pageItems = startIndex >= filtered.length
        ? <HistoryItemModel>[]
        : filtered
              .skip(startIndex)
              .take(pageSize)
              .map(_clone)
              .toList();

    return HistoryData(
      tab: type == 'all' && viewAt == null ? _tabs : null,
      list: pageItems,
    );
  }

  /// 搜索本地观看记录（支持简繁兼容与大小写不敏感）。
  static HistoryData searchHistory({
    required String keyword,
    int page = 1,
    int pageSize = 20,
  }) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) {
      return HistoryData(list: const []);
    }

    final matched = _ensureLoaded().where((item) {
      return zhCompatContains(item.title ?? '', trimmed) ||
          zhCompatContains(item.authorName ?? '', trimmed) ||
          zhCompatContains(item.showTitle ?? '', trimmed) ||
          zhCompatContains(item.history.bvid ?? '', trimmed);
    }).toList();

    final startIndex = (page - 1) * pageSize;
    final pageItems = startIndex >= matched.length
        ? <HistoryItemModel>[]
        : matched
              .skip(startIndex)
              .take(pageSize)
              .map(_clone)
              .toList();

    return HistoryData(list: pageItems);
  }

  /// 按 key（`${business}_${kid}`）批量删除本地观看记录。
  static Future<void> deleteByKeys(Iterable<String> keys) async {
    final keySet = keys.toSet();
    if (keySet.isEmpty) return;
    _ensureLoaded().removeWhere((e) => keySet.contains(itemKey(e)));
    await GStorage.localHistory.deleteAll(keySet);
    _notifyMineController();
  }

  /// 清空内存缓存（供 `GStorage.clear()` 同步调用）。
  static void resetCache() {
    _cache = null;
  }

  /// 清空全部本地观看记录。
  static Future<void> clear() async {
    _cache = <HistoryItemModel>[];
    await GStorage.localHistory.clear();
    _notifyMineController();
  }

  /// 将本地观看记录裁剪至上限数量（默认读取 `Pref.localHistoryMaxCount`）。
  static Future<void> trimToLimit([int? limit]) async {
    final maxCount = limit ?? Pref.localHistoryMaxCount;
    final list = _ensureLoaded();
    if (list.length <= maxCount) return;

    final removed = list.sublist(maxCount);
    list.removeRange(maxCount, list.length);
    await GStorage.localHistory.deleteAll(removed.map(itemKey));
    _notifyMineController();
  }

  static int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
