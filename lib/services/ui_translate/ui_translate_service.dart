import 'dart:async';
import 'dart:convert';
import 'dart:math' show max;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/services/ai_chat/ai_chat_service.dart';
import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/game_glossary.dart';
import 'package:PiliPlus/services/ui_translate/glossary_matcher.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_converter/mongolian_converter.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_ui_translations.dart';
import 'package:PiliPlus/services/ui_translate/punctuation_normalizer.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_converter.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_text_quality.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_proxy.dart';
import 'package:PiliPlus/services/ui_translate/translation_queue_policy.dart';
import 'package:PiliPlus/services/ui_translate/transliterator_pack_manager.dart';
import 'package:PiliPlus/services/ui_translate/unified_terms.dart';
import 'package:PiliPlus/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart';
import 'package:PiliPlus/services/ui_translate/vietnamese_ui_translations.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/io.dart';

export 'package:PiliPlus/services/ui_translate/glossary_matcher.dart'
    show UiTextWidth;

/// AI 界面翻译服务（路线 B 的落地核心）。
///
/// 设计要点：
/// 1. 持久化「源中文 -> 译文」缓存表：任何字符串只翻译一次，命中即复用，
///    关闭重开不二次翻译（严格满足“译法固定”的需求）。
/// 2. 运行期在渲染边界同步返回：有缓存返回译文，无缓存先返回原文并入队，
///    后台批量翻译完成后写入缓存并自增 [revision] 触发 Obx 局部重建。
/// 3. 批量翻译：把攒到的一批字符串塞进一次 chat 请求（编号列表 -> JSON 数组），
///    显著降低冷启动时的 API 调用次数。

// 图片翻译的下载/请求统一走这里。两条路径分开：
//   - 接口请求（翻译 API）走系统代理，和 app 的 Request 层一致；
//   - 图床下载直连优先 —— app 里的封面图就是直连加载的，实测能通，而走系统
//     代理时这一段可能不通（Network is unreachable, errno 101），表现就是
//     封面正常、只有图片翻译失败。直连失败才退回代理兜底。
// 失败后立刻丢弃客户端：Dart 的 HttpClient 会把 DNS 解析和连接池留在实例里，
// 坏掉的状态会被一直复用，只有重启 app 才好。
Dio? _uiTxDio;
Dio? _uiTxDioDirect;
StreamSubscription<List<ConnectivityResult>>? _uiTxNetSub;

Dio _uiTxBuild(bool useProxy) {
  final dio = Dio(
    BaseOptions(connectTimeout: const Duration(seconds: 15)),
  );
  final host = Pref.systemProxyHost;
  final port = int.tryParse(Pref.systemProxyPort);
  final proxy =
      useProxy && Pref.enableSystemProxy && host.isNotEmpty && port != null;
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: proxy
        ? () => HttpClient()
            ..idleTimeout = const Duration(seconds: 15)
            ..findProxy = ((_) => 'PROXY $host:$port')
            ..badCertificateCallback = (cert, h, p) => true
        : () => HttpClient()..idleTimeout = const Duration(seconds: 15),
  );
  _uiTxNetSub ??= Connectivity().onConnectivityChanged.listen((_) {
    _uiTxDio = null;
    _uiTxDioDirect = null;
  });
  return dio;
}

/// 接口请求：走系统代理
Dio _uiTxClient() => _uiTxDio ??= _uiTxBuild(true);

/// 图床下载：直连优先
Dio _uiTxDirectClient() => _uiTxDioDirect ??= _uiTxBuild(false);

void _dropUiTxClient() {
  final a = _uiTxDio;
  final b = _uiTxDioDirect;
  _uiTxDio = null;
  _uiTxDioDirect = null;
  if (a != null) a.close(force: true);
  if (b != null) b.close(force: true);
}

class UiTranslateService extends GetxService {
  static UiTranslateService get to => Get.find<UiTranslateService>();

  /// 是否开启界面翻译（跟随设置页开关，运行期可即时生效）。
  bool get enabled => Pref.uiTranslateEnabled;

  /// 当前选择的应用语言（含书写/地区规范说明，供模型使用）。
  AppLanguage get currentLanguage => appLanguageByCode(Pref.uiTranslateLang);

  /// 目标语言名称，直接作为提示词里的语言描述（发给模型，不显示给用户）。
  String get targetLang => currentLanguage.toModel;

  /// 目标是否中文家族：中文家族下，本身已是中文的内容不再翻译，仅译外文。
  bool get isChineseTarget => currentLanguage.chineseFamily;

  /// 目标语言是否就是**原文语言**——只有简体中文。
  ///
  /// 只有这一种情况才不调我们自己的 API：B 站是大陆平台，绝大多数内容本来就是
  /// 简体中文，所以"简体中文 → 简体中文"不需要翻译，也就不用花 token。
  ///
  /// **繁体中文 / 粵語 / 简体吴语 / 繁体吴语 / 臺灣閩南語 都不是原文**，
  /// 虽然同属中文家族，但仍要正常调用 API 翻译（简体原文 → 繁体/粤语/吴语/
  /// 闽南语 是实打实的转换）。纯白话字的 Tâi-gí 不标 `chineseFamily`，
  /// 同样不是原文，照常翻译。
  bool get isSourceLanguage => currentLanguage.code == 'zh-CN';

  /// 译文缓存：**目标语言 -> (原文 -> 译文)**。
  ///
  /// 键里必须带目标语言。以前是「原文 -> 译文」一张平表：切换语言时虽然会整表
  /// 清空，但**切换那一刻仍在飞的老语言请求**回来后会照样写进这张表，于是那几条
  /// （常见是卡片上的 UP 名、标题）永远停在旧语言、还随缓存落盘，用户除了手动
  /// 「清除缓存」没有别的办法 —— 这就是「切到 B 语言后个别文本还留在 A 语言」的
  /// 成因。按语言分桶后，老语言的译文只会落进它自己的桶：既不会串进新语言，
  /// 切回原语言时还能直接复用。
  final Map<String, Map<String, String>> _cacheByLang = {};

  /// 语言码与原文之间的分隔符（原文里不会出现这个控制字符）。
  static const String _langSep = '\u0001';

  static String _bucketKey(String lang, String src) => '$lang$_langSep$src';

  /// 当前目标语言的缓存桶。
  Map<String, String> get _cache => _cacheByLang.putIfAbsent(
        currentLanguage.code,
        () => <String, String>{},
      );

  /// 写入一条译文缓存，并同步维护反向索引（3.8.9）。
  ///
  /// 所有缓存写入都必须走这里，否则反向索引会与译文缓存不同步，
  /// 「用译文反查原文」就会失准。超上限时按插入顺序淘汰最老的条目。
  void _putCache(String lang, String src, String value) {
    // 不达标的译文不入缓存（3.8.13）：宁可在界面上回落原文，
    // 也不要把夹中文/照抄原文的结果固化下来。
    if (isStaleTranslation(src, value, lang)) return;
    final bucket = _cacheByLang.putIfAbsent(lang, () => <String, String>{});
    if (!bucket.containsKey(src) && bucket.length >= _maxCachePerLang) {
      // Map 保持插入顺序 → 第一个就是最老的。
      final oldest = bucket.keys.first;
      final oldValue = bucket.remove(oldest);
      if (oldValue != null) {
        _reverseIndex[lang]?.remove(oldValue);
      }
    }
    bucket[src] = value;
    _cacheDirty = true;
    _reverseIndex
        .putIfAbsent(lang, () => <String, String>{})
        .putIfAbsent(value, () => src);
  }

  /// 反向缓存：「**界面语言文本** -> 简体中文」，**按语言分桶**。
  ///
  /// 搜索时要把用户用界面语言输入的关键词翻回简体中文再检索（见
  /// [translateQuery]）。方向与 [_cache] 相反，所以单独一份，键值不能混。
  ///
  /// 3.8.9 起按语言分桶：以前这是一张平表，**持久化时也不带语言标签**，
  /// 于是「换语言 → 重启 App」之后，上一个语言的映射还会被读回来，
  /// 用新语言的词去搜会被还原成旧语言语境下的中文词。现在键里带语言码，
  /// 旧格式（无语言前缀）的残留条目直接丢弃（它只是搜索归一化的加速缓存，
  /// 丢掉后重新搜一次就会重建）。
  final Map<String, Map<String, String>> _reverseCacheByLang = {};

  /// 反向索引：「译文 -> 原文」，按语言分桶（3.8.9）。
  ///
  /// 用途：「用界面语言里看到的译文去搜」应当零成本还原出中文原文
  /// （见 [_reverseLookup]）。以前是每次搜索都线性遍历整张译文缓存找那条
  /// 恰好等于输入的译文 —— 缓存上千条时每次击键都是 O(n)，搜索框会越用越慢。
  /// 现在写入缓存时同步维护这张反向索引，查询变成 O(1)。
  final Map<String, Map<String, String>> _reverseIndex = {};

  /// 单个语言的译文缓存条数上限（3.8.9）。
  ///
  /// 缓存原来无上限：长时间使用 + 多语言切换会把 Hive 里的表撑到很大，
  /// 而且每次落盘都要整表重写。超过上限时按插入顺序淘汰最老的条目。
  static const int _maxCachePerLang = 5000;

  /// 同一个搜索词被多个分栏同时请求时，只发一次翻译请求。
  final Map<String, Future<String?>> _queryInFlight = {};

  /// 正在翻译检索词的并发数；>0 时结果页显示「正在翻译搜索词…」提示。
  final RxInt queryTranslateBusy = 0.obs;

  /// 已渲染但尚未翻译的主可见队列（标题 / 正文 / 按钮 / 标签），等待连续 worker 池消费。
  final Set<String> _pending = <String>{};

  /// 已渲染但尚未翻译的次可见队列（UP 主昵称 / 宽松署名等 `UiTextWidth.wide`），
  /// 优先级低于主可见队列、高于预热队列，避免昵称挤占标题吞吐。
  final Set<String> _pendingSecondary = <String>{};

  /// 正在翻译中的源串集合：跨 worker 与 Obx 重建去重，避免重复入队。
  final Set<String> _inFlight = <String>{};

  /// 每个待翻源串入队时声明的**术语选型宽度**。
  ///
  /// 同一个词在不同界面位置要用不同形态（标题 tight→简称、UP 主名 wide→全称），
  /// 而批量翻译走的是同一支队列——宽度不在入队时记下来，flush 时就只剩
  /// 默认的 normal，简称/全称的分野会在批量化这一步被抹平。
  /// 与各队列同生命周期：取走即清。
  final Map<String, UiTextWidth> _pendingWidth = <String, UiTextWidth>{};

  /// **高优先级**待翻队列。
  ///
  /// 使用场景：更新弹窗在 App 启动那一刻就出现，而主页面同一时间会一次性把几十条
  /// 界面文案排进 [_pending]。如果按普通队列走，用户要对着未翻译的弹窗等很久。
  ///
  /// 所以弹窗正文走这里：调度时**与主可见队列交替防饿死**。
  final Set<String> _pendingUrgent = <String>{};

  /// **低优先级**预热队列（`precache` / `prewarm`）。
  ///
  /// 只有在 [_pendingUrgent]、[_pending] 与 [_pendingSecondary] 都为空时才会被消化，
  /// 避免后台 300+ 条菜单预热挤占首屏可见标题和评论。
  final Set<String> _pendingPrecache = <String>{};

  /// 翻译缓存的写入进度（用于 UI 读取以触发 Obx 重建）。
  final RxInt revision = 0.obs;
  /// 目标语言代数：每次切语言 +1。整块 UI 想彻底换语言时用它当 key。
  final RxInt languageEpoch = 0.obs;

  /// 当前实际生效的内置模型 ID（供设置页响应式展示）。
  final RxString activeBuiltinModel =
      BuiltinTranslate.defaultFallbackModel.obs;

  /// 内置模型会话级熔断器与高档探活控制器。
  final BuiltinModelCircuitBreaker _builtinBreaker =
      BuiltinModelCircuitBreaker();

  /// 失败后的冷却退避重试追踪器（2s → 30s → 90s → 300s，替代旧 `_failedOnce` 永久放弃）。
  final TranslationRetryTracker _retryTracker = TranslationRetryTracker();

  /// 唤醒冷却到期词条的单次定时器（无轮询）。
  Timer? _retryWakeTimer;

  /// 当前活跃在飞请求的取消令牌集合；切语言/清缓存/服务关闭时统一中止。
  final Set<CancelToken> _activeCancelTokens = <CancelToken>{};

  /// 正在运行的连续 worker 数量（替代旧 `_busy` 整窗锁）。
  int _activeWorkers = 0;
  bool _lastFlushTookUrgent = false;

  /// 调度代数。切换目标语言/清缓存时自增，让**旧的一批 worker**
  /// 不再干扰新语言的 `_activeWorkers`、`_inFlight` 与调度。
  int _flushSeq = 0;

  /// 界面翻译单条/微批请求的接收超时。
  /// 内置网关 2B 常规耗时 0.6~1.9s，收紧到 10s 快速止损；自备 API 保持 60s。
  static const Duration _builtinReceiveTimeout = Duration(seconds: 10);
  static const Duration _customReceiveTimeout = Duration(seconds: 60);

  Duration get _activeReceiveTimeout =>
      usingBuiltinTranslate ? _builtinReceiveTimeout : _customReceiveTimeout;

  /// 有界队列容量上限：快速划过屏幕时淘汰最老不可见项，确保当前视口始终优先。
  static const int _maxPendingPrimary = 96;
  static const int _maxPendingSecondary = 96;
  static const int _maxPendingPrecache = 300;

  /// 预热队列并发上限（10 路总并发中最多占 3 路，预留 7 路秒响应用户滚动）。
  static const int _maxPrecacheConcurrent = 3;

  Timer? _debounce;
  Timer? _persistTimer;
  Timer? _persistQueryTimer;
  bool _cacheDirty = false;
  bool _queryCacheDirty = false;

  /// 持久化防抖窗口（合并高频写入，避免主线程频繁全表 jsonEncode）。
  static const Duration _persistDebounce = Duration(seconds: 4);

  /// 修订号真节流窗口：连续收到译文时每 250ms 稳定刷新一次，不再被尾随防抖饿死。
  static const Duration _revisionThrottleWindow = Duration(milliseconds: 250);

  /// 单批最大字符串条数（自备 API）。
  static const int _batchSize = 16;

  /// 同时并发的 worker 上限。
  static const int _maxConcurrent = 10;

  /// 收集待翻译字符串的防抖窗口（较短，减少首屏等待）。
  static const Duration _debounceWindow = Duration(milliseconds: 100);

  /// 最近一次翻译失败的原因，供设置页诊断展示。
  final RxnString lastError = RxnString();

  /// 「模型返回条数 ≠ 请求条数」的累计次数（3.8.9）。
  ///
  /// 这种情况会让那几条永远停在原文且没有任何提示，只有这里能看出来。
  int _mismatchCount = 0;

  /// 诊断用：模型输出条数异常的累计次数。
  int get translationMismatchCount => _mismatchCount;

  /// 处于“显示原文”态的评论/动态条目 id 集合（按条切换）。
  final Set<String> _originalIds = <String>{};

  /// 原文/译文切换的版本号，供各条 Obx 订阅以刷新。
  final RxInt contentRev = 0.obs;

  /// 弹幕翻译运行时开关。默认值随引擎走：
  /// * 内置官方模型——免费、不消耗用户配额，**默认开**，点了直接生效；
  /// * 自备 API——消耗用户自己的 token，**默认关**，首次开启仍弹确认框。
  ///
  /// 不持久化：**整个 App 会话内有效**（3.8.9 更正注释——以前写的是「每次进入
  /// 播放器重新按默认值来」，与实现不符）。换翻译引擎时会按新引擎重算默认值
  /// （见 `AiSettingController.saveUiTranslateProvider`）。
  final RxBool danmakuTranslate = RxBool(usingBuiltinTranslate);

  /// 是否具备使用弹幕翻译的条件：界面翻译已启用，且翻译通道的地址与模型可用。
  ///
  /// 注意用**解析后**的 [translateApiUrl] / [translateModel] 而不是直接读
  /// `Pref.uiTranslateApiUrl` / `Pref.uiTranslateModel`——后者在内置引擎下
  /// 是空串（内置的地址/模型来自 BuiltinTranslate），会让按钮对内置用户消失。
  bool get canTranslate =>
      enabled && translateApiUrl.trim().isNotEmpty && translateModel.trim().isNotEmpty;

  /// 内容型文本（视频/专栏/直播标题等）是否需要翻译。
  ///
  /// 与界面文案的区别：内容量很大，且**只有目标语言不是原文（简体中文）时**
  /// 才值得翻——简体中文界面下这些标题本来就是中文，原样显示即可。
  bool get translateContent => enabled && !isSourceLanguage;

  /// 供 Obx 订阅的版本：读一次 [revision] 建立依赖，语言切换/关闭翻译后能重建。
  ///
  /// 搜索结果里的标题默认走「按 `<em>` 高亮分段渲染」那条路，逐段文本翻不了；
  /// 只有本方法返回 true 时才改成整句走 [tx]。所以调用点必须在 Obx 里读它，
  /// 才能跟着语言切换即时刷新。
  /// 判断搜索词是不是中文原文（简体、繁體字形都算）。
  ///
  /// 含汉字、且不含日文假名/韩文谚文/日文独有字时算中文。B 站搜索接口只认
  /// 中文原文：用户直接输入中文（无论简繁）时它本身就是接口要的词，再过一遍
  /// AI 回译纯属浪费，还会把繁體词翻得面目全非。简体/繁體互搜由检索侧的
  /// 确定性变体（zhSearchVariants）覆盖，不依赖模型。
  static bool isSourceLanguageChinese(String text) =>
      looksLikeChineseScript(text);

  static bool contentTranslationActive() {
    if (!Get.isRegistered<UiTranslateService>()) return false;
    final service = to;
    service.revision.value;
    return service.translateContent;
  }

  /// 是否正在把搜索词翻成简体中文（结果页据此显示等待提示）。
  bool get isTranslatingQuery => queryTranslateBusy.value > 0;

  /// 把用户在搜索框里输入的词（当前界面语言）翻回简体中文。
  ///
  /// 返回 `null` 表示**不需要翻译**：界面翻译没开、目标语言本来就是简体中文、
  /// 输入为空、或翻译失败。调用方此时应直接用原词检索——搜索绝不能因为
  /// 翻译不可用而整个失效。
  ///
  /// 三条快路径，命中任一都不发请求：
  /// 1. 反向缓存命中（同一个词本次会话搜过）；
  /// 2. **反查译文缓存**——用户搜的词正好等于某条已译内容，直接反查出中文原文。
  ///    这正是「视频标题被译成日语后，用日语标题去搜」的场景，零成本；
  /// 3. 并发去重（结果页 5 个分栏同时开搜同一个词，只发一次请求）。
  Future<String?> translateQuery(String text) async {
    final query = text.trim();
    if (query.isEmpty || !translateContent) return null;
    // 输入的就是简体中文：它本身就是接口要的原文，不用过翻译。
    if (isSourceLanguageChinese(query)) return null;

    final cached = _reverseCacheByLang[currentLanguage.code]?[query];
    if (cached != null) return cached;

    final reversed = _reverseLookup(query);
    if (reversed != null) {
      _reverseCacheByLang
          .putIfAbsent(currentLanguage.code, () => <String, String>{})[query] =
          reversed;
      _schedulePersistQuery();
      return reversed;
    }

    // 术语表精确反查快路径：例如日语搜「フウ」→「阿芙」、搜「ゼンゼロ」→「绝区零」。
    ensureGlossaryReady();
    final glossaryZh = _glossaryTranslate(query, 'zh-CN', UiTextWidth.wide);
    if (glossaryZh != null &&
        glossaryZh.isNotEmpty &&
        glossaryZh != query &&
        isSourceLanguageChinese(glossaryZh)) {
      _reverseCacheByLang
          .putIfAbsent(currentLanguage.code, () => <String, String>{})[query] =
          glossaryZh;
      _schedulePersistQuery();
      return glossaryZh;
    }

    final pending = _queryInFlight[query];
    if (pending != null) return pending;

    final future = _translateToSource(query);
    _queryInFlight[query] = future;
    try {
      return await future;
    } finally {
      _queryInFlight.remove(query);
    }
  }

  /// 在「中文原文 -> 界面语言译文」缓存里反查：找出译文恰好等于 [text] 的原文。
  String? _reverseLookup(String text) {
    // 3.8.9：改走反向索引，不再线性扫整张译文缓存。
    return _reverseIndex[currentLanguage.code]?[text];
  }

  Future<String?> _translateToSource(String query) async {
    queryTranslateBusy.value++;
    // 反向缓存的方向是「界面语言文本 -> 简体中文」，语言一换就不成立：
    // 请求回来时语言已经变了的话，这条结果不能再写回。
    final reqLang = currentLanguage.code;
    try {
      final out = await _translateChunkToSource([query]);
      final result = out.isEmpty ? '' : out.first.trim();
      if (result.isEmpty) return null;
      if (reqLang == currentLanguage.code) {
        _reverseCacheByLang
            .putIfAbsent(reqLang, () => <String, String>{})[query] = result;
        _schedulePersistQuery();
      }
      return result;
    } catch (e, st) {
      lastError.value = e.toString();
      logger.e('搜索词回译失败', error: e, stackTrace: st);
      return null;
    } finally {
      queryTranslateBusy.value--;
    }
  }

  bool showOriginalFor(String id) => _originalIds.contains(id);

  void toggleShowOriginal(String id) {
    if (!_originalIds.remove(id)) _originalIds.add(id);
    contentRev.value++;
  }

  /// 评论/动态正文取词：该条处于“显示原文”态返回原文，否则返回译文。
  ///
  /// 与 [tx] 同理，**先读一次 [revision] 再走提前返回**：这条路径同样会被
  /// `Obx(() => Text(...))` 包住，处于「显示原文」态时若直接返回，外层 Obx 就成了
  /// 空 Obx，会运行时报错并显示成灰色错误块。
  String commentText(String src, String id) {
    revision.value;
    if (_originalIds.contains(id)) return src;
    // 评论区按窄位选型：这里是社区语境，游戏术语优先用通行简称
    // （ゼンゼロ / スタレ / ブルアカ / アクナイ…），与用户口径一致。
    return _tx(src, UiTextWidth.tight);
  }

  /// [commentText] 的异步版：等译文真正到齐再返回。复制整条评论这类
  /// 一次性动作（不参与渲染，通常拿不到缓存）用它，避免复制到手的仍是原文。
  /// 「显示原文」态原样返回；其余与 [txAsync] 同口径（关闭／无待翻内容原样返回）。
  Future<String> commentTextAsync(String src, String id) async {
    if (_originalIds.contains(id)) return src;
    return txAsync(src);
  }

  /// 弹幕翻译确认弹窗的提示文案。
  ///
  /// **源文案用英文**，两个作用：
  /// 1. 兜底可读性——界面翻译没开、接口没配好或译文还没回来时，英文对非中文
  ///    用户总比中文可读；
  /// 2. 开启翻译后它照常按目标语言自动翻译（英文 → 目标语言）。目标语言是中文
  ///    家族时 `_tx` 不调我们的 API（见 _tx），所以那时它保持英文——这也正是
  ///    "英文兜底"要解决的场景。
  ///
  /// 三处引用（[prewarm] 列表、播放器按钮预热、弹窗正文）共用这一个常量，
  /// 避免抄成不同字符串导致"预热了 A、渲染的是 B"，预热永远不生效。
  static const String danmakuTranslateWarning =
      'Danmaku AI translation consumes a lot of tokens, and enabling it '
      'reloads the danmaku currently on screen. Continue?';

  /// 需要“提前翻好”的高频交互文案（弹窗/按钮），避免首次出现时来不及译。
  static const List<String> _commonPrewarm = [
    danmakuTranslateWarning,
    '取消',
    '确定',
    '弹幕翻译',
    // 评论区排序标签（左上/右上）：高频出现，提前译好，避免首屏显示原文。
    '最新评论',
    '最新',
    '最热评论',
    '最热',
    '精选评论',
    '精选',
    // 缓存/下载界面状态（见 bili_download_entry_info.dart）：
    '正在下载',
    '正在下载音频',
    '获取弹幕',
    '获取播放地址',
    '下载完成',
    '下载失败',
    '音频下载失败',
    '获取弹幕失败',
    '获取播放地址失败',
    '暂停中',
    '等待中',
  ];

  /// 预热常用文案：开启翻译后调用，走低优先级预热队列避免抢占首屏。
  void prewarm() {
    if (!enabled) return;
    // 原文语言（简体中文）下 `_tx` 根本不会请求我们的 API（见 _tx），没有可预热的东西
    if (isSourceLanguage) return;
    var queued = false;
    for (final s in _commonPrewarm) {
      if (_cache.containsKey(s)) continue;
      if (_inFlight.contains(s) ||
          _pending.contains(s) ||
          _pendingSecondary.contains(s) ||
          _pendingUrgent.contains(s)) {
        continue;
      }
      if (!_retryTracker.canAttempt(s)) continue;
      final res = enqueueRecencyBounded(
        _pendingPrecache,
        s,
        maxSize: _maxPendingPrecache,
      );
      if (res.added) queued = true;
    }
    if (queued) _scheduleFlush();
  }

  @override
  void onInit() {
    super.onInit();
    // Target definitions are part of the translation contract. When prompts
    // change, old translations must not mask the new rules. The cache is
    // scoped to the currently selected language (language changes clear it),
    // so invalidate it once on upgrade.
    //
    // revision 4 (1.2.0): 内置引擎把指令从 user 挪进 system。在此之前产生的
    // 译文里可能混着我们指令的译文（表现为评论里反复出现「直接翻訳結果のみを
    // 出力し…」且随页面渲染轮数叠加）。这些坏译文已落盘、且以原文为 key，
    // **光改提示词不会自愈**——必须清一次缓存让它们重译。
    // 这次的提示词改动影响所有目标语言，所以不再按 revisedTargets 挑语言。
    // 5：提示词新增「只做翻译、不解答」与「无需翻译时原样输出」，
    // 且空输入判据由「非空」收紧为「含可译字符」——旧译文必须重译。
    // 6：日语下界面标签改固定短译（已关注→フォロー中、关注→フォローする）。
    // 旧译文里已经缓存了「フォローしました」这类长译法，而缓存以原文为 key、
    // 光改提示词不会自愈，必须清一次让它重译。
    // 7：缓存从「原文 -> 译文」平表改成「语言 + 原文 -> 译文」。旧表没有语言维度，
    // 里面混着历史切换语言时被老语言请求写进去的坏条目、无法判断归属，只能整体
    // 丢弃重译一次（一次性代价，换来以后切换语言不再串语言）。
    // 8：提示词新增「平行变体风格一致」约束（「缓存视频/缓存音频」这类成组词条必须
    // 用同一构词模式）。旧缓存里存的是风格不统一的译法，不重译就不会自愈。
    // 9：术语表接入 + 全称/简称机制。
    // 10：用户再次强调「内部统一」——之前的第 8 条约束写得太含糊（只说"同一构词模式"
    // 没说清「要么全 A 要么全 B」），模型仍产出「動画をキャッシュ」+「キャッシュ音響」
    // 这种混搭。这次把规则写成可判定的形式，并把缓存/下载那组成组词条直接钉死。
    // 11：术语表匹配与数据全面升级（清理 Ruby/Wiki 标签、多候选语境消歧、2 字专名句中触发、
    // 缺译文回退、日常词守卫），清一次旧缓存避免残留「アフ」「アフロディーテ」「{{Rubi|...}}」。
    const promptRevision = 11;
    if (Pref.uiTranslatePromptRevision < promptRevision) {
      Pref.uiTranslateCache = {};
      Pref.uiTranslatePromptRevision = promptRevision;
    }
    _loadCache(Pref.uiTranslateCache);
    _loadReverseCache(Pref.uiTranslateQueryCache);
    // 肖伯纳字母转写引擎升级（v0.2.0 → v1.0.0：ReadLex + 通用美式两套标准，
    // r 化合字 / LOT 𐑪 / and 𐑯 修正）：旧标准下缓存的 `en-Shaw` 译文已过期，
    // 只清 `en-Shaw` 这一个桶并让它按新标准重译，其余语言缓存完整保留。
    const shavianCacheVersion = 1;
    if (Pref.uiTranslateShavianCacheVersion < shavianCacheVersion) {
      final removed = _cacheByLang.remove('en-Shaw') != null;
      final removedRev = _reverseIndex.remove('en-Shaw') != null;
      _reverseCacheByLang.remove('en-Shaw');
      Pref.uiTranslateShavianCacheVersion = shavianCacheVersion;
      if (removed) _persist();
      if (removedRev) _persistQuery();
    }
    // 肖伯纳字母（en-Shaw）拼写标准：与用户偏好保持同步（默认 ReadLex）。
    ShavianConverter.standard = ShavianConverter.normalizeStandard(
      Pref.uiTranslateShavianStandard,
    );
    // 预热术语表索引：5 万多条形态的构建挪到启动后台，避免首帧卡死。
    // 只在已启用翻译时才需要；默认所有词表关闭，构建出来也是空表。
    warmGlossary();
    _syncActiveBuiltinModel();
    if (enabled &&
        usingBuiltinTranslate &&
        Pref.uiTranslateBuiltinModel == BuiltinTranslateModel.auto) {
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (!enabled || !usingBuiltinTranslate) return;
        if (Pref.uiTranslateBuiltinModel != BuiltinTranslateModel.auto) return;
        unawaited(_maybeProbePreferredBuiltinModel());
      });
    }
  }

  void _cancelAllActiveFlushes(String reason) {
    final tokens = _activeCancelTokens.toList(growable: false);
    _activeCancelTokens.clear();
    for (final token in tokens) {
      if (!token.isCancelled) token.cancel(reason);
    }
  }

  bool get _hasAnyPending =>
      _pendingUrgent.isNotEmpty ||
      _pending.isNotEmpty ||
      _pendingSecondary.isNotEmpty ||
      _pendingPrecache.isNotEmpty;

  void _cleanPendingWidthIfUnused(String key) {
    if (!_pending.contains(key) &&
        !_pendingSecondary.contains(key) &&
        !_pendingUrgent.contains(key) &&
        !_pendingPrecache.contains(key)) {
      _pendingWidth.remove(key);
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    _persistTimer?.cancel();
    _persistQueryTimer?.cancel();
    _revisionCoalescer.cancel();
    _retryWakeTimer?.cancel();
    _cancelAllActiveFlushes('service closed');
    flushPersistIfDirty();
    super.onClose();
  }

  /// 全局静态入口：把任意要显示的源字符串映射为译文。
  ///
  /// 该函数是同步的、必须在 build 里安全调用。未开启、空串、未命中缓存时
  /// 一律回退原文，同时把原文入队等待后台翻译。
  ///
  /// **必须在任何提前返回之前读一次 [revision]。** 调用方大量写成
  /// `Obx(() => Text(uiTx(x)))`，而 GetX 的 Obx 若整次 build 没读到任何可观察量
  /// 就直接运行时报错；报错后 release 构建会把该子树替换成灰色的错误块
  /// （`RenderErrorBox`）—— 用户看到的就是卡片里凭空多出一块灰。
  ///
  /// 空串是最容易踩到的提前返回分支：没填 UP 名的条目 `RcmdOwner.name` 就是 `''`，
  /// 于是「UP 名」那一行的 Obx 变成空 Obx、整行变灰。同理还有标题为空的信息流条目。
  ///
  /// [width] 描述调用处能容纳的译文宽度层级（见 [UiTextWidth]）：术语表里的
  /// 全称/简称按它决定用哪一个。默认 [UiTextWidth.normal]，现有调用方无需改动；
  /// 列表标题 / 按钮这类最窄的位置用 [txTight]。
  static String tx(String src, {UiTextWidth width = UiTextWidth.normal}) {
    if (!Get.isRegistered<UiTranslateService>()) return src;
    final service = to;
    service.revision.value;
    if (src.isEmpty) return src;
    return service._tx(src, width);
  }

  /// 仅做同步查表（钉扎 / 离线字典 / 术语表 / 已命中缓存），绝不将未命中项排入
  /// 交互式 UI 主队列 [_pending]。供播放页活体弹幕渲染与原位换文使用。
  static String txCachedOnly(
    String src, {
    UiTextWidth width = UiTextWidth.tight,
  }) {
    if (!Get.isRegistered<UiTranslateService>()) return src;
    final service = to;
    service.revision.value;
    if (src.isEmpty) return src;
    return service._txCachedOnly(src, width);
  }

  /// 是否开启「特定术语统一翻译」（安全回退：单元测试未打开 Hive 时默认开启）。
  bool get unifiedTermsEnabled {
    try {
      return Pref.uiTranslateUnifiedTerms;
    } catch (_) {
      return true;
    }
  }

  /// 切换「特定术语统一翻译」开关后立即刷新界面，不清空缓存。
  void onUnifiedTermsSettingChanged() {
    revision.value++;
  }

  String? _lookupUnifiedOrShavian(String src, String langCode) {
    final hit = lookupUnifiedUiTerm(src, langCode);
    if (hit != null) return hit;
    if (langCode == 'en-Shaw' && ShavianConverter.isLoaded) {
      final enHit = lookupUnifiedUiTerm(src, 'en');
      if (enHit != null) return ShavianConverter.convertUiText(enHit);
    }
    return null;
  }

  String? _lookupShortRegionOrShavian(String region, String langCode) {
    final hit = lookupIpShortRegion(region, langCode);
    if (hit != null) return hit;
    if (langCode == 'en-Shaw' && ShavianConverter.isLoaded) {
      final enHit = lookupIpShortRegion(region, 'en');
      if (enHit != null) return ShavianConverter.convertUiText(enHit);
    }
    return null;
  }

  /// 统一解析 IP 属地（sync）：
  /// - 开启统一术语时：拆分为共享前缀 key `'IP属地'` + 归一化简称地区，保证同界面前缀 100% 一致；
  /// - 关闭统一术语时：仍对地区做简化归一化（如 `中国香港 → 香港`、`美利坚合众国 → 美国`）。
  String? _tryResolveIpLocationSync(
    String src, {
    required bool cachedOnly,
    required bool urgent,
    UiTextWidth width = UiTextWidth.normal,
  }) {
    final parsed = parseIpLocation(src);
    if (parsed == null) return null;
    final langCode = currentLanguage.code;
    if (!unifiedTermsEnabled) {
      final normalizedSrc = 'IP属地：${parsed.normalizedRegion}';
      if (normalizedSrc == src) return null;
      return cachedOnly
          ? _txCachedOnly(normalizedSrc, width)
          : (urgent ? _txUrgent(normalizedSrc) : _tx(normalizedSrc, width));
    }
    final label =
        _lookupUnifiedOrShavian('IP属地', langCode) ??
        (cachedOnly
            ? _txCachedOnly('IP属地', UiTextWidth.tight)
            : (urgent
                  ? _txUrgent('IP属地')
                  : _tx('IP属地', UiTextWidth.tight)));
    final region =
        _lookupShortRegionOrShavian(parsed.normalizedRegion, langCode) ??
        (cachedOnly
            ? _txCachedOnly(parsed.normalizedRegion, UiTextWidth.tight)
            : (urgent
                  ? _txUrgent(parsed.normalizedRegion)
                  : _tx(parsed.normalizedRegion, UiTextWidth.tight)));
    return formatIpLocation(label, region, langCode);
  }

  Future<String?> _tryResolveIpLocationAsync(String src) async {
    final parsed = parseIpLocation(src);
    if (parsed == null) return null;
    final langCode = currentLanguage.code;
    if (!unifiedTermsEnabled) {
      final normalizedSrc = 'IP属地：${parsed.normalizedRegion}';
      if (normalizedSrc == src) return null;
      return txAsync(normalizedSrc);
    }
    final label =
        _lookupUnifiedOrShavian('IP属地', langCode) ?? await txAsync('IP属地');
    final region =
        _lookupShortRegionOrShavian(parsed.normalizedRegion, langCode) ??
        await txAsync(parsed.normalizedRegion);
    return formatIpLocation(label, region, langCode);
  }

  String _txCachedOnly(String src, [UiTextWidth width = UiTextWidth.tight]) {
    revision.value;
    if (!enabled) return src;
    if (!_hasTranslatableText(src)) return src;
    if (isSourceLanguage) return src;
    if (looksLikeNativeScript(src, currentLanguage.nativeScript)) return src;
    if (currentLanguage.latinOnly && !_hanRe.hasMatch(src)) return src;
    final pinned = _pinnedTranslations[src]?[currentLanguage.code];
    if (pinned != null) return pinned;
    if (unifiedTermsEnabled) {
      final unified = _lookupUnifiedOrShavian(src, currentLanguage.code);
      if (unified != null) return unified;
    }
    final ipHit = _tryResolveIpLocationSync(
      src,
      cachedOnly: true,
      urgent: false,
      width: width,
    );
    if (ipHit != null) return ipHit;
    if (currentLanguage.code == 'vi') {
      final offline = vietnameseUiTranslation(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'mn-Mong') {
      final offline = mongolianUiTranslation(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'ug-Latn') {
      final offline = UyghurUeyToUlyConverter.lookupOfflineUi(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'en-Shaw' && ShavianConverter.isLoaded) {
      final pinnedEn = _pinnedTranslations[src]?['en'];
      if (pinnedEn != null) return ShavianConverter.convertUiText(pinnedEn);
    }
    final glossary = _glossaryTranslate(src, currentLanguage.code, width);
    if (glossary != null) return glossary;
    return _cache[src] ?? src;
  }

  /// [tx] 的窄位变体：列表标题 / 按钮 / Tab 等最窄处显式使用，
  /// 术语命中时倾向用官方简称（ゼンゼロ、ブルアカ这一类）。
  static String txTight(String src) => tx(src, width: UiTextWidth.tight);

  /// 宽松位置（UP 主名字等署名场景）的术语选型：**一律全称**。
  static String txWide(String src) => tx(src, width: UiTextWidth.wide);

  /// **离线**固定译名查询：不依赖服务注册、不读设置、不入队，查不到返回 null。
  ///
  /// 给「固定 UI 标签」在构建期同步取词用（如字幕轨道名）：这些标签的语义由
  /// 调用方传入的 [langCode]（目标语言）决定，与界面当前的运行期状态无关。
  /// 查词顺序与 [_tx] 一致：人工钉扎表 → 越南语离线词典。
  ///
  /// 没命中时调用方应回退到 [tx] / [uiTxP] 走常规管道（跟随界面语言、
  /// 未命中的模板排进翻译队列异步补译）。
  static String? txOffline(String src, String langCode) {
    final pinned = _pinnedTranslations[src]?[langCode];
    if (pinned != null) return pinned;
    if (langCode == 'vi') return vietnameseUiTranslation(src);
    if (langCode == 'mn-Mong') return mongolianUiTranslation(src);
    if (langCode == 'ug-Latn') {
      return UyghurUeyToUlyConverter.lookupOfflineUi(src);
    }
    if (langCode == 'en-Shaw' && ShavianConverter.isLoaded) {
      final pinnedEn = _pinnedTranslations[src]?['en'];
      if (pinnedEn != null) return ShavianConverter.convertUiText(pinnedEn);
    }
    return null;
  }

  /// **高优先级**变体：译文插队到普通队列之前。
  ///
  /// 只给「用户一进 App 就盯着看、且必须等译文」的内容用 —— 目前只有更新弹窗。
  /// 主界面会在启动那一刻把几十条文案塞进普通队列，弹窗正文若也排队，
  /// 用户就得对着未翻译的更新说明干等（见 [_pendingUrgent]）。
  static String txUrgent(String src) {
    if (!Get.isRegistered<UiTranslateService>()) return src;
    final service = to;
    // 与 tx 一样先读 revision：这样调用点所在的 Obx 才能在译文回来后重建。
    service.revision.value;
    if (src.isEmpty) return src;
    return service._txUrgent(src);
  }

  /// 批量**预热**翻译：用户还没打开某个二级界面 / 弹窗时，先把里面可能出现的
  /// 文案排进队列翻好，等他真正点开就能直接看到译文。
  ///
  /// 场景：进入「我的 → 离线缓存」后，缓存视频右侧 ⋮ 会弹出十几个菜单项、
  /// 点删除还会再弹确认框——这些文案此时一个都没渲染过，自然也没进过翻译队列。
  /// 等用户点开才翻，就会先看到中文再跳成日文。
  ///
  /// 优先级：**普通队列**。预热是「点开才出现」的推测性内容，不属于
  /// 「用户正盯着看」——3.6.7 评估（PROGRESS-3.6.4-3.6.7 §六）确认把预热
  /// 灌进 `_pendingUrgent` 会让优先队列排他取空 15~40s，下拉刷新的新标题
  /// 被饿死。`_pendingUrgent` 只留 [txUrgent]（更新弹窗等真阻塞 UI）。
  ///
  /// 同步可得的字符串（钉扎译名、越南语离线词典、原文语言、同书写系统）
  /// 直接跳过：`uiTx()` 渲染时同步返回，排进队列只会浪费请求额度。
  ///
  /// 已缓存 / 已命中术语表的条目直接跳过，不产生请求。
  static void precache(
    Iterable<String> sources, {
    UiTextWidth width = UiTextWidth.normal,
  }) {
    if (!Get.isRegistered<UiTranslateService>()) return;
    final service = to;
    if (!service.enabled) return;
    final langCode = service.currentLanguage.code;
    if (service.isSourceLanguage) return;
    final nativeScript = service.currentLanguage.nativeScript;
    var queued = false;
    for (final src in sources) {
      if (src.isEmpty) continue;
      if (service._cache.containsKey(src)) continue;
      if (_pinnedTranslations[src]?[langCode] != null) continue;
      if (service.unifiedTermsEnabled &&
          service._lookupUnifiedOrShavian(src, langCode) != null) {
        continue;
      }
      if (parseIpLocation(src) != null) continue;
      if (langCode == 'vi' && vietnameseUiTranslation(src) != null) continue;
      if (langCode == 'mn-Mong' && mongolianUiTranslation(src) != null) continue;
      if (langCode == 'ug-Latn' &&
          UyghurUeyToUlyConverter.lookupOfflineUi(src) != null) {
        continue;
      }
      if (langCode == 'en-Shaw' &&
          ShavianConverter.isLoaded &&
          _pinnedTranslations[src]?['en'] != null) {
        continue;
      }
      if (looksLikeNativeScript(src, nativeScript)) continue;
      if (service._inFlight.contains(src) ||
          service._pending.contains(src) ||
          service._pendingSecondary.contains(src) ||
          service._pendingUrgent.contains(src)) {
        continue;
      }
      if (!service._retryTracker.canAttempt(src)) continue;
      final res = enqueueRecencyBounded(
        service._pendingPrecache,
        src,
        maxSize: _maxPendingPrecache,
      );
      for (final evicted in res.evicted) {
        service._cleanPendingWidthIfUnused(evicted);
      }
      service._pendingWidth.putIfAbsent(src, () => width);
      if (res.added) queued = true;
    }
    if (queued) service._scheduleFlush();
  }
  /// [precache] 的延迟版：等首屏渲染完再排队。
  static void precacheLater(
    Iterable<String> sources, {
    UiTextWidth width = UiTextWidth.normal,
  }) {
    final list = sources.toList(growable: false);
    Future<void>.delayed(
      const Duration(milliseconds: 600),
      () => precache(list, width: width),
    );
  }

  String _tx(String src, [UiTextWidth width = UiTextWidth.normal]) {
    // 始终读取一次修订号：即便翻译关闭，也能让包裹本调用的 Obx 拥有合法依赖，
    // 避免 GetX “空 Obx” 运行时报错；开启时则据此在译文回来后刷新。
    revision.value;
    if (!enabled) return src;
    // 纯空白同样算「没有可翻的东西」——**不能只判 isEmpty**。
    //
    // 只判空串会漏掉「只有空格 / 换行 / 零宽字符」的内容，而模型收到这样的
    // user 消息时会回一句**元信息**而不是译文（实测原文：
    // 「（ユーザーからのメッセージが空であるため、翻訳できません。）」）。
    // 那句话是非空的，于是被当成译文写进缓存、显示在评论区里 —— 用户看到的就是
    // 「译文里混进了模型自己的说明」。这是本问题在接入内置引擎**之前**就存在的
    // 原因：它与提示词放在 system 还是 user 无关，纯属空输入没拦住。
    if (!_hasTranslatableText(src)) return src;
    // 目标语言就是原文语言（简体中文）时：**完全不调我们自己配置的 API**。
    //
    // B 站是大陆平台，绝大多数内容本来就是简体中文，"简体中文 → 简体中文"没有
    // 可翻的东西，所以直接返回原文：既不花用户自己配的 API token，界面也不会
    // 因为多一次请求而闪。
    //
    // 评论区外文另有 B 站自带的**免费**翻译兜底：每条评论下面那个「翻译」按钮走
    // `ReplyGrpc.translateReply`（`bilibili.main.community.reply.v1.Reply/
    // TranslateReply`），与 PiliNara / PiliPlus 原版一致。
    //
    // 注意：**只有简体中文**走这条捷径。繁体中文 / 粤语 / 吴语 / 闽南语等虽然
    // 同属中文家族，但对简体原文来说并不是原文，仍然要正常调用 API 翻译。
    if (isSourceLanguage) return src;
    // 原文本来就用目标语言书写（日语界面里的日文标题、韩语界面里的韩文标题）
    // → 不需要翻译，原样返回：既省 token，也不会把专有名词译歪。
    // 只在「文字与语言一一对应」时才这么判（见 looksLikeNativeScript）。
    if (looksLikeNativeScript(src, currentLanguage.nativeScript)) return src;
    // 目标语言用拉丁字母书写（tâi-gí 白话字）时，原文里连一个汉字都没有，
    // 说明它本来就是译文或纯拉丁内容：再送一遍模型只会得到「A ê A」
    // 这种自我循环（3.8.13）。
    if (currentLanguage.latinOnly && !_hanRe.hasMatch(src)) return src;
    // 人工固定译名优先于缓存与模型：钉住的译法必须始终生效。
    final pinned = _pinnedTranslations[src]?[currentLanguage.code];
    if (pinned != null) return pinned;
    if (unifiedTermsEnabled) {
      final unified = _lookupUnifiedOrShavian(src, currentLanguage.code);
      if (unified != null) return unified;
    }
    final ipHit = _tryResolveIpLocationSync(
      src,
      cachedOnly: false,
      urgent: false,
      width: width,
    );
    if (ipHit != null) return ipHit;
    // 越南语界面的离线字典（贡献自 PR #2）：固定 UI 标签零请求秒回，
    // 放在术语表/缓存之前；动态内容（标题/评论/字幕）不会出现在字典里。
    // 只对主动选择越南语的用户生效，AI 翻译关闭时同样生效。
    if (currentLanguage.code == 'vi') {
      final offline = vietnameseUiTranslation(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'mn-Mong') {
      final offline = mongolianUiTranslation(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'ug-Latn') {
      final offline = UyghurUeyToUlyConverter.lookupOfflineUi(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'en-Shaw' && ShavianConverter.isLoaded) {
      final pinnedEn = _pinnedTranslations[src]?['en'];
      if (pinnedEn != null) return ShavianConverter.convertUiText(pinnedEn);
    }
    // 术语表优先于缓存（3.6.5.1 修回）。
    //
    // 3.6.4 为了性能把顺序改成「缓存 → 术语表」，理由是术语表未命中整串时会
    // 退化成遍历上万个形态做子串扫描。但 3.6.5 已经**彻底移除了子串替换**，
    // `_glossaryTranslate` 现在只剩一次 map 查找，与缓存查询同为 O(1)，
    // 当初的性能理由不再成立。
    //
    // 而缓存优先会带来真问题：模型早先翻错的译文（如「桑多涅」→「サンドロネ」）
    // 会永久压住词表里的正确官方名（サンドローネ），因为缓存以原文为 key、
    // 命中即返回，词表根本没机会介入。术语表存在的意义就是覆盖模型的自由发挥，
    // 所以必须排在缓存前面。
    final glossary = _glossaryTranslate(src, currentLanguage.code, width);
    if (glossary != null) return glossary;
    final hit = _cache[src];
    if (hit != null) return hit;
    // 冷却期内不重复入队（防止 Obx 重建风暴）；到期后由 _retryWakeTimer 自动唤醒补翻。
    if (!_retryTracker.canAttempt(src)) return src;
    // 已在翻译中或已处于高优先级队列：不重复入队。
    if (_inFlight.contains(src) || _pendingUrgent.contains(src)) return src;
    // 若该串正躺在低优先级预热队列里，立即提升到可见队列优先翻译。
    _pendingPrecache.remove(src);
    if (width == UiTextWidth.wide) {
      // 若同串已在主可见队列（如同时作为标题/按钮），仅刷新其最新位置，绝不降级。
      if (_pending.contains(src)) {
        enqueueRecencyBounded(_pending, src, maxSize: _maxPendingPrimary);
        return src;
      }
      final res = enqueueRecencyBounded(
        _pendingSecondary,
        src,
        maxSize: _maxPendingSecondary,
      );
      for (final evicted in res.evicted) {
        _cleanPendingWidthIfUnused(evicted);
      }
      _pendingWidth[src] = width;
      if (res.added) _scheduleFlush();
      return src;
    }
    // 主可见队列（tight / normal）：若之前在次可见队列则提升至主队列。
    _pendingSecondary.remove(src);
    final res = enqueueRecencyBounded(
      _pending,
      src,
      maxSize: _maxPendingPrimary,
    );
    for (final evicted in res.evicted) {
      _cleanPendingWidthIfUnused(evicted);
    }
    _pendingWidth[src] = width;
    if (res.added) _scheduleFlush();
    return src;
  }

  /// 与 [_tx] 相同，但把这条排进**高优先级队列**（[txUrgent] 的实例实现）。
  ///
  /// 唯一用途：App 启动时立刻弹出的「发现新版本」弹窗。主界面会在同一帧里把
  /// 几十条文案塞进普通队列，如果弹窗正文也走普通队列，用户就得对着未翻译的
  /// 更新说明干等。走这里可以整批插队，先把弹窗翻完。
  ///
  /// 命中缓存/术语表时与 [_tx] 完全一致（不发请求）。
  String _txUrgent(String src) {
    if (!enabled || src.isEmpty) return src;
    if (src == currentLanguage.code) return src;
    if (isSourceLanguage) return src;
    if (looksLikeNativeScript(src, currentLanguage.nativeScript)) return src;
    // 目标语言用拉丁字母书写（tâi-gí 白话字）时，原文里连一个汉字都没有，
    // 说明它本来就是译文或纯拉丁内容：再送一遍模型只会得到「A ê A」
    // 这种自我循环（3.8.13）。
    if (currentLanguage.latinOnly && !_hanRe.hasMatch(src)) return src;
    final pinned = _pinnedTranslations[src]?[currentLanguage.code];
    if (pinned != null) return pinned;
    if (unifiedTermsEnabled) {
      final unified = _lookupUnifiedOrShavian(src, currentLanguage.code);
      if (unified != null) return unified;
    }
    final ipHit = _tryResolveIpLocationSync(
      src,
      cachedOnly: false,
      urgent: true,
    );
    if (ipHit != null) return ipHit;
    // 与 [_tx] 同一顺序：术语表在缓存之前（理由见 _tx 里的注释）。
    final glossary = _glossaryTranslate(src, currentLanguage.code, UiTextWidth.wide);
    if (glossary != null) return glossary;
    if (currentLanguage.code == 'vi') {
      final offline = vietnameseUiTranslation(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'mn-Mong') {
      final offline = mongolianUiTranslation(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'ug-Latn') {
      final offline = UyghurUeyToUlyConverter.lookupOfflineUi(src);
      if (offline != null) return offline;
    }
    if (currentLanguage.code == 'en-Shaw' && ShavianConverter.isLoaded) {
      final pinnedEn = _pinnedTranslations[src]?['en'];
      if (pinnedEn != null) return ShavianConverter.convertUiText(pinnedEn);
    }
    final hit = _cache[src];
    if (hit != null) return hit;
    // 已在翻译中：不重复入队。
    if (_inFlight.contains(src)) return src;
    // 未翻译：先显示原文，但排进优先队列；同时把它从普通/次级/预热队列里摘掉，
    // 避免同一串文字被多个队列各翻一次。
    _pending.remove(src);
    _pendingSecondary.remove(src);
    _pendingPrecache.remove(src);
    _pendingWidth[src] = UiTextWidth.wide;
    if (_pendingUrgent.add(src)) _scheduleFlush();
    return src;
  }

  /// 人工固定的译名。结构：原文 → { 目标语言代码 → 固定译文 }。
  ///
  /// 有些界面词条的译法是有明确口径的，交给模型自由发挥会出现语气/长度都不对的
  /// 结果（例：「关注的人」在日语里官方口径就是「フォロー中」，模型可能给出
  /// 「フォローしている人」这类又长又不地道的说法）。钉住之后：
  /// 命中即直接返回，不走缓存、不发请求，也不会被模型结果覆盖。
  ///
  /// 游戏专有名词（原神/星铁/绝区零等七款）不在这里钉——它们走 [kGlossaryNames]
  /// 术语表 + 全称/简称规则（见 [_glossaryTranslate]），机制不与任何一条原文锁死。
  static const Map<String, Map<String, String>> _pinnedTranslations = {
    '主页': {
      'ja': 'ホーム',
      'ko': '홈',
      'en': 'Home',
      'zh-TW': '主頁',
      'zh-Hant': '主頁',
      'fr': 'Accueil',
      'de': 'Start',
      'es': 'Inicio',
      'ru': 'Главная',
      'th': 'หน้าหลัก',
      'id': 'Beranda',
    },
    '动态': {
      'ja': 'フィード',
      'ko': '피드',
      'en': 'Feed',
      'zh-TW': '動態',
      'zh-Hant': '動態',
      'fr': 'Fil',
      'de': 'Feed',
      'es': 'Feed',
      'ru': 'Лента',
      'th': 'ฟีด',
      'id': 'Feed',
    },
    '投稿': {
      'ja': '投稿',
      'ko': '업로드',
      'en': 'Uploads',
      'zh-TW': '投稿',
      'zh-Hant': '投稿',
      'fr': 'Vidéos',
      'de': 'Uploads',
      'es': 'Subidas',
      'ru': 'Загрузки',
      'th': 'อัปโหลด',
      'id': 'Unggahan',
    },
    '关注的人': {'ja': 'フォロー中', 'ko': '팔로잉', 'en': 'Following'},
    // ---- 平行词条组：缓存 / 下载 ----
    //
    // 用户明确要求：「缓存视频 / 缓存音频」这类**成组词条必须构词一致**。
    // 中文是「动词 + 名词」的并列结构，译文也必须是同一构词模式：
    //   要么全部「名词 + 缓存」（キャッシュ動画 / キャッシュ音響）
    //   要么全部「名词 + を + サ変動詞」（動画をキャッシュ / 音響をキャッシュ）
    // 之前模型给出「動画をキャッシュ」（动宾）+「キャッシュ音響」（名词复合），
    // 两种构词混用，读起来不是一套。这里统一成**名词复合**（短、适合标签位）。
    //
    // 同理「下载视频/下载音频」「缓存失败/下载失败」也一并钉住，
    // 否则模型会各自发挥出不一致的形态。
    //
    // **每种目标语言都要钉**：只钉日语的话，切到韩语/英语时又会各译一套，
    // 成组词条照样对不齐。这里按语言逐个给出同一构词模式：
    //   日：名词+キャッシュ / 名词+ダウンロード（名词复合）
    //   韩：캐시+名词 / 다운로드+名词（同为名词复合）
    //   英：Cached + 名词 / Download + 名词
    '缓存视频': {
      'ja': 'キャッシュ動画',
      'ko': '캐시 동영상',
      'en': 'Cached Videos',
    },
    '缓存音频': {
      'ja': 'キャッシュ音響',
      'ko': '캐시 음성',
      'en': 'Cached Audio',
    },
    '下载视频': {
      'ja': 'ダウンロード動画',
      'ko': '동영상 다운로드',
      'en': 'Downloaded Videos',
    },
    '下载音频': {
      'ja': 'ダウンロード音声',
      'ko': '음성 다운로드',
      'en': 'Downloaded Audio',
    },
    '缓存': {'ja': 'キャッシュ', 'ko': '캐시', 'en': 'Cache'},
    '下载': {'ja': 'ダウンロード', 'ko': '다운로드', 'en': 'Download'},
    '正在缓存': {'ja': 'キャッシュ中', 'ko': '캐시 중', 'en': 'Caching'},
    '正在下载': {'ja': 'ダウンロード中', 'ko': '다운로드 중', 'en': 'Downloading'},
    '缓存失败': {'ja': 'キャッシュ失敗', 'ko': '캐시 실패', 'en': 'Caching Failed'},
    '下载失败': {'ja': 'ダウンロード失敗', 'ko': '다운로드 실패', 'en': 'Download Failed'},
    '缓存完成': {'ja': 'キャッシュ完了', 'ko': '캐시 완료', 'en': 'Caching Complete'},
    '下载完成': {'ja': 'ダウンロード完了', 'ko': '다운로드 완료', 'en': 'Download Complete'},
    '重新缓存': {'ja': '再キャッシュ', 'ko': '다시 캐시', 'en': 'Re-cache'},
    '重新下载': {'ja': '再ダウンロード', 'ko': '다시 다운로드', 'en': 'Re-download'},
    '还没有缓存音频': {
      'ja': 'キャッシュした音響はまだありません',
      'ko': '캐시한 음성이 없습니다',
      'en': 'No cached audio yet',
    },
    '还没有下载过音频': {
      'ja': 'ダウンロードした音声はまだありません',
      'ko': '다운로드한 음성이 없습니다',
      'en': 'No downloaded audio yet',
    },
    '还没有下载过视频': {
      'ja': 'ダウンロードした動画はまだありません',
      'ko': '다운로드한 동영상이 없습니다',
      'en': 'No downloaded videos yet',
    },
    '全部视频': {'ja': 'すべての動画', 'ko': '모든 동영상', 'en': 'All Videos'},
    '文件夹': {'ja': 'フォルダ', 'ko': '폴더', 'en': 'Folder'},
    '分离流': {'ja': '分離ストリーム', 'ko': '분리 스트림', 'en': 'Split Stream'},
    '本地文件已删除': {
      'ja': 'ローカルファイルが削除されました',
      'ko': '로컬 파일이 삭제되었습니다',
      'en': 'Local file deleted',
    },
    '{0}分钟': {'ja': '{0}分', 'ko': '{0}분', 'en': '{0} min'},
    '{0}小时': {'ja': '{0}時間', 'ko': '{0}시간', 'en': '{0} hr'},
    '{0}小时{1}分钟': {
      'ja': '{0}時間{1}分',
      'ko': '{0}시간 {1}분',
      'en': '{0} hr {1} min',
    },
    '60分钟': {'ja': '60分', 'ko': '60분', 'en': '60 min'},
  };

  /// 已启用的词表数量。
  ///
  /// 不能拿 `kGlossaryManifest.length - disabled.length` 直接相减：禁用集合里可能
  /// 残留没有开关的 id（3.6.4「默认关闭」迁移写过 `game` 前缀），会把它们错算成
  /// 「被关掉的词表」，于是 15 个全开也显示 14/15。这里只数真正有开关的词表。
  static int enabledGlossaryTableCount() {
    final disabled = Pref.glossaryDisabledTables;
    var n = 0;
    for (final id in kGlossaryManifest.keys) {
      if (!disabled.contains(id)) n++;
    }
    return n;
  }

  static bool get glossaryReady => GlossaryMatcher.isReady;

  /// 预热术语表索引：把多候选索引的构建从首帧挪到启动后台。
  ///
  /// **不要在这里解析 `to`。** 只读 Pref 并包在 try 里，预热完成再节流刷新界面，
  /// 让首帧已渲染的词条立刻按术语表覆盖。
  static void warmGlossary() {
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      try {
        if (!Pref.uiTranslateEnabled) return;
        _warmNow();
        if (Get.isRegistered<UiTranslateService>()) {
          to._bumpRevisionSoon();
        }
      } catch (_) {
        // 预热失败不影响任何功能，直接放弃
      }
    });
  }

  /// 立即构建索引（构建结果是静态缓存的）。
  static void _warmNow() {
    GlossaryMatcher.ensureBuilt();
  }

  @visibleForTesting
  static void warmGlossaryForTest() => _warmNow();

  /// 异步翻译（界面 flush / 字幕 / 弹幕 / 搜索）在发请求前调用：确保术语表索引已就绪。
  ///
  /// 若索引是本次才构建的，递增修订号让已渲染的界面与弹幕重新按术语表取词。
  static bool ensureGlossaryReady() {
    if (GlossaryMatcher.isReady) return false;
    GlossaryMatcher.ensureBuilt();
    if (Get.isRegistered<UiTranslateService>()) {
      to._bumpRevisionSoon();
    }
    return true;
  }

  /// 用户改了某一类术语集的开关后调用：立即按新状态重建索引并刷新界面。
  static void rebuildGlossaryIndex() {
    GlossaryMatcher.rebuild();
    if (Get.isRegistered<UiTranslateService>()) {
      to.revision.value++;
    }
  }

  /// 术语表整串查找：委托给 [GlossaryMatcher.translateExact]，并对命中结果做
  /// 目标语言标点规范化（消除英文/韩文词条中的全角标点与弯引号）。
  static String? _glossaryTranslate(
    String src,
    String langCode,
    UiTextWidth width, {
    Set<String> activeGames = const {},
  }) {
    final hit = GlossaryMatcher.translateExact(
      src,
      langCode,
      width,
      activeGames: activeGames,
    );
    if (hit == null) return null;
    return normalizePunctuation(hit, langCode);
  }

  /// 批量翻译前的术语提示词注入：委托给 [GlossaryMatcher.promptHints]。
  static String _glossaryPromptHints(
    List<String> sources,
    String langCode, {
    UiTextWidth width = UiTextWidth.normal,
    Map<String, UiTextWidth>? widths,
    List<String> contextLines = const [],
    String? contextHint,
    bool sharedBatchContext = false,
  }) => GlossaryMatcher.promptHints(
    sources,
    langCode,
    width: width,
    widths: widths,
    contextLines: contextLines,
    contextHint: contextHint,
    sharedBatchContext: sharedBatchContext,
  );

  @visibleForTesting
  static String? glossaryTranslationForTest(
    String source,
    String languageCode, {
    UiTextWidth width = UiTextWidth.normal,
    Set<String> activeGames = const {},
  }) => _glossaryTranslate(source, languageCode, width, activeGames: activeGames);

  @visibleForTesting
  static String glossaryPromptHintsForTest(
    List<String> sources,
    String languageCode, {
    UiTextWidth width = UiTextWidth.normal,
    Map<String, UiTextWidth>? widths,
    List<String> contextLines = const [],
    String? contextHint,
    bool sharedBatchContext = false,
  }) => _glossaryPromptHints(
    sources,
    languageCode,
    width: width,
    widths: widths,
    contextLines: contextLines,
    contextHint: contextHint,
    sharedBatchContext: sharedBatchContext,
  );

  /// 与 [tx] 同源，但**等译文真正到齐再返回**。
  ///
  /// toast / 弹窗这类只渲染一次、之后不会重建的地方必须用它：`tx` 是同步读缓存的，
  /// 显示那一刻缓存里还没有译文，用户看到的就永远是原文（网络错误提示、图片翻译
  /// 报错都栽在这里）。翻译关闭、原文就是目标语言、没有可翻内容时原样返回。
  Future<String> txAsync(String src) async {
    ensureGlossaryReady();
    if (enabled && !isSourceLanguage) {
      final ipAsync = await _tryResolveIpLocationAsync(src);
      if (ipAsync != null) return ipAsync;
    }
    final now = _tx(src);
    if (now != src) return now;
    if (!enabled || !_hasTranslatableText(src)) return src;
    if (unifiedTermsEnabled) {
      final unified = _lookupUnifiedOrShavian(src, currentLanguage.code);
      if (unified != null) return unified;
    }
    // 与 _flush 同理：结果归属**发起时**的语言，不归属当前语言。
    final reqLang = currentLanguage.code;
    try {
      final res = await _translateChunk([src]);
      final value = res.isNotEmpty ? res.first.trim() : '';
      if (value.isNotEmpty && value != src) {
        _putCache(reqLang, src, value);
        if (reqLang == currentLanguage.code) _bumpRevisionSoon();
        _schedulePersist();
        return value;
      }
    } catch (_) {}
    return src;
  }

  void _scheduleFlush() {
    // 关闭状态：清空待翻队列，绝不发起请求（保护用户的 API 额度/token）
    if (!enabled) {
      _pending.clear();
      _pendingSecondary.clear();
      _pendingUrgent.clear();
      _pendingPrecache.clear();
      _pendingWidth.clear();
      return;
    }
    // 优先队列不攒批、不防抖：用户正对着更新弹窗等译文，越早发越好。
    if (_pendingUrgent.isNotEmpty) {
      _debounce?.cancel();
      _pumpWorkers();
      return;
    }
    // 可见队列攒满一批立即开翻，避免滚动/切语言时干等防抖窗口。
    if (_pending.length >= _effectiveBatchSize ||
        _pendingSecondary.length >= _effectiveBatchSize) {
      _debounce?.cancel();
      _pumpWorkers();
      return;
    }
    // 已有待触发的定时器就不再重置，防止连续入队把调度无限推迟
    if (_debounce?.isActive ?? false) return;
    _debounce = Timer(_debounceWindow, _pumpWorkers);
  }

  /// 为处于退避冷却中的词条安排单一唤醒定时器（无轮询）。
  void _scheduleRetryWakeup() {
    final delay = _retryTracker.delayUntilNextRetry();
    if (delay == null) return;
    _retryWakeTimer?.cancel();
    _retryWakeTimer = Timer(delay, () {
      if (!enabled || isSourceLanguage) return;
      final ready = _retryTracker.takeReadyForRetry();
      var queued = false;
      for (final s in ready) {
        if (_cache.containsKey(s)) {
          _retryTracker.markSucceeded(s);
          continue;
        }
        if (_inFlight.contains(s) ||
            _pendingUrgent.contains(s) ||
            _pendingSecondary.contains(s) ||
            _pendingPrecache.contains(s)) {
          continue;
        }
        final res = enqueueRecencyBounded(
          _pending,
          s,
          maxSize: _maxPendingPrimary,
        );
        for (final evicted in res.evicted) {
          _cleanPendingWidthIfUnused(evicted);
        }
        if (res.added) queued = true;
      }
      if (queued) _scheduleFlush();
      // 若仍有冷却未到的条目，继续排下一次精准唤醒。
      if (_retryTracker.delayUntilNextRetry() != null) {
        _scheduleRetryWakeup();
      }
    });
  }

  /// 连续流水线 worker 池：每个空闲 worker 立刻拉取当前最高优先级的下一批任务，
  /// 不再使用 20 条 `Future.wait` 整窗屏障，单条慢请求绝不会拖停其余并发路。
  void _pumpWorkers() {
    if (!enabled) {
      _pending.clear();
      _pendingSecondary.clear();
      _pendingUrgent.clear();
      _pendingPrecache.clear();
      _pendingWidth.clear();
      return;
    }
    if (!_hasAnyPending) return;
    ensureGlossaryReady();
    final hasVisibleWork =
        _pendingUrgent.isNotEmpty ||
        _pending.isNotEmpty ||
        _pendingSecondary.isNotEmpty;
    final int desiredWorkers;
    if (hasVisibleWork) {
      final totalItems =
          _pendingUrgent.length + _pending.length + _pendingSecondary.length;
      final batchSz = _effectiveBatchSize;
      desiredWorkers = ((totalItems + batchSz - 1) ~/ batchSz).clamp(
        1,
        _maxConcurrent,
      );
    } else {
      final batchSz = _effectivePrecacheBatchSize;
      desiredWorkers = ((_pendingPrecache.length + batchSz - 1) ~/ batchSz)
          .clamp(1, _maxPrecacheConcurrent);
    }
    while (_activeWorkers < desiredWorkers) {
      _activeWorkers++;
      unawaited(_runWorker(_flushSeq));
    }
  }

  Future<void> _runWorker(int seq) async {
    try {
      while (true) {
        if (!enabled || seq != _flushSeq) break;
        final pickedTier = nextDispatchTier(
          urgentNotEmpty: _pendingUrgent.isNotEmpty,
          primaryVisibleNotEmpty: _pending.isNotEmpty,
          secondaryVisibleNotEmpty: _pendingSecondary.isNotEmpty,
          precacheNotEmpty: _pendingPrecache.isNotEmpty,
          lastTookUrgent: _lastFlushTookUrgent,
        );
        if (pickedTier == null) break;
        // 预热任务最多占 _maxPrecacheConcurrent 路，多余 worker 立刻退让给滚动可见请求。
        if (pickedTier == TranslationDispatchTier.precache &&
            _activeWorkers > _maxPrecacheConcurrent) {
          break;
        }
        if (pickedTier == TranslationDispatchTier.urgent ||
            pickedTier == TranslationDispatchTier.primaryVisible) {
          _lastFlushTookUrgent = pickedTier == TranslationDispatchTier.urgent;
        }
        final List<String> batch = switch (pickedTier) {
          TranslationDispatchTier.urgent => takeQueueWindow(
            _pendingUrgent,
            _effectiveBatchSize,
          ),
          TranslationDispatchTier.primaryVisible => takeLatestQueueWindow(
            _pending,
            _effectiveBatchSize,
          ),
          TranslationDispatchTier.secondaryVisible => takeLatestQueueWindow(
            _pendingSecondary,
            _effectiveBatchSize,
          ),
          TranslationDispatchTier.precache => takeQueueWindow(
            _pendingPrecache,
            _effectivePrecacheBatchSize,
          ),
        };
        if (batch.isEmpty) continue;

        final chunkWidths = <String, UiTextWidth>{
          for (final s in batch) s: _pendingWidth[s] ?? UiTextWidth.normal,
        };
        for (final s in batch) {
          _cleanPendingWidthIfUnused(s);
        }

        final uncached = batch
            .where((s) => !_cache.containsKey(s) && !_inFlight.contains(s))
            .toSet()
            .toList(growable: false);
        if (uncached.isEmpty) continue;

        final reqLang = currentLanguage.code;
        final cancelToken = CancelToken();
        _inFlight.addAll(uncached);
        _activeCancelTokens.add(cancelToken);
        final receiveTimeout = _activeReceiveTimeout;
        final chunkWatchdog = receiveTimeout + const Duration(seconds: 5);
        try {
          final translated = await _translateChunk(
            uncached,
            widths: {
              for (final s in uncached) s: chunkWidths[s] ?? UiTextWidth.normal,
            },
            receiveTimeout: receiveTimeout,
            cancelToken: cancelToken,
          ).timeout(chunkWatchdog);
          if (seq != _flushSeq || cancelToken.isCancelled) return;
          var changed = false;
          for (var j = 0; j < uncached.length && j < translated.length; j++) {
            final value = translated[j].trim();
            if (value.isNotEmpty && value != uncached[j]) {
              _putCache(reqLang, uncached[j], value);
              _retryTracker.markSucceeded(uncached[j]);
              changed = true;
            } else if (value.isEmpty && _hasTranslatableText(uncached[j])) {
              _retryTracker.recordFailure(uncached[j]);
              _scheduleRetryWakeup();
            }
          }
          if (translated.length != uncached.length) {
            _mismatchCount++;
            logger.w(
              '译文条数与请求条数不一致',
              error: 'asked=${uncached.length} got=${translated.length}',
            );
            for (var j = translated.length; j < uncached.length; j++) {
              _retryTracker.recordFailure(uncached[j]);
            }
            _scheduleRetryWakeup();
          }
          if (changed) {
            if (reqLang == currentLanguage.code) _bumpRevisionSoon();
            _schedulePersist();
            lastError.value = null;
          }
        } catch (e, st) {
          final isWatchdogTimeout = e is TimeoutException;
          if (isWatchdogTimeout && !cancelToken.isCancelled) {
            cancelToken.cancel('chunk timeout');
          }
          if (seq != _flushSeq ||
              (cancelToken.isCancelled && !isWatchdogTimeout)) {
            return;
          }
          lastError.value = e.toString();
          logger.w('翻译批次失败', error: e, stackTrace: st);
          for (final s in uncached) {
            _retryTracker.recordFailure(s);
          }
          _scheduleRetryWakeup();
        } finally {
          _activeCancelTokens.remove(cancelToken);
          if (seq == _flushSeq) {
            _inFlight.removeAll(uncached);
          }
        }
      }
    } finally {
      if (seq == _flushSeq && _activeWorkers > 0) {
        _activeWorkers--;
      }
      if (seq == _flushSeq && enabled && _hasAnyPending && _activeWorkers == 0) {
        _scheduleFlush();
      }
    }
  }

  /// 节流写盘（带脏标记）：合并高频写入，避免主线程频繁全表 jsonEncode。
  void _schedulePersist() {
    _cacheDirty = true;
    _persistTimer?.cancel();
    _persistTimer = Timer(_persistDebounce, _persistIfDirty);
  }

  /// 反向（搜索词）缓存的节流写盘（带脏标记），与正缓存各自一个 timer，互不推迟。
  void _schedulePersistQuery() {
    _queryCacheDirty = true;
    _persistQueryTimer?.cancel();
    _persistQueryTimer = Timer(_persistDebounce, _persistQueryIfDirty);
  }

  void _persistIfDirty() {
    _persistTimer?.cancel();
    _persistTimer = null;
    if (!_cacheDirty) return;
    _cacheDirty = false;
    _persist();
  }

  void _persistQueryIfDirty() {
    _persistQueryTimer?.cancel();
    _persistQueryTimer = null;
    if (!_queryCacheDirty) return;
    _queryCacheDirty = false;
    _persistQuery();
  }

  /// 在切后台或服务关闭前强制落盘（仅当存在未保存改动时才编码写入）。
  void flushPersistIfDirty() {
    _persistIfDirty();
    _persistQueryIfDirty();
  }

  late final PeriodicEventCoalescer _revisionCoalescer = PeriodicEventCoalescer(
    interval: _revisionThrottleWindow,
    onFire: () => revision.value++,
  );

  /// 真节流刷新：译文高频到达时不再重置定时器，固定每 250ms 稳定刷新一次 UI。
  void _bumpRevisionSoon() {
    _revisionCoalescer.trigger();
  }

  /// 翻译使用独立的接口地址 / 密钥 / 模型（与视频总结完全分离，各配各的）。
  ///
  /// 具体走哪一套由 [Pref.uiTranslateProvider] 决定：
  /// * **内置（默认）** → B 站官方免费接口的固定配置，**不需要密钥**；
  /// * **自备** → 用户填的 url / key / model。
  ///
  /// 两个引擎**共用同一份目标语言清单**，差异只在质量提示上。
  static bool get usingBuiltinTranslate =>
      Pref.uiTranslateProvider == TranslateProvider.builtin;

  static String get translateApiUrl => usingBuiltinTranslate
      ? BuiltinTranslate.apiUrl
      : Pref.uiTranslateApiUrl;
  static String get translateApiKey => usingBuiltinTranslate
      ? BuiltinTranslate.apiKey
      : Pref.uiTranslateApiKey;
  static String get translateModel {
    if (!usingBuiltinTranslate) return Pref.uiTranslateModel;
    if (Get.isRegistered<UiTranslateService>()) {
      return to._resolveBuiltinModel();
    }
    return Pref.uiTranslateBuiltinModel.fixedModelId ??
        BuiltinTranslate.defaultFallbackModel;
  }

  /// 纯读取当前应使用的内置模型（不在 build 期间写 Rx，避免重建异常）。
  String _resolveBuiltinModel() =>
      _builtinBreaker.resolveModel(Pref.uiTranslateBuiltinModel);

  /// 按任务类型选择内置模型：
  /// - 手动锁定档位（2B / 9B / 35B）严格尊重用户选择；
  /// - `auto` 模式下实时界面/信息流/快车道字幕与弹幕翻译直接固定使用实测最快的 `Index-Translate-2B`，
  ///   避免静默升档到 `35B-A3B` 拖慢首屏与开播；
  /// - 后台预翻译字幕 / 图片 / 搜索词等任务继续走熔断器优选（探测健康时用 35B/9B，故障回落 2B）。
  String _resolveBuiltinModelForTask({required bool isUiLive}) {
    if (!usingBuiltinTranslate) return Pref.uiTranslateModel;
    final fixed = Pref.uiTranslateBuiltinModel.fixedModelId;
    if (fixed != null) return fixed;
    if (isUiLive) return BuiltinTranslate.model2b;
    return _resolveBuiltinModel();
  }

  void _syncActiveBuiltinModel() {
    final resolved = _resolveBuiltinModel();
    if (activeBuiltinModel.value != resolved) {
      activeBuiltinModel.value = resolved;
    }
  }

  void _recordBuiltinSuccess(String modelId) {
    _builtinBreaker.recordSuccess(modelId);
    _syncActiveBuiltinModel();
  }

  ({bool demoted, String activeModel}) _recordBuiltinFailure(String modelId) {
    final res = _builtinBreaker.recordFailure(modelId);
    _syncActiveBuiltinModel();
    return res;
  }

  /// 设置页切换内置模型档位时调用：复位熔断状态，自动档触发一次非阻塞探活。
  void onBuiltinModelPreferenceChanged() {
    _builtinBreaker.reset();
    _syncActiveBuiltinModel();
    if (enabled &&
        usingBuiltinTranslate &&
        Pref.uiTranslateBuiltinModel == BuiltinTranslateModel.auto) {
      unawaited(_maybeProbePreferredBuiltinModel(force: true));
    }
  }

  Future<void> _maybeProbePreferredBuiltinModel({bool force = false}) async {
    if (!enabled || !usingBuiltinTranslate) return;
    if (Pref.uiTranslateBuiltinModel != BuiltinTranslateModel.auto) return;
    await _builtinBreaker.probePreferredModel(
      _pingBuiltinModel,
      timeout: const Duration(seconds: 4),
      force: force,
    );
    _syncActiveBuiltinModel();
  }

  /// 内置引擎在微批 JSON 路径下按 6（可见）/ 8（预热）条聚合；自备引擎按 [_batchSize] 批量。
  static const int _builtinUiBatchSize = 6;
  static const int _builtinPrecacheBatchSize = 8;

  int get _effectiveBatchSize =>
      usingBuiltinTranslate ? _builtinUiBatchSize : _batchSize;

  int get _effectivePrecacheBatchSize =>
      usingBuiltinTranslate ? _builtinPrecacheBatchSize : _batchSize;


  /// 内置官方模型的**逐条**翻译。
  ///
  /// 提示词刻意贴着官方文档给的模板写：单条、点明目标语言、要求直接输出译文。
  /// 不做 JSON 数组解析（只需要模型吐一段纯文本），出错面积因此小得多 —— 这是
  /// 「求稳」的取舍。字形归一化仍保留：简体/繁體目标由客户端兜底纠正。
  /// 是否含有「值得翻译」的字符（拉丁字母 / 假名 / 汉字 / 谚文 / 泰文等）。
  ///
  /// 纯空白、**纯标点、纯数字、纯表情**都不含可译内容。这一条比「非空」严格得多，
  /// 而它是必须的：评论正文是按「表情 / 话题 / @ / 链接」切段后**逐段**翻译的
  /// （见 `reply_item_grpc.dart` 的 `addPlainTextSpan`），相邻表情之间会切出
  /// 空白或纯符号的小段。把这些段发给模型，它不会返回译文，而是回一句
  /// 「（ユーザーからのメッセージが空であるため、翻訳できません。）」——
  /// 那句话非空，于是被当成译文插在评论中间（截图里每个表情后面各跟一句、
  /// 一条评论里出现四五次，就是这么来的）。
  static final _translatableRegExp = RegExp(
    r'[A-Za-z\u00c0-\u024f' // 拉丁（含带音标字母）
    r'\u0370-\u03ff' // 希腊
    r'\u0400-\u04ff' // 西里尔
    r'\u0590-\u05ff' // 希伯来
    r'\u0600-\u06ff' // 阿拉伯
    r'\u0900-\u097f' // 天城文
    r'\u0e00-\u0e7f' // 泰文
    r'\u3040-\u30ff' // 平假名 / 片假名
    r'\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff' // 汉字（含扩展 A / 兼容）
    r'\uac00-\ud7af]', // 谚文
  );

  static bool _hasTranslatableText(String s) =>
      _translatableRegExp.hasMatch(s);

  /// 模型自己的「说明句」而非译文。实测形态（可能被括号包住）：
  /// 「（ユーザーからのメッセージが空であるため、翻訳できません。）」
  ///
  /// **故意不去匹配「翻译」二字本身** —— 正常评论完全可能就在讲翻译，那样会误伤。
  static final _metaNoteRegExp = RegExp(
    r'[（(][^（()）]{0,80}?'
    r'(?:翻訳できません|翻訳することができません|无法翻译|無法翻譯|不能翻译|翻译不了'
    r'|メッセージが空|消息为空|内容为空|文本为空|入力が空|内容が空)'
    r'[^（()）]{0,80}?[）)]'
    r'|翻訳できません|翻訳することができません|无法翻译|無法翻譯|不能翻译|翻译不了',
  );

  /// 把模型输出里的**元信息句剥掉**，而不是整条丢弃。
  ///
  /// 实测这些说明会插在**正常译文中间**、且同一段里出现多次；整条丢弃会把好译文
  /// 也一起丢掉（用户看到的会是原文），所以逐个删除。删完若什么都不剩，调用方
  /// 才退回原文。
  static String _stripMetaNotes(String s) => s.replaceAll(_metaNoteRegExp, '');

  /// 日语下界面标签的固定短译。
  ///
  /// 只在「整条内容本身就是一个独立标签 / 按钮文字」时套用；同一个词出现在
  /// 句子或正文里（整条不只有这个词）仍按正常翻译走。这个适用条件写进提示词
  /// 让模型判断，而不是在客户端按字符串相等改写译文 —— 后者会误伤
  /// 「这句话里提到了已关注」这类正常内容。
  ///
  /// 只给日语配：中文「已关注」直译成「フォローしました」在标签里过长，
  /// 首页视频卡片下方会把紧邻的 UP 名挤掉。
  String get _japaneseLabelRule {
    if (currentLanguage.code != 'ja') return '';
    return '**日语界面标签固定短译**：'
        '如果某一条内容整体就是一个独立的界面标签或按钮文字'
        '（整条只有该词本身、不含其他成分），必须使用下面的固定短译，'
        '不得使用更长的说法：「已关注」必须译为「フォロー中」，'
        '不要译成「フォローしました」；'
        '「关注」必须译为「フォローする」，不要译成「フォロー」。'
        '如果这些词是作为句子或正文的一部分出现（整条不只有这个词），'
        '则按正常翻译处理，不要套用上面的固定短译。';
  }

  /// 探测内置官方模型（Index-Translate）是否可用。
  ///
  /// 走一次最小的真实翻译请求：拿到任意一段非空输出就算通。
  /// 先探测当前活跃模型（10s）；若失败且不是兜底 `2B`，再探测 `2B`（10s）——
  /// 只要 `2B` 可用即视为官方服务在线并同步熔断高档模型，避免 `35B` 过载时
  /// 误报「全站不可用」。
  static Future<bool> pingBuiltin() async {
    final primary = Get.isRegistered<UiTranslateService>()
        ? to._resolveBuiltinModel()
        : (Pref.uiTranslateBuiltinModel.fixedModelId ??
              BuiltinTranslate.defaultFallbackModel);
    final okPrimary = await _pingBuiltinModel(
      primary,
      const Duration(seconds: 10),
    );
    if (okPrimary) {
      if (Get.isRegistered<UiTranslateService>()) {
        to._recordBuiltinSuccess(primary);
      }
      return true;
    }
    if (primary == BuiltinTranslate.defaultFallbackModel) {
      return false;
    }
    final okFallback = await _pingBuiltinModel(
      BuiltinTranslate.defaultFallbackModel,
      const Duration(seconds: 10),
    );
    if (okFallback && Get.isRegistered<UiTranslateService>()) {
      final service = to;
      for (var i = 0; i < BuiltinModelCircuitBreaker.defaultFailureThreshold; i++) {
        service._recordBuiltinFailure(primary);
      }
      service._recordBuiltinSuccess(BuiltinTranslate.defaultFallbackModel);
    }
    return okFallback;
  }

  static Future<bool> _pingBuiltinModel(
    String modelId,
    Duration timeout,
  ) async {
    final cancelToken = CancelToken();
    try {
      return await _pingBuiltinOnce(modelId, timeout, cancelToken).timeout(
        timeout,
        onTimeout: () {
          cancelToken.cancel('ping timeout');
          return false;
        },
      );
    } catch (_) {
      cancelToken.cancel('ping failed');
      return false;
    }
  }

  static Future<bool> _pingBuiltinOnce(
    String modelId,
    Duration timeout,
    CancelToken cancelToken,
  ) async {
    final buf = StringBuffer();
    await for (final chunk in AiChatService.streamChat(
      messages: const [
        {
          'role': 'system',
          'content': '请把 user 消息翻译为日语。只输出译文本身。',
        },
        {'role': 'user', 'content': '这是一个用于检测翻译服务响应速度的测试句子。'},
      ],
      model: modelId,
      apiUrl: BuiltinTranslate.apiUrl,
      apiKey: BuiltinTranslate.apiKey,
      extraBody: const <String, dynamic>{'enable_thinking': false},
      receiveTimeout: timeout,
      cancelToken: cancelToken,
    )) {
      buf.write(chunk);
    }
    return buf.toString().trim().isNotEmpty;
  }

  /// Collects a streamed LLM response while aborting immediately when the
  /// output exceeds [maxChars] or enters a glued/periodic repetition loop.
  @visibleForTesting
  static Future<String> collectGuardedStream(
    Stream<String> chunks, {
    required int maxChars,
    void Function()? onAbort,
  }) async {
    final buf = StringBuffer();
    var nextCheckAt = 160;
    var aborted = false;
    try {
      await for (final chunk in chunks) {
        buf.write(chunk);
        final len = buf.length;
        if (len > maxChars) {
          aborted = true;
          onAbort?.call();
          throw const FormatException('Translation stream degenerated');
        }
        if (len >= nextCheckAt) {
          final current = buf.toString();
          final tail = current.length > 600
              ? current.substring(current.length - 600)
              : current;
          if (SubtitleTextQuality.hasRepetitionLoop(tail)) {
            aborted = true;
            onAbort?.call();
            throw const FormatException('Translation stream degenerated');
          }
          nextCheckAt = len + 128;
        }
      }
    } catch (_) {
      if (aborted) {
        throw const FormatException('Translation stream degenerated');
      }
      rethrow;
    }
    return buf.toString();
  }

  Future<String> _streamChatGuarded({
    required List<Map<String, String>> messages,
    required String model,
    required int maxChars,
    Map<String, dynamic>? extraBody,
    Duration? receiveTimeout,
    SubtitleTranslationProxy? subtitleProxy,
    CancelToken? cancelToken,
    AiStreamPool pool = AiStreamPool.interactive,
  }) async {
    final localCancel = CancelToken();
    if (cancelToken != null) {
      if (cancelToken.isCancelled) {
        localCancel.cancel(cancelToken.cancelError?.error ?? 'cancelled');
      } else {
        unawaited(
          cancelToken.whenCancel.then((err) {
            if (!localCancel.isCancelled) {
              localCancel.cancel(err.error ?? 'cancelled');
            }
          }),
        );
      }
    }
    try {
      return await collectGuardedStream(
        AiChatService.streamChat(
          messages: messages,
          model: model,
          apiUrl: translateApiUrl,
          apiKey: translateApiKey,
          extraBody: extraBody,
          receiveTimeout: receiveTimeout,
          subtitleProxy: subtitleProxy,
          cancelToken: localCancel,
          pool: pool,
        ),
        maxChars: maxChars,
        onAbort: () {
          if (!localCancel.isCancelled) {
            localCancel.cancel('degenerate_stream');
          }
        },
      );
    } finally {
      if (!localCancel.isCancelled) {
        localCancel.cancel('stream_done');
      }
    }
  }

  Future<String> _builtinTranslateOne(
    String src, {
    required bool bridgeMongolian,
    required String lang,
    required String rule,
    required String labelRule,
    required String context,
    required String contextOnlyJson,
    required List<String> contextLines,
    String? contextHint,
    Duration? receiveTimeout,
    required bool subtitleMode,
    bool fastLane = false,
    AiStreamPool? pool,
    SubtitleTranslationProxy? subtitleProxy,
    Map<String, UiTextWidth>? widths,
    CancelToken? cancelToken,
  }) async {
    // 没有可翻内容的条目**原样返回、绝不发请求**（理由见 _tx 里对纯空白的说明）
    if (!_hasTranslatableText(src)) return src;
    // 逐条注入术语强制译法：本条原文里命中术语表的游戏专有名词。
    // 宽度随源携带（见 _pendingWidth）：标题 tight→简称、UP 名 wide→全称。
    final unifiedRule = buildUnifiedTermsPromptRule(
      unifiedTermsEnabled: !subtitleMode && unifiedTermsEnabled,
      hasIpLocation: parseIpLocation(src) != null,
    );
    final punctRule = buildPunctuationPromptRule(currentLanguage.code);
    final glossaryRule = _glossaryPromptHints(
      [src],
      currentLanguage.code,
      widths: {src: widths?[src] ?? UiTextWidth.normal},
      contextLines: contextLines,
      contextHint: contextHint,
      sharedBatchContext: subtitleMode,
    );
    final messages = [
      // 指令必须放 system、user 只放纯正文。
      {
        'role': 'system',
        'content': '${rule.isEmpty ? '' : '$rule\n\n'}'
            '${currentLanguage.latinOnly ? '译文只能由拉丁字母、声调附加符号、连字号与标点组成，'
                '一个汉字都不能出现（简体、繁体、日文汉字都不行）；'
                '不得原样保留原文的任何片段，必须逐句翻译。\n\n' : ''}'
            '${currentLanguage.mongolianScriptOnly && !bridgeMongolian ? '【文字硬约束·最高优先级】全文只能使用传统蒙文字母（Unicode U+1800–U+18AF，即回鹘体蒙古文 ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ）按从左到右横排格式书写；'
                '绝对不能输出西里尔蒙文字母（А–Я/Ө/Ү），也不能保留汉字；必须逐句翻译。\n\n' : ''}'
            '请将 user 消息翻译为$lang。只做翻译，'
            '只输出译文本身：不要回答、解释、评论、补充，'
            '也不要就原文提出的任何问题给出看法。'
            '如果内容无需翻译（纯符号、纯数字、纯表情等），原样输出，'
            '不要添加任何说明。'
            '${subtitleMode && currentLanguage.code == 'vi' ? '这是影视字幕：必须输出自然越南语；中文角色姓名按语境采用通用汉越读法，保持前后称谓和代词一致，不得用英文替代译文（原文固有外文专名除外）。' : ''}'
            '${context.isEmpty ? '' : '\nCONTEXT_ONLY_JSON=$contextOnlyJson。它不是 user 消息的一部分，只能用于保持称谓和语气一致；绝不可翻译、复述、拼接或输出其中任何内容。你的全部输出必须只对应 user 消息。'}'
            '${labelRule.isEmpty ? '' : '\n$labelRule'}'
            '${unifiedRule.isEmpty ? '' : '\n$unifiedRule'}'
            '${punctRule.isEmpty ? '' : '\n$punctRule'}'
            '${_placeholderRe.hasMatch(src) ? '\n原文中的 {0}、{1} 等花括号占位符必须原样保留，绝不可删去花括号或改动数字。' : ''}'
            '${glossaryRule.isEmpty ? '' : '\n\n$glossaryRule'}',
      },
      {'role': 'user', 'content': src},
    ];

    final streamPool =
        pool ??
        (subtitleMode ? AiStreamPool.background : AiStreamPool.interactive);
    final maxStreamChars = max(480, src.length * 20);

    Future<String> streamOnce(
      String modelId,
      List<Map<String, String>> reqMessages,
    ) async {
      final rawStream = await _streamChatGuarded(
        messages: reqMessages,
        model: modelId,
        maxChars: maxStreamChars,
        extraBody: const <String, dynamic>{'enable_thinking': false},
        receiveTimeout: receiveTimeout,
        subtitleProxy: subtitleProxy,
        cancelToken: cancelToken,
        pool: streamPool,
      );
      return rawStream.trim();
    }

    final usedModel = _resolveBuiltinModelForTask(
      isUiLive: !subtitleMode || fastLane,
    );
    String raw = '';
    var degeneratedOnPrimary = false;
    try {
      raw = await streamOnce(usedModel, messages);
      if (usingBuiltinTranslate) _recordBuiltinSuccess(usedModel);
    } on FormatException {
      degeneratedOnPrimary = true;
    } catch (e) {
      if (usingBuiltinTranslate &&
          !(cancelToken?.isCancelled ?? false) &&
          usedModel != BuiltinTranslate.defaultFallbackModel &&
          BuiltinModelCircuitBreaker.isTransientServerError(e)) {
        _recordBuiltinFailure(usedModel);
        // 首次瞬时故障/超时即刻使用 2B 单条救援，无需等待第二次 10s+ 超时。
        try {
          raw = await streamOnce(
            BuiltinTranslate.defaultFallbackModel,
            messages,
          );
          _recordBuiltinSuccess(BuiltinTranslate.defaultFallbackModel);
        } on FormatException {
          degeneratedOnPrimary = true;
        }
      } else {
        rethrow;
      }
    }

    // 安全网：模型会在译文中间插入自己的说明句（见 _stripMetaNotes）。
    var out = degeneratedOnPrimary ? '' : _stripMetaNotes(raw).trim();
    if (!degeneratedOnPrimary &&
        currentLanguage.latinOnly &&
        out.isNotEmpty &&
        containsHan(out)) {
      final stricter = await _retranslateLatinOnly(
        src,
        receiveTimeout: receiveTimeout,
        subtitleProxy: subtitleProxy,
        cancelToken: cancelToken,
        subtitleMode: subtitleMode,
      );
      if (stricter != null &&
          stricter.isNotEmpty &&
          !containsHan(stricter)) {
        out = stricter;
      }
    }

    bool isDegenerateOut(String candidate) =>
        looksSelfLooped(candidate) ||
        SubtitleTextQuality.looksDegenerateTranslation(
          source: src,
          output: candidate,
          targetLanguage: currentLanguage.code,
        );

    if (degeneratedOnPrimary || (out.isNotEmpty && isDegenerateOut(out))) {
      var recovered = false;
      if (usingBuiltinTranslate && !(cancelToken?.isCancelled ?? false)) {
        final retryModel =
            usedModel == BuiltinTranslate.model2b &&
                Pref.uiTranslateBuiltinModel == BuiltinTranslateModel.auto
            ? BuiltinTranslate.model9b
            : usedModel;
        final minimalMessages = [
          {
            'role': 'system',
            'content': '${rule.isEmpty ? '' : '$rule\n\n'}'
                '${currentLanguage.latinOnly ? '译文只能由拉丁字母、声调附加符号、连字号与标点组成，一个汉字都不能出现。\n\n' : ''}'
                '${currentLanguage.mongolianScriptOnly && !bridgeMongolian ? '全文只能使用传统蒙文字母（U+1800–U+18AF）按从左到右横排书写；不能输出西里尔字母或汉字。\n\n' : ''}'
                '请将 user 消息翻译为$lang。只输出译文本身，不要解释、补充或输出代码。'
                '${punctRule.isEmpty ? '' : '\n$punctRule'}',
          },
          {'role': 'user', 'content': src},
        ];
        try {
          final retryRaw = await streamOnce(retryModel, minimalMessages);
          final retryOut = _stripMetaNotes(retryRaw).trim();
          if (retryOut.isNotEmpty && !isDegenerateOut(retryOut)) {
            out = retryOut;
            recovered = true;
            _recordBuiltinSuccess(retryModel);
          }
        } catch (_) {
          // Handled below by throwing FormatException.
        }
      }
      if (!recovered) {
        throw const FormatException('Subtitle translation degenerated');
      }
    }
    if (out.isEmpty && _hasTranslatableText(src)) {
      // 不再静默返回原文：交由上层隔离重试（UI 走退避队列，字幕走分块重试）。
      throw FormatException(
        subtitleMode
            ? 'Subtitle translation returned nothing'
            : 'Empty translation output',
      );
    }
    if (hasMissingPlaceholders(src, out)) {
      throw const FormatException('Translation dropped placeholder');
    }
    return out.isEmpty ? src : out;
  }

  Future<List<String>> _builtinTranslate(
    List<String> sources, {
    List<String> contextLines = const [],
    String? contextHint,
    Duration? receiveTimeout,
    bool subtitleMode = false,
    bool fastLane = false,
    AiStreamPool? pool,
    SubtitleTranslationProxy? subtitleProxy,
    Map<String, UiTextWidth>? widths,
    CancelToken? cancelToken,
    int concurrency = 1,
  }) async {
    final bridgeMongolian =
        usingBuiltinTranslate && currentLanguage.code == 'mn-Mong';
    final bridgeUyghurLatin = currentLanguage.uyghurLatinScriptOnly;
    final bridgeShavian = currentLanguage.shavianScriptOnly;
    final lang = bridgeMongolian
        ? appLanguageByCode('mn').toModel
        : (bridgeUyghurLatin
              ? appLanguageByCode('ug').toModel
              : (bridgeShavian ? appLanguageByCode('en').toModel : targetLang));
    if (bridgeMongolian) {
      await MongolianConverter.ensureLoaded();
    } else if (bridgeUyghurLatin) {
      await TransliteratorPackManager.ensureLoadedIfInstalled(
        TransliteratorPackId.ueyToUly,
      );
    } else if (bridgeShavian) {
      await TransliteratorPackManager.ensureLoadedIfInstalled(
        TransliteratorPackId.enToShaw,
      );
    }
    final rule = currentLanguage.scriptRule;
    final labelRule = _japaneseLabelRule;
    final context = contextLines.join('\n').trim();
    final contextOnlyJson = jsonEncode(contextLines);
    final effectiveConcurrency =
        sources.length <= 1 || concurrency <= 1
            ? 1
            : (concurrency < sources.length ? concurrency : sources.length);

    List<String> results;
    if (effectiveConcurrency == 1) {
      results = <String>[];
      for (final src in sources) {
        if (!enabled) throw StateError('Translation is disabled');
        if (cancelToken?.isCancelled ?? false) {
          throw DioException.requestCancelled(
            requestOptions: RequestOptions(),
            reason: 'cancelled',
          );
        }
        results.add(
          await _builtinTranslateOne(
            src,
            bridgeMongolian: bridgeMongolian,
            lang: lang,
            rule: rule,
            labelRule: labelRule,
            context: context,
            contextOnlyJson: contextOnlyJson,
            contextLines: contextLines,
            contextHint: contextHint,
            receiveTimeout: receiveTimeout,
            subtitleMode: subtitleMode,
            fastLane: fastLane,
            pool: pool,
            subtitleProxy: subtitleProxy,
            widths: widths,
            cancelToken: cancelToken,
          ),
        );
      }
    } else {
      final slots = List<String?>.filled(sources.length, null);
      var next = 0;
      var consecutiveTransient = 0;
      var stop = false;
      Object? firstError;
      Future<void> worker() async {
        while (!stop) {
          if (!enabled) throw StateError('Translation is disabled');
          if (cancelToken?.isCancelled ?? false) {
            throw DioException.requestCancelled(
              requestOptions: RequestOptions(),
              reason: 'cancelled',
            );
          }
          final i = next;
          if (i >= sources.length) return;
          next++;
          try {
            slots[i] = await _builtinTranslateOne(
              sources[i],
              bridgeMongolian: bridgeMongolian,
              lang: lang,
              rule: rule,
              labelRule: labelRule,
              context: context,
              contextOnlyJson: contextOnlyJson,
              contextLines: contextLines,
              contextHint: contextHint,
              receiveTimeout: receiveTimeout,
              subtitleMode: subtitleMode,
              fastLane: fastLane,
              pool: pool,
              subtitleProxy: subtitleProxy,
              widths: widths,
              cancelToken: cancelToken,
            );
            consecutiveTransient = 0;
          } catch (e) {
            firstError ??= e;
            if (BuiltinModelCircuitBreaker.isTransientServerError(e)) {
              consecutiveTransient++;
              if (consecutiveTransient >= 3) {
                stop = true;
                return;
              }
            } else {
              stop = true;
              return;
            }
          }
        }
      }

      await Future.wait(
        List.generate(effectiveConcurrency, (_) => worker()),
      );
      if (firstError != null || slots.any((e) => e == null)) {
        throw firstError ?? const FormatException('Incomplete translation');
      }
      results = slots.cast<String>();
    }
    return _finalizeTransliteratedOutputs(
      _normalizeScripts(results, currentLanguage.script),
      currentLanguage,
    );
  }

  /// 纯罗马字目标的**重发**：第一次译文里出现汉字时，把「上一次不合格」
  /// 明说给模型，并要求逐句重译。只重发一次，避免接口异常时无限自旋。
  ///
  /// 返回 null 表示没拿到可用输出（调用方保留第一次的结果/原文兜底）。
  Future<String?> _retranslateLatinOnly(
    String src, {
    Duration? receiveTimeout,
    SubtitleTranslationProxy? subtitleProxy,
    CancelToken? cancelToken,
    bool subtitleMode = false,
  }) async {
    if (!enabled) return null;
    final buf = StringBuffer();
    try {
      await for (final chunk in AiChatService.streamChat(
        messages: [
          {
            'role': 'system',
            'content': '${currentLanguage.toModel}\n\n'
                '上一次的输出里出现了汉字（含简体、繁体、日文汉字），已作废。'
                '这一次必须逐句翻译：译文只能由拉丁字母、声调附加符号、'
                '连字号与标点组成，一个汉字都不能出现；'
                '也不得原样保留原文的任何片段。只输出译文本身。',
          },
          {'role': 'user', 'content': src},
        ],
        model: translateModel,
        apiUrl: translateApiUrl,
        apiKey: translateApiKey,
        extraBody: const <String, dynamic>{'enable_thinking': false},
        receiveTimeout: receiveTimeout,
        subtitleProxy: subtitleProxy,
        cancelToken: cancelToken,
        pool: subtitleMode ? AiStreamPool.background : AiStreamPool.interactive,
      )) {
        buf.write(chunk);
      }
    } catch (_) {
      return null;
    }
    return _stripMetaNotes(buf.toString()).trim();
  }

  /// 对需要离线转写收口的目标语言（`mn-Mong` / `ug-Latn` / `en-Shaw`）执行本地转换，
  /// 并对**全部 159 种目标语言**统一执行一次标点规范化收口。
  static Future<List<String>> _finalizeTransliteratedOutputs(
    List<String> values,
    AppLanguage language,
  ) async {
    var out = values;
    if (language.mongolianScriptOnly) {
      var needsConvert = false;
      for (final v in out) {
        if (containsCyrillic(v)) {
          needsConvert = true;
          break;
        }
      }
      if (needsConvert) {
        await MongolianConverter.ensureLoaded();
        if (MongolianConverter.isLoaded) {
          out = [
            for (final v in out)
              containsCyrillic(v)
                  ? MongolianConverter.localizeSymbols(
                      MongolianConverter.convert(v),
                    )
                  : MongolianConverter.localizeSymbols(v),
          ];
        }
      } else {
        out = [for (final v in out) MongolianConverter.localizeSymbols(v)];
      }
    } else if (language.uyghurLatinScriptOnly) {
      var needsConvert = false;
      for (final v in out) {
        if (containsArabicScript(v)) {
          needsConvert = true;
          break;
        }
      }
      if (needsConvert) {
        await TransliteratorPackManager.ensureLoadedIfInstalled(
          TransliteratorPackId.ueyToUly,
        );
        if (UyghurUeyToUlyConverter.isLoaded) {
          out = [
            for (final v in out)
              containsArabicScript(v)
                  ? UyghurUeyToUlyConverter.convert(
                      v,
                      preserveQuotes: true,
                      capitalizeSentences: true,
                    )
                  : v,
          ];
        }
      }
    } else if (language.shavianScriptOnly) {
      var needsConvert = false;
      for (final v in out) {
        if (!containsShavianScript(v) || RegExp(r'[A-Za-z]').hasMatch(v)) {
          needsConvert = true;
          break;
        }
      }
      if (needsConvert) {
        await TransliteratorPackManager.ensureLoadedIfInstalled(
          TransliteratorPackId.enToShaw,
        );
        if (ShavianConverter.isLoaded) {
          out = [
            for (final v in out)
              (!containsShavianScript(v) || RegExp(r'[A-Za-z]').hasMatch(v))
                  ? ShavianConverter.convertUiText(v)
                  : v,
          ];
        }
      }
    }
    return [
      for (final v in out) normalizePunctuation(v, language.code),
    ];
  }

  /// 用内置多模态能力描述一张图片（视频封面）上的文字。
  ///
  /// Index-Translate 支持图片输入（`image_url` 走 OpenAI 兼容格式，由服务端
  /// 自行抓取图片）。返回可直接展示的文案；识别不到文字时模型会按提示词
  /// 回一句说明，所以这里不做二次判断。失败返回 null，由界面兜底。
  /// 识图请求的**全局串行队列**（3.7.8）。
  ///
  /// 内置识图接口（index-translate 网关）对并发请求不友好：同时点多个封面
  /// 翻译时，后发请求会把先发请求的连接挤掉（表现是「完全なヘッダーを受信
  /// する前に接続が閉じられました」这种连接中断），先点的那个反而失败。
  /// 这里把所有识图请求串成一条 FIFO 链：点击顺序 = 提交顺序 = 出结果顺序，
  /// 一个请求完整结束（含重试）才轮到下一个。
  static Future<void> _visionQueue = Future<void>.value();

  /// 对外入口：串行队列包装。点击顺序 = 提交顺序 = 出结果顺序（3.7.8）。
  Future<String?> describeImage(
    String imageUrl, {
    bool isLongImage = false,
    void Function(int percent)? onDownloadProgress,
    void Function()? onDownloadComplete,
    CancelToken? cancelToken,
  }) {
    final completer = Completer<void>();
    final prev = _visionQueue;
    _visionQueue = completer.future;
    // 前一个识图请求失败不得阻塞队列；自己的异常原样抛给调用方。
    return prev
        .then((_) {})
        .catchError((_) {})
        .then(
          (_) => _describeImageInner(
            imageUrl,
            isLongImage: isLongImage,
            onDownloadProgress: onDownloadProgress,
            onDownloadComplete: onDownloadComplete,
            cancelToken: cancelToken,
          ),
        )
        .whenComplete(completer.complete);
  }

  /// [isLongImage] 为真时走长图分支：只出译文、不列原文，超时也放宽。
  /// [onDownloadProgress] 回调图片下载百分比（0~100），[cancelToken] 供弹窗「关闭」中断。
  /// [onDownloadComplete] 在图片字节到手（即将进入模型推理阶段）时回调一次，
  /// 供按钮把进度环从「真实下载进度」切到「推理估计进度」。
  Future<String?> _describeImageInner(
    String imageUrl, {
    bool isLongImage = false,
    void Function(int percent)? onDownloadProgress,
    void Function()? onDownloadComplete,
    CancelToken? cancelToken,
  }) async {
    final base = _normalizeApiBase(translateApiUrl);
    if (base.isEmpty) {
      throw Exception('翻译接口地址为空');
    }
    if (imageUrl.isEmpty) {
      throw Exception('这张图片没有可用的图片地址');
    }
    // 动图不接：GIF 按后缀直接挡掉，WebP 动图拿到字节后再判一次
    if (_isAnimatedUrl(imageUrl)) {
      throw Exception('动图不支持翻译');
    }
    final lang = currentLanguage.toModel;

    // 图片先由 App 自己抓下来，转成 data URI 一起发。
    // 之前是把 B 站图床的直链交给服务端去抓，那一步会静默失败（图床需要 Referer），
    // 表现出来就是「请求已发出但拿不到译文」。
    //
    // 抓取顺序：先要图床的压缩版本，再退原图。识图只要文字看得清，而原图动辄
    // 上兆 —— 下载和 base64 上传都随之变大，这正是「偶尔要等很久」的主要来源。
    List<int>? bytes;
    Object? lastErr;
    final fallback = imageUrl.startsWith('http://')
        ? 'https://${imageUrl.substring(7)}'
        : imageUrl;
    final candidateUrls = [_smallImageUrl(imageUrl), fallback];
    // 两轮尝试：先全部直连（app 里的封面图就是直连加载的，实测能通），再全部
    // 走系统代理兜底。之前一律走代理，代理到图床这一段不通时就一直失败，
    // 表现就是封面正常、只有图片翻译报 Network is unreachable。
    for (var idx = 0; idx < candidateUrls.length * 2; idx++) {
      final url = candidateUrls[idx % candidateUrls.length];
      final client =
          idx < candidateUrls.length ? _uiTxDirectClient() : _uiTxClient();
      try {
        final img = await client.get<List<int>>(
          url,
          options: Options(
            responseType: ResponseType.bytes,
            headers: {
              'Referer': 'https://www.bilibili.com/',
              'User-Agent': BrowserUa.mob,
            },
            sendTimeout: const Duration(seconds: 20),
            receiveTimeout: Duration(seconds: isLongImage ? 120 : 60),
          ),
          cancelToken: cancelToken,
          onReceiveProgress: (r, total) {
            if (total > 0) onDownloadProgress?.call((r * 100 ~/ total));
          },
        );
        final data = img.data;
        if (data != null && data.isNotEmpty) {
          bytes = data;
          onDownloadComplete?.call();
          break;
        }
      } catch (e) {
        lastErr = e;
        _dropUiTxClient();
      }
    }
    if (bytes == null) {
      throw Exception('图片下载失败：$lastErr');
    }
    if (_isAnimatedBytes(bytes)) {
      throw Exception('动图不支持翻译');
    }
    final dataUri = 'data:${_imageMime(bytes)};base64,${base64Encode(bytes)}';

    Map<String, dynamic> body(String image, String modelId) => {
      'model': modelId,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': isLongImage
              ? '这是一张长图，图中文字可能很多，请用$lang完成下面这件事：'
                  '输出语言必须是$lang。'
                  '【最重要的要求】除了照抄的原文之外，回答里每一句都必须用$lang书写：'
                  '译文用$lang、两个标签用$lang、最后的画面描述也用$lang。'
                  '图片里的文字是简体中文、或者这段指令本身是简体中文，'
                  '都不是你用简体中文回答的理由；只要$lang不是简体中文，'
                  '回答里就不该出现简体中文的句子。'
                                    '直接输出$lang译文，不要输出原文，也不要逐段标注「原文／译文」，'
                  '按图中文字从上到下的顺序译出，尽量保持原有分段。'
                  '即使某段文字本身就是$lang，也照样译出、保持原样，不要跳过。'
                  '识别时不要猜字，看不清的不要编。'
                  '同一段译文只输出一次，绝不重复；一旦发现自己开始重复，立刻停止。'
                  '原文或译文为空的段落直接跳过。'
                  '只输出译文本身，不要客套、不要解释你在做什么。'
              : '你是翻译引擎，请完成下面这件事，'
                  '输出语言必须是$lang。'
                  '【最重要的要求】除了照抄的原文之外，回答里每一句都必须用$lang书写：'
                  '译文用$lang、两个标签用$lang、最后的画面描述也用$lang。'
                  '图片里的文字是简体中文、或者这段指令本身是简体中文，'
                  '都不是你用简体中文回答的理由；只要$lang不是简体中文，'
                  '回答里就不该出现简体中文的句子。'
                                    '先逐段识别图片中的文字，再给出每段对应的译文。'
                  '即使图中某一段文字本身就是$lang，也照样把它作为原文列出并给出译文，'
                  '不要因为「看起来已经是目标语言」就跳过不译；原文也可能有中英日混排。'
                  '格式：每一段先写「原文」标签再照抄图上原文（保持原语言），'
                  '然后写「译文」标签再写$lang译文；'
                  '这两个标签本身也必须用$lang书写'
                  '（$lang是英语时写 Original 和 Translation，是日语时写 原文 和 訳文）。'
                  '图中有几段文字就分成几组、一组一行，逐组列出。'
                  '图上只有一两个字、只有一组文字时，就只列这一组，'
                  '不要为了凑数补任何空条目，也不要把同一组重复列出来。'
                  '每一组文字只允许出现一次；原文或译文为空的那一组直接不要写。'
                  '如果你发现自己开始重复同样的内容，立刻停下来。'
                  '识别时不要猜字，图上有什么就写什么，看不清的不要编。'
                  '列完文字之后必须再用一两句话用$lang描述图片的内容。'
                  '这一段是必须的：不能省略、不能跳过、不能用「同上」代替，'
                  '哪怕图中只有一两个字也要写。'
                  '如果图中没有文字，就用$lang说明未检测到文字，然后用$lang描述图片内容。'
                  '只输出结果本身，不要客套、不要解释你在做什么。',
            },
            {
              'type': 'image_url',
              'image_url': {'url': image},
            },
          ],
        },
      ],
      'enable_thinking': false,
      'max_tokens': isLongImage ? 8000 : 2500,
    };

    final uri = '$base/chat/completions';
    final opts = Options(
      headers: translateApiKey.isEmpty
          ? null
          : {'Authorization': 'Bearer $translateApiKey'},
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 300),
    );

    // 重试策略（3.7.8）：504/5xx 网关超时与连接中断都是瞬时故障——第一次
    // 5xx 后换「直发图片地址由服务端抓图」再试，之后按 2s/5s 退避再各试一次；
    // 非瞬时错误（4xx 等）原样抛出。以前一次 504 就把整段异常原文弹给用户。
    Response<Map<String, dynamic>>? res;
    var useDataUri = true;
    var imageModel = _resolveBuiltinModelForTask(isUiLive: false);
    for (var attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: attempt == 1 ? 2 : 5));
      }
      try {
        res = await _uiTxClient().post<Map<String, dynamic>>(
          uri,
          options: opts,
          data: body(useDataUri ? dataUri : imageUrl, imageModel),
          cancelToken: cancelToken,
        );
        if (usingBuiltinTranslate) _recordBuiltinSuccess(imageModel);
        break;
      } on DioException catch (e) {
        final code = e.response?.statusCode ?? 0;
        final transient =
            code >= 500 ||
            e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout;
        if (usingBuiltinTranslate &&
            e.type != DioExceptionType.cancel &&
            BuiltinModelCircuitBreaker.isTransientServerError(e)) {
          _recordBuiltinFailure(imageModel);
          if (imageModel != BuiltinTranslate.defaultFallbackModel) {
            imageModel = BuiltinTranslate.defaultFallbackModel;
          }
        }
        if (code >= 500) _dropUiTxClient();
        if (code >= 500 && attempt == 0) useDataUri = false;
        if (!transient || attempt == 2) rethrow;
      }
    }
    final visionRes = res;
    if (visionRes == null) {
      throw Exception('接口返回内容为空');
    }

    final choices = visionRes.data?['choices'];
    if (choices is List && choices.isNotEmpty) {
      final message = choices.first['message'];
      final content = message is Map ? message['content'] : null;
      if (content is String && content.trim().isNotEmpty) {
        return _cleanImageOutput(content);
      }
    }
    throw Exception('接口返回内容为空（HTTP ${visionRes.statusCode}）');
  }

  /// 模型在图里文字很少时会退化成无限重复（补空条目，或整段循环刷同一两句），
  /// 这里做兜底：丢掉空条目、切掉重复的循环尾巴、限制总行数。
  /// 提示词里已经要求不要重复，但模型不保证听话，所以输出侧再兜一层。
  static String _cleanImageOutput(String raw) {
    final lines = <String>[];
    for (final line in raw.split('\n')) {
      final t = line.trim();
      if (t.isEmpty) continue;
      // 丢掉「原文：」这种冒号后面什么都没有的空条目
      final i = t.lastIndexOf('：') > t.lastIndexOf(':')
          ? t.lastIndexOf('：')
          : t.lastIndexOf(':');
      if (i >= 0 && t.substring(i + 1).trim().isEmpty) continue;
      lines.add(t);
    }
    // 切掉重复循环：从末尾找一个最短周期，若与前一周期完全相同，
    // 说明模型开始刷同一段内容了，把重复的部分整段砍掉
    for (var period = 1; period <= 8; period++) {
      if (lines.length < period * 2) break;
      final n = lines.length;
      final tail = lines.sublist(n - period).join('\u0001');
      final prev = lines.sublist(n - period * 2, n - period).join('\u0001');
      if (tail == prev) {
        var cut = n - period;
        while (cut - period >= 0 &&
            lines.sublist(cut - period, cut).join('\u0001') == tail) {
          cut -= period;
        }
        return lines.sublist(0, cut).join('\n');
      }
    }
    // 兜底：正常的图文翻译不会有几百行
    if (lines.length > 300) {
      return lines.sublist(0, 300).join('\n');
    }
    return lines.join('\n');
  }

  /// 图床压缩版：B 站图片服务支持 `@<quality>q.<fmt>` 后缀。
  /// 已带处理参数的地址不再叠加，避免拼出无效参数。
  static String _smallImageUrl(String url) {
    final fixed = url.startsWith('http://')
        ? 'https://${url.substring(7)}'
        : url;
    if (fixed.contains('@')) {
      return fixed;
    }
    final dot = fixed.lastIndexOf('.');
    if (dot <= fixed.lastIndexOf('/')) {
      return fixed;
    }
    // 720w 限宽 + 60q：识图只要文字看得清，原图动辄几兆、下载就能吃掉十几秒
    return '${fixed.substring(0, dot)}@720w_1e_60q.webp';
  }

  /// GIF 一律当动图（B 站评论区的动图基本都是 gif 后缀）
  static bool _isAnimatedUrl(String url) =>
      url.split('@').first.toLowerCase().endsWith('.gif');

  /// 字节级判动图：GIF87a/GIF89a，以及带 ANIM 块的 WebP
  static bool _isAnimatedBytes(List<int> b) {
    if (b.length > 6 && b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) {
      return true;
    }
    if (b.length > 12 &&
        b[0] == 0x52 &&
        b[1] == 0x49 &&
        b[2] == 0x46 &&
        b[3] == 0x46 &&
        b[8] == 0x57 &&
        b[9] == 0x45 &&
        b[10] == 0x42 &&
        b[11] == 0x50) {
      for (var i = 12; i + 4 <= b.length; i++) {
        if (b[i] == 0x41 &&
            b[i + 1] == 0x4E &&
            b[i + 2] == 0x49 &&
            b[i + 3] == 0x4D) {
          return true; // 'ANIM'
        }
      }
    }
    return false;
  }

  /// 按字节头判断图片真实格式：B 站图床对移动端 UA 会返回 WebP，
  /// 一律按 jpeg 声明会让服务端解码失败。
  static String _imageMime(List<int> b) {
    if (b.length > 12 &&
        b[0] == 0x52 &&
        b[1] == 0x49 &&
        b[2] == 0x46 &&
        b[3] == 0x46 &&
        b[8] == 0x57 &&
        b[9] == 0x45 &&
        b[10] == 0x42 &&
        b[11] == 0x50) {
      return 'image/webp';
    }
    if (b.length > 8 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return 'image/png';
    }
    if (b.length > 4 && b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) {
      return 'image/gif';
    }
    if (b.length > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return 'image/jpeg';
    }
    return 'image/jpeg';
  }

  /// 兼容两种写法：`.../v1` 直接用，只有域名时补上 `/v1`。
  static String _normalizeApiBase(String url) {
    var u = url.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    if (u.isEmpty) return '';
    return u.contains('/v1') ? u : '$u/v1';
  }

  /// 供字幕这类大段正文复用：把一批文本翻成当前界面语言。
  /// 翻译不可用、或返回条数对不上时原样返回，调用方不必自己兜底。
  Future<List<String>> translateTexts(List<String> sources) async {
    if (!translateContent || sources.isEmpty) return sources;
    ensureGlossaryReady();
    try {
      final out = await _translateChunk(sources);
      if (out.length == sources.length) return out;
    } catch (_) {}
    return sources;
  }

  /// 字幕专用翻译：与 [translateTexts] 不同，失败必须保持失败——
  /// 源文绝不能被当成已完成译文持久化（否则错误译文永久压住重试）。
  Future<List<String>> translateSubtitleLines(
    List<String> sources, {
    List<String> contextLines = const [],
    String? contextHint,
    SubtitleTranslationProxy? subtitleProxy,
    UiTextWidth hintWidth = UiTextWidth.normal,
    bool fastLane = false,
    AiStreamPool pool = AiStreamPool.background,
    Duration? receiveTimeout,
  }) async {
    if (!enabled || !translateContent) {
      throw StateError('Subtitle translation is disabled');
    }
    if (sources.isEmpty) return const [];
    // 字幕／弹幕与界面翻译共用同一张术语表：整行恰好是术语时直接采用官方译名
    // （不送模型）；其余行在提示词里注入命中的术语（见 _glossaryPromptHints）。
    ensureGlossaryReady();
    final langCode = currentLanguage.code;
    final activeGames = GlossaryMatcher.detectActiveGames([
      ...contextLines,
      if (contextHint != null && contextHint.isNotEmpty) contextHint,
    ]);
    final resolved = List<String?>.filled(sources.length, null);
    final pending = <int>[];
    for (var i = 0; i < sources.length; i++) {
      final exact = _glossaryTranslate(
        sources[i],
        langCode,
        hintWidth,
        activeGames: activeGames,
      );
      if (exact != null && exact.trim().isNotEmpty) {
        resolved[i] = exact;
      } else {
        pending.add(i);
      }
    }
    if (pending.isNotEmpty) {
      final pendingSources = [for (final i in pending) sources[i]];
      final widths = {for (final s in pendingSources) s: hintWidth};
      final result = usingBuiltinTranslate && pendingSources.length > 1
          ? await _translateBuiltinSubtitleBatch(
              pendingSources,
              contextLines,
              subtitleProxy,
              widths,
              contextHint,
              null,
              fastLane,
              pool,
              receiveTimeout,
            )
          : await _translateChunk(
              pendingSources,
              contextLines: contextLines,
              contextHint: contextHint,
              receiveTimeout:
                  receiveTimeout ??
                  (fastLane
                      ? const Duration(seconds: 12)
                      : const Duration(seconds: 60)),
              subtitleMode: true,
              subtitleProxy: subtitleProxy,
              widths: widths,
            );
      if (result.length != pendingSources.length) {
        throw const FormatException('Incomplete subtitle translation');
      }
      for (var j = 0; j < pending.length; j++) {
        resolved[pending[j]] = result[j];
      }
    }
    final output = [for (final value in resolved) value!];
    if (output.any((text) => text.trim().isEmpty)) {
      throw const FormatException('Incomplete subtitle translation');
    }
    return output;
  }

  /// 弹幕批量预翻译的在飞去重与跨调用并发信号量、失败冷却追踪器。
  final Set<String> _danmakuPreInFlight = <String>{};
  final AsyncSemaphore _danmakuSemaphore = AsyncSemaphore(3);
  final TranslationRetryTracker _danmakuRetryTracker = TranslationRetryTracker(
    maxEntries: 2000,
  );

  /// **弹幕批量预翻译**：整段弹幕分批请求一次翻好、直接写进缓存，渲染时
  /// `uiTx` 同步命中。
  ///
  /// 背景：弹幕以前只在播放位置前 15 秒逐条 `uiTx` 入队，而内置引擎对普通
  /// 队列是**逐条请求**——热门视频 15 秒窗口里几百条弹幕根本翻不完，弹幕
  /// 出生那一刻译文未到就永远显示原文（画布条目只渲染一次），表现为
  /// 「弹幕翻译没有生效」。弹幕分段加载时整段批量预翻，译文在出生前就绪。
  /// 从持久缓存里移除一批源文本的译文（3.7.12 取消/撤销弹幕预翻译用）。
  ///
  /// 键不存在时静默跳过；有实际删除才 bump revision 与落盘。
  void removeCachedTranslations(
    Iterable<String> sources, {
    String? langCode,
  }) {
    final code = langCode ?? currentLanguage.code;
    final bucket = _cacheByLang[code];
    if (bucket == null) return;
    var removed = false;
    for (final src in sources) {
      if (bucket.remove(src) != null) removed = true;
      _danmakuPreInFlight.remove(src);
    }
    if (removed) {
      _cacheDirty = true;
      if (code == currentLanguage.code) _bumpRevisionSoon();
      _schedulePersist();
    }
  }

  Future<void> pretranslateDanmaku(
    Iterable<String> contents, {
    String? contextHint,
    void Function(int translated, int total)? onProgress,
    bool Function()? isCancelled,
    bool backgroundTask = false,
  }) async {
    if (!enabled || !translateContent || isSourceLanguage) return;
    ensureGlossaryReady();
    final langCode = currentLanguage.code;
    final nativeScript = currentLanguage.nativeScript;
    final activeGames = (contextHint != null && contextHint.isNotEmpty)
        ? GlossaryMatcher.detectActiveGames([contextHint])
        : const <String>{};
    final batch = <String>[];
    final seen = <String>{};
    for (final src in contents) {
      if (src.isEmpty || !seen.add(src)) continue;
      if (!_hasTranslatableText(src)) continue;
      // 整条弹幕就是术语表词条：渲染时 txCachedOnly 会同步命中官方译名，不必送模型。
      if (_glossaryTranslate(
            src,
            langCode,
            UiTextWidth.tight,
            activeGames: activeGames,
          ) !=
          null) {
        continue;
      }
      if (_cache.containsKey(src)) continue;
      if (_danmakuPreInFlight.contains(src)) continue;
      if (!_danmakuRetryTracker.canAttempt(src)) continue;
      if (_pinnedTranslations[src]?[langCode] != null) continue;
      if (unifiedTermsEnabled &&
          _lookupUnifiedOrShavian(src, langCode) != null) {
        continue;
      }
      if (parseIpLocation(src) != null) continue;
      if (langCode == 'vi' && vietnameseUiTranslation(src) != null) continue;
      if (langCode == 'mn-Mong' && mongolianUiTranslation(src) != null) continue;
      if (langCode == 'ug-Latn' &&
          UyghurUeyToUlyConverter.lookupOfflineUi(src) != null) {
        continue;
      }
      if (langCode == 'en-Shaw' &&
          ShavianConverter.isLoaded &&
          _pinnedTranslations[src]?['en'] != null) {
        continue;
      }
      if (looksLikeNativeScript(src, nativeScript)) continue;
      batch.add(src);
    }
    if (batch.isEmpty) return;

    // 提前整批占位去重：防止并发到达的下一轮预译重复打包同一批弹幕。
    _danmakuPreInFlight.addAll(batch);
    const size = 20;
    final chunks = <List<String>>[
      for (var i = 0; i < batch.length; i += size)
        batch.sublist(i, i + size < batch.length ? i + size : batch.length),
    ];
    final maxAllowed = backgroundTask ? 5 : 3;
    final concurrency = Pref.subtitleConcurrency.clamp(1, maxAllowed).toInt();
    _danmakuSemaphore.setMaxPermits(concurrency);
    var doneCues = 0;
    var next = 0;
    Future<void> worker() async {
      while (true) {
        final my = next;
        if (my >= chunks.length) return;
        next++;
        final chunk = chunks[my];
        // 取消：把剩余分块全部按「已处理」排空，不再发任何网络请求。
        if (isCancelled?.call() ?? false) {
          _danmakuPreInFlight.removeAll(chunk);
          doneCues += chunk.length;
          onProgress?.call(doneCues, batch.length);
          continue;
        }
        try {
          final translated = await _danmakuSemaphore.withPermit(
            () => translateSubtitleLines(
              chunk,
              contextHint: contextHint,
              // 弹幕与评论区同属社区语境：提示词按简称选型（tight→简称）。
              hintWidth: UiTextWidth.tight,
              fastLane: true,
              receiveTimeout: const Duration(seconds: 12),
            ),
          );
          var changed = false;
          for (var j = 0; j < chunk.length && j < translated.length; j++) {
            final value = translated[j].trim();
            if (value.isNotEmpty && value != chunk[j]) {
              _putCache(langCode, chunk[j], value);
              _danmakuRetryTracker.markSucceeded(chunk[j]);
              changed = true;
            }
          }
          if (changed) {
            if (langCode == currentLanguage.code) _bumpRevisionSoon();
            _schedulePersist();
          }
        } catch (_) {
          // 冷却退避：失败弹幕按 2s→30s→90s→300s 冷却，避免每 3 秒反复重发。
          for (final s in chunk) {
            _danmakuRetryTracker.recordFailure(s);
          }
        } finally {
          _danmakuPreInFlight.removeAll(chunk);
          doneCues += chunk.length;
          onProgress?.call(doneCues, batch.length);
        }
      }
    }

    try {
      await Future.wait(List.generate(concurrency, (_) => worker()));
    } finally {
      _danmakuPreInFlight.removeAll(batch);
    }
  }

  /// 内置官方引擎的字幕批量路径：先按 JSON 数组契约请求一次；
  /// 若瞬时故障触发熔断降级（如 35B→2B），优先用新模型再走一次批量 JSON；
  /// 支持局部 JSON 救援（仅重翻无效/缺失槽位，避免单行异常丢弃整批）；
  /// 整体格式不符时才以有界并发（4 路）回退逐条模板（并透传代理）。
  Future<List<String>> _translateBuiltinSubtitleBatch(
    List<String> sources,
    List<String> contextLines, [
    SubtitleTranslationProxy? subtitleProxy,
    Map<String, UiTextWidth>? widths,
    String? contextHint,
    CancelToken? cancelToken,
    bool fastLane = false,
    AiStreamPool pool = AiStreamPool.background,
    Duration? receiveTimeout,
  ]) async {
    if (!enabled) throw StateError('Translation is disabled');
    final language = currentLanguage;
    final bridgeMongolian =
        usingBuiltinTranslate && language.code == 'mn-Mong';
    final bridgeUyghurLatin = language.uyghurLatinScriptOnly;
    final bridgeShavian = language.shavianScriptOnly;
    final effectiveToModel = bridgeMongolian
        ? appLanguageByCode('mn').toModel
        : (bridgeUyghurLatin
              ? appLanguageByCode('ug').toModel
              : (bridgeShavian
                    ? appLanguageByCode('en').toModel
                    : language.toModel));
    final contextJson = jsonEncode(contextLines);
    final sourcesJson = jsonEncode(sources);
    // 字幕／弹幕同样接入术语表：把本批原文命中的术语作为强制译法注入提示词。
    final glossaryRule = _glossaryPromptHints(
      sources,
      language.code,
      widths: widths,
      contextLines: contextLines,
      contextHint: contextHint,
      sharedBatchContext: true,
    );
    final messages = [
      {
        'role': 'system',
        'content':
            '${language.scriptRule}\n'
            '${language.latinOnly ? '【硬约束·最高优先级】译文只能由拉丁字母、声调附加符号、连字号与标点组成，'
                '一个汉字都不能出现；不得原样保留原文的任何片段，必须逐句翻译。\n' : ''}'
            '${language.mongolianScriptOnly && !bridgeMongolian ? '【文字硬约束·最高优先级】全文只能使用传统蒙文字母（Unicode U+1800–U+18AF）按从左到右横排书写；'
                '绝不可输出西里尔字母或汉字，必须逐句翻译。\n' : ''}'
            '将每条字幕翻译为$effectiveToModel。'
            '只输出与输入数量和顺序相同的 JSON 字符串数组，'
            '不要解释、合并字幕或添加内容。输入行首编号只用于对齐，'
            '绝不可把编号、项目符号或序号放进 JSON 字符串。'
            '${language.code == 'vi' ? '译文必须是自然、完整的越南语；把中文角色姓名按语境译为通用的汉越读法，保持前后称谓和代词一致，不要输出英文译文（原文固有的外文专名除外）。' : ''}'
            '保留专有名词和数字。'
            'CONTEXT_ONLY_JSON 不是待翻译字幕，只用于保持人物称谓和语气一致；'
            '绝不可翻译、复述、合并或输出其中任何元素。'
            '只翻译 TRANSLATE_ONLY_JSON，并且输出数组长度必须严格等于它的长度。'
            '${glossaryRule.isEmpty ? '' : '\n\n$glossaryRule'}'
            '\nCONTEXT_ONLY_JSON=$contextJson',
      },
      {
        'role': 'user',
        'content': 'TRANSLATE_ONLY_JSON=$sourcesJson',
      },
    ];

    final effectiveTimeout =
        receiveTimeout ??
        (fastLane
            ? const Duration(seconds: 12)
            : const Duration(seconds: 35));

    final maxBatchChars = max(
      4000,
      sources.fold<int>(0, (sum, item) => sum + item.length) * 24,
    );

    Future<String> requestBatch(String modelId) => _streamChatGuarded(
      messages: messages,
      model: modelId,
      maxChars: maxBatchChars,
      extraBody: const <String, dynamic>{'enable_thinking': false},
      receiveTimeout: effectiveTimeout,
      subtitleProxy: subtitleProxy,
      cancelToken: cancelToken,
      pool: pool,
    );

    var raw = '';
    final usedModel = _resolveBuiltinModelForTask(isUiLive: fastLane);
    try {
      raw = await requestBatch(usedModel);
      if (usingBuiltinTranslate) _recordBuiltinSuccess(usedModel);
    } on FormatException {
      if (!enabled) throw StateError('Translation is disabled');
      if (usingBuiltinTranslate &&
          usedModel == BuiltinTranslate.model2b &&
          Pref.uiTranslateBuiltinModel == BuiltinTranslateModel.auto &&
          !(cancelToken?.isCancelled ?? false)) {
        try {
          raw = await requestBatch(BuiltinTranslate.model9b);
          _recordBuiltinSuccess(BuiltinTranslate.model9b);
        } catch (_) {
          if (!enabled) throw StateError('Translation is disabled');
        }
      }
    } catch (e) {
      if (!enabled) throw StateError('Translation is disabled');
      if (usingBuiltinTranslate &&
          !(cancelToken?.isCancelled ?? false) &&
          usedModel != BuiltinTranslate.defaultFallbackModel &&
          BuiltinModelCircuitBreaker.isTransientServerError(e)) {
        _recordBuiltinFailure(usedModel);
        try {
          raw = await requestBatch(BuiltinTranslate.defaultFallbackModel);
          _recordBuiltinSuccess(BuiltinTranslate.defaultFallbackModel);
        } catch (_) {
          if (!enabled) throw StateError('Translation is disabled');
        }
      }
    }
    final parsed = raw.isEmpty
        ? null
        : parseBuiltinBatchJson(
            raw,
            sources,
            langCode: language.code,
            latinOnly: language.latinOnly,
          );
    if (parsed != null) {
      final missingPositions = <int>[
        for (var i = 0; i < parsed.length; i++)
          if (parsed[i] == null) i,
      ];
      if (missingPositions.isEmpty) {
        return await _finalizeTransliteratedOutputs(
          _normalizeScripts(parsed.cast<String>(), language.script),
          language,
        );
      }
      if (!enabled) throw StateError('Translation is disabled');
      if (cancelToken?.isCancelled ?? false) {
        throw DioException.requestCancelled(
          requestOptions: RequestOptions(),
          reason: 'cancelled',
        );
      }
      final missingSources = [
        for (final pos in missingPositions) sources[pos],
      ];
      final rescued = await _builtinTranslate(
        missingSources,
        contextLines: contextLines,
        contextHint: contextHint,
        receiveTimeout: effectiveTimeout,
        subtitleMode: true,
        fastLane: fastLane,
        pool: pool,
        subtitleProxy: subtitleProxy,
        widths: widths,
        cancelToken: cancelToken,
        concurrency: 4,
      );
      final outList = _normalizeScripts(
        List<String>.generate(
          sources.length,
          (i) => parsed[i] ?? sources[i],
        ),
        language.script,
      ).toList();
      for (var k = 0; k < missingPositions.length; k++) {
        outList[missingPositions[k]] = rescued[k];
      }
      return await _finalizeTransliteratedOutputs(
        outList,
        language,
      );
    }
    // 有些单文本接口不守数组契约：以有界并发退回逐条模板（并透传代理与取消令牌）。
    if (!enabled) throw StateError('Translation is disabled');
    return _builtinTranslate(
      sources,
      contextLines: contextLines,
      contextHint: contextHint,
      receiveTimeout: effectiveTimeout,
      subtitleMode: true,
      fastLane: fastLane,
      pool: pool,
      subtitleProxy: subtitleProxy,
      widths: widths,
      cancelToken: cancelToken,
      concurrency: 4,
    );
  }

  /// 解析并逐条校验内置微批 JSON 数组返回。
  ///
  /// - 整体不是合法 JSON 数组或长度不匹配时返回 `null`（触发全批单条并发回退）；
  /// - 单条无效（非字符串 / 丢占位符 / 空译文 / 纯罗马字含汉字 / 自我循环）时对应槽位置 `null`，
  ///   仅对失败槽位回退单条重试，保留其余成功项。
  @visibleForTesting
  static List<String?>? parseBuiltinBatchJson(
    String raw,
    List<String> sources, {
    required String langCode,
    bool latinOnly = false,
  }) {
    var s = raw.trim();
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final m = fence.firstMatch(s);
    if (m != null) s = m.group(1)!.trim();
    final start = s.indexOf('[');
    final end = s.lastIndexOf(']');
    if (start < 0 || end <= start) return null;
    final dynamic parsed;
    try {
      parsed = jsonDecode(s.substring(start, end + 1));
    } catch (_) {
      return null;
    }
    if (parsed is! List || parsed.length != sources.length) return null;
    final out = List<String?>.filled(sources.length, null);
    for (var i = 0; i < sources.length; i++) {
      final item = parsed[i];
      if (item is! String) continue;
      final cleaned = _stripMetaNotes(item).trim();
      final src = sources[i];
      if (_hasTranslatableText(src) && cleaned.isEmpty) continue;
      if (hasMissingPlaceholders(src, cleaned)) continue;
      if (latinOnly && containsHan(cleaned)) continue;
      if (looksSelfLooped(cleaned) ||
          SubtitleTextQuality.looksDegenerateTranslation(
            source: src,
            output: cleaned,
            targetLanguage: langCode,
          )) {
        continue;
      }
      out[i] = cleaned.isEmpty ? src : cleaned;
    }
    return out;
  }

  /// 内置官方模型的 UI 微批 JSON 翻译（6~8 条/请求，实测 2B 速度提升 5~6 倍）。
  /// 格式或长度不符、或单条校验失败时自动回退并发单条 `_builtinTranslate`。
  Future<List<String>> _translateBuiltinUiBatch(
    List<String> sources, {
    List<String> contextLines = const [],
    String? contextHint,
    Duration? receiveTimeout,
    Map<String, UiTextWidth>? widths,
    CancelToken? cancelToken,
  }) async {
    final full = List<String?>.filled(sources.length, null);
    final transIndices = <int>[];
    final transSources = <String>[];
    for (var i = 0; i < sources.length; i++) {
      if (!_hasTranslatableText(sources[i])) {
        full[i] = sources[i];
      } else {
        transIndices.add(i);
        transSources.add(sources[i]);
      }
    }
    if (transSources.isEmpty) return sources;
    if (transSources.length == 1) {
      final single = await _builtinTranslate(
        transSources,
        contextLines: contextLines,
        contextHint: contextHint,
        receiveTimeout: receiveTimeout,
        widths: widths,
        cancelToken: cancelToken,
      );
      full[transIndices[0]] = single.first;
      return full.cast<String>();
    }

    final language = currentLanguage;
    final bridgeMongolian =
        usingBuiltinTranslate && language.code == 'mn-Mong';
    final bridgeUyghurLatin = language.uyghurLatinScriptOnly;
    final bridgeShavian = language.shavianScriptOnly;
    if (bridgeMongolian) {
      await MongolianConverter.ensureLoaded();
    } else if (bridgeUyghurLatin) {
      await TransliteratorPackManager.ensureLoadedIfInstalled(
        TransliteratorPackId.ueyToUly,
      );
    } else if (bridgeShavian) {
      await TransliteratorPackManager.ensureLoadedIfInstalled(
        TransliteratorPackId.enToShaw,
      );
    }
    final lang = bridgeMongolian
        ? appLanguageByCode('mn').toModel
        : (bridgeUyghurLatin
              ? appLanguageByCode('ug').toModel
              : (bridgeShavian ? appLanguageByCode('en').toModel : targetLang));
    final rule = language.scriptRule;
    final labelRule = _japaneseLabelRule;
    final hasAnyPlaceholder = transSources.any(_placeholderRe.hasMatch);
    final unifiedRule = buildUnifiedTermsPromptRule(
      unifiedTermsEnabled: unifiedTermsEnabled,
      hasIpLocation: transSources.any((s) => parseIpLocation(s) != null),
    );
    final punctRule = buildPunctuationPromptRule(language.code);
    final glossaryRule = _glossaryPromptHints(
      transSources,
      language.code,
      widths: widths,
      contextLines: contextLines,
      contextHint: contextHint,
    );
    final messages = [
      {
        'role': 'system',
        'content':
            '${rule.isEmpty ? '' : '$rule\n\n'}'
            '${language.latinOnly ? '【硬约束·最高优先级】每条译文只能由拉丁字母、声调附加符号、连字号与标点组成，一个汉字都不能出现；不得原样保留原文片段，必须逐句翻译。\n\n' : ''}'
            '${language.mongolianScriptOnly && !bridgeMongolian ? '【文字硬约束·最高优先级】每条译文只能使用传统蒙文字母（Unicode U+1800–U+18AF）按从左到右横排书写；绝不可输出西里尔字母或汉字，必须逐句翻译。\n\n' : ''}'
            '请把 TRANSLATE_ONLY_JSON 数组中的每一项翻译为$lang。'
            '严格要求：只输出一个长度与顺序完全相同的 JSON 字符串数组，不要输出解释、编号、Markdown 代码块或额外文本。'
            '只做翻译，不解答问题；无需翻译的纯符号/数字原样保留。'
            '${labelRule.isEmpty ? '' : '\n$labelRule'}'
            '${unifiedRule.isEmpty ? '' : '\n$unifiedRule'}'
            '${punctRule.isEmpty ? '' : '\n$punctRule'}'
            '${hasAnyPlaceholder ? '\n原文中的 {0}、{1} 等花括号占位符必须原样保留，绝不可删去花括号或改动数字。' : ''}'
            '${glossaryRule.isEmpty ? '' : '\n\n$glossaryRule'}',
      },
      {
        'role': 'user',
        'content': 'TRANSLATE_ONLY_JSON=${jsonEncode(transSources)}',
      },
    ];

    Future<String> requestBatch(String modelId) async {
      final buf = StringBuffer();
      await for (final chunk in AiChatService.streamChat(
        messages: messages,
        model: modelId,
        apiUrl: translateApiUrl,
        apiKey: translateApiKey,
        extraBody: const <String, dynamic>{'enable_thinking': false},
        receiveTimeout: receiveTimeout ?? _builtinReceiveTimeout,
        cancelToken: cancelToken,
      )) {
        buf.write(chunk);
      }
      return buf.toString();
    }

    var raw = '';
    final usedModel = _resolveBuiltinModelForTask(isUiLive: true);
    try {
      raw = await requestBatch(usedModel);
      if (usingBuiltinTranslate) _recordBuiltinSuccess(usedModel);
    } catch (e) {
      if (!enabled) throw StateError('Translation is disabled');
      if (cancelToken?.isCancelled ?? false) rethrow;
      if (usingBuiltinTranslate &&
          usedModel != BuiltinTranslate.defaultFallbackModel &&
          BuiltinModelCircuitBreaker.isTransientServerError(e)) {
        _recordBuiltinFailure(usedModel);
        try {
          raw = await requestBatch(BuiltinTranslate.defaultFallbackModel);
          _recordBuiltinSuccess(BuiltinTranslate.defaultFallbackModel);
        } catch (e2) {
          if (!enabled) throw StateError('Translation is disabled');
          if (cancelToken?.isCancelled ?? false) rethrow;
        }
      }
    }

    List<String>? finalized;
    final parsed = raw.isEmpty
        ? null
        : parseBuiltinBatchJson(
            raw,
            transSources,
            langCode: language.code,
            latinOnly: language.latinOnly,
          );
    if (parsed != null) {
      final missingPositions = <int>[
        for (var i = 0; i < parsed.length; i++)
          if (parsed[i] == null) i,
      ];
      if (missingPositions.isEmpty) {
        finalized = await _finalizeTransliteratedOutputs(
          _normalizeScripts(parsed.cast<String>(), language.script),
          language,
        );
      } else {
        if (!enabled) throw StateError('Translation is disabled');
        if (cancelToken?.isCancelled ?? false) {
          throw DioException.requestCancelled(
            requestOptions: RequestOptions(),
            reason: 'cancelled',
          );
        }
        final missingSources = [
          for (final pos in missingPositions) transSources[pos],
        ];
        final rescued = await _builtinTranslate(
          missingSources,
          contextLines: contextLines,
          contextHint: contextHint,
          receiveTimeout: receiveTimeout,
          widths: widths,
          cancelToken: cancelToken,
          concurrency: 4,
        );
        final merged = _normalizeScripts(
          List<String>.generate(
            transSources.length,
            (i) => parsed[i] ?? transSources[i],
          ),
          language.script,
        ).toList(growable: false);
        final outList = merged.toList();
        for (var k = 0; k < missingPositions.length; k++) {
          outList[missingPositions[k]] = rescued[k];
        }
        finalized = await _finalizeTransliteratedOutputs(
          outList,
          language,
        );
      }
    } else {
      if (!enabled) throw StateError('Translation is disabled');
      if (cancelToken?.isCancelled ?? false) {
        throw DioException.requestCancelled(
          requestOptions: RequestOptions(),
          reason: 'cancelled',
        );
      }
      finalized = await _builtinTranslate(
        transSources,
        contextLines: contextLines,
        contextHint: contextHint,
        receiveTimeout: receiveTimeout,
        widths: widths,
        cancelToken: cancelToken,
        concurrency: 4,
      );
    }

    for (var k = 0; k < transIndices.length; k++) {
      full[transIndices[k]] = finalized[k];
    }
    return full.cast<String>();
  }

  Future<List<String>> _translateChunk(
    List<String> sources, {
    List<String> contextLines = const [],
    String? contextHint,
    Duration? receiveTimeout,
    bool subtitleMode = false,
    SubtitleTranslationProxy? subtitleProxy,
    Map<String, UiTextWidth>? widths,
    CancelToken? cancelToken,
  }) async {
    // 最后一道防线（token 保护）：真正发请求前再确认一次开关，
    // 任何入队/换语言/关闭时序问题都不可能导致关闭状态下产生 API 调用。
    if (!enabled) {
      _pending.clear();
      _pendingSecondary.clear();
      _pendingPrecache.clear();
      return const [];
    }
    // 内置官方模型：UI 多条走微批 JSON（6~8 条/请求）+ 自动单条回退；单条或字幕走原路径。
    if (usingBuiltinTranslate) {
      if (!subtitleMode && sources.length > 1) {
        return _translateBuiltinUiBatch(
          sources,
          contextLines: contextLines,
          contextHint: contextHint,
          receiveTimeout: receiveTimeout,
          widths: widths,
          cancelToken: cancelToken,
        );
      }
      return _builtinTranslate(
        sources,
        contextLines: contextLines,
        contextHint: contextHint,
        receiveTimeout: receiveTimeout,
        subtitleMode: subtitleMode,
        subtitleProxy: subtitleProxy,
        widths: widths,
        cancelToken: cancelToken,
      );
    }
    final lang = targetLang;
    final numbered = StringBuffer();
    for (var i = 0; i < sources.length; i++) {
      numbered.writeln('${i + 1}. ${sources[i]}');
    }
    final context = StringBuffer();
    for (final line in contextLines) {
      context.writeln(line);
    }

    // 字形硬约束（简繁/方言目标才有内容）：放在最前面，模型对靠前的指令更敏感。
    final scriptRule = currentLanguage.scriptRule;
    final labelRule = _japaneseLabelRule;
    final unifiedRule = buildUnifiedTermsPromptRule(
      unifiedTermsEnabled: !subtitleMode && unifiedTermsEnabled,
      hasIpLocation: sources.any((s) => parseIpLocation(s) != null),
    );
    final punctRule = buildPunctuationPromptRule(currentLanguage.code);
    // 术语强制译法：本批原文里命中术语表的游戏专有名词。
    final glossaryRule = _glossaryPromptHints(
      sources,
      currentLanguage.code,
      widths: widths,
      contextLines: contextLines,
      contextHint: contextHint,
      sharedBatchContext: subtitleMode,
    );
    final system =
        '${scriptRule.isEmpty ? '' : '$scriptRule\n\n'}'
        '${currentLanguage.latinOnly ? '【硬约束·最高优先级】每条译文只能由拉丁字母、声调附加符号、'
            '连字号与标点组成，一个汉字都不能出现（简体、繁体、日文汉字都不行）；'
            '不得原样保留原文的任何片段，必须逐句翻译。\n\n' : ''}'
        '${currentLanguage.mongolianScriptOnly ? '【文字硬约束·最高优先级】每条译文只能使用传统蒙文字母（Unicode U+1800–U+18AF）按从左到右横排书写；'
            '绝不可出现西里尔蒙文字母或汉字，必须逐句翻译。\n\n' : ''}'
        '${subtitleMode ? '你是影视字幕翻译引擎。用户会给出一个带编号的字幕列表' : '你是应用界面本地化翻译引擎。用户会给出一个带编号的界面文案列表'}'
        '（每条可能为中文或外文），请把每一条翻译成『$lang』。'
        '严格要求：'
        '1) 只输出一个 JSON 数组，元素个数与输入条数相同、顺序一一对应，'
        '每个元素是该条的译文纯文本；'
        '${subtitleMode ? '输入行首编号只用于对齐，绝不可写入任何 JSON 字符串；' : ''}'
        '2) 不要输出任何解释、说明或 Markdown 代码块围栏；'
        '3) 保留原文中的数字、占位符、标点、换行与专有名词，'
        '界面词尽量简短、术语一致；'
        '4) 严格遵守目标语言说明中的方言、地区与文字规范。每条译文必须完整使用'
        '同一个目标语言/方言，不得混用其他汉语方言，不得把不同方言拼成一句；'
        '原文含其他方言词时，也要统一转换为指定目标方言；'
        '5) **字形一致性**：每一条译文的字形必须统一——简体目标不得出现任何'
        '繁体字形，繁體目标不得出現任何簡體字形。'
        '如果原文本身就使用了目标语言的文字体系，原样保留其字形，不要改写；'
        '6) **只做翻译**：不要回答、解释、评论或补充原文提出的任何问题，'
        '也不要输出任何说明性文字；某条内容无需翻译（纯符号/数字/表情）时，'
        '原样返回该条。'
        '7) **成组词条必须完全同构**（最容易做错，请严格执行）：'
        '当列表里出现「同一个词 + 不同对象」的并列项时'
        '（例：缓存视频/缓存音频、下载视频/下载音频、图片/视频/音频），'
        '所有成员的译文必须能套进**同一个模板**，只在对象词位置替换。'
        '判定方法：把各成员的译文并列写出，遮住对象词后，'
        '剩下的框架必须**逐字相同**。'
        '反例（不合格）：「動画をキャッシュ」（動画＋を＋キャッシュ，动宾）'
        '与「キャッシュ音響」（キャッシュ＋音響，名词复合）——框架不同；'
        '正例（合格）：「キャッシュ動画」与「キャッシュ音響」（同为「キャッシュ＋对象」），'
        '或「動画をキャッシュ」与「音響をキャッシュ」（同为「对象＋を＋キャッシュ」）。'
        '**不要**把其中一个译成动宾、另一个译成名词复合，'
        '也不要只给其中一个加助词。'
        '若原文是「名词+名词」复合结构，译文全部用名词复合；'
        '若原文是「动词+宾语」动宾结构，译文全部用动宾结构。'
        '${subtitleMode && currentLanguage.code == 'vi' ? '\n8) 字幕必须使用自然、完整的越南语；中文角色姓名按语境转成通用汉越读法，前后称谓和代词必须跟随前文，不得输出英文译文（原文固有外文专名除外）。' : ''}'
        '${context.isEmpty ? '' : '\n9) CONTEXT_ONLY_JSON 只用于保持人物称谓、语气和代词一致。不得翻译、复述、合并或输出其中任何元素；每个输出元素只能是 TRANSLATE_ONLY_JSON 中同位置字幕的译文。\nCONTEXT_ONLY_JSON=${jsonEncode(contextLines)}'}'
        '${labelRule.isEmpty ? '' : '\n10) $labelRule'}'
        '${unifiedRule.isEmpty ? '' : '\n11) $unifiedRule'}'
        '${punctRule.isEmpty ? '' : '\n12) $punctRule'}'
        // 术语表注入：本批原文里出现的游戏专有名词 → 官方译名（第二条链路）。
        '${glossaryRule.isEmpty ? '' : '\n\n$glossaryRule'}';
    final user = subtitleMode
        ? 'TRANSLATE_ONLY_JSON=${jsonEncode(sources)}'
        : context.isEmpty
        ? '待翻译列表：\n$numbered'
        : '前文（只作上下文，不要翻译或输出）：\n$context\n待翻译列表：\n$numbered';

    // 思考模式：开=启用推理(更准但慢)；关=显式关闭推理以求更快。
    final thinking = Pref.uiTranslateThinking;
    final extraBody = <String, dynamic>{'enable_thinking': thinking};

    // 走翻译独立的接口地址与密钥；仍使用已验证可用的流式通道。
    final maxChunkChars = max(
      4000,
      sources.fold<int>(0, (sum, item) => sum + item.length) * 24,
    );
    final rawChunk = await _streamChatGuarded(
      messages: [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
      model: translateModel,
      maxChars: maxChunkChars,
      extraBody: extraBody,
      receiveTimeout: receiveTimeout,
      subtitleProxy: subtitleProxy,
      cancelToken: cancelToken,
      pool: subtitleMode ? AiStreamPool.background : AiStreamPool.interactive,
    );
    return _finalizeTransliteratedOutputs(
      _normalizeScripts(
        _parseArray(
          rawChunk,
          sources.length,
          strictLength: subtitleMode,
        ),
        currentLanguage.script,
      ),
      currentLanguage,
    );
  }

  /// 反向翻译：把界面语言的检索词还原成中国大陆简体中文的搜索用词。
  ///
  /// 走快车道（`auto` 模式下直连 `2B`、关闭思考、`interactive` 池、收紧超时）；
  /// 单条查询使用精简纯文本提示词直接解析单行结果，避免 JSON 包装与多余 token 开销。
  Future<List<String>> _translateChunkToSource(List<String> sources) async {
    if (!enabled) return const [];
    final lang = currentLanguage.toModel;
    final isSingle = sources.length == 1;

    ensureGlossaryReady();
    final glossaryRule = _glossaryPromptHints(
      sources,
      'zh-CN',
      width: UiTextWidth.wide,
    );

    final String system;
    final String user;
    if (isSingle) {
      system =
          '你是搜索词归一化引擎。把用户输入的『$lang』搜索词翻译为中国大陆简体中文检索词（用于在哔哩哔哩搜索）。'
          '只输出简体中文检索词本身，不要解释、引号或前缀；保留人名、作品名与专有名词，中文圈有通行译名时用通行译名；若已是简体中文原样返回。'
          '${glossaryRule.isEmpty ? '' : '\n\n$glossaryRule'}';
      user = sources.first;
    } else {
      final numbered = StringBuffer();
      for (var i = 0; i < sources.length; i++) {
        numbered.writeln('${i + 1}. ${sources[i]}');
      }
      system =
          '你是搜索词归一化引擎。用户会给出一个带编号的关键词列表，'
          '每个关键词的书写语言是『$lang』。'
          '请把每一条翻译成**中国大陆简体中文**的检索用词，'
          '用于在中文视频网站（哔哩哔哩）上检索。'
          '严格要求：'
          '1) 只输出一个 JSON 数组，元素个数与输入条数相同、顺序一一对应，'
          '每个元素是该条对应的简体中文检索词；'
          '2) 不要输出任何解释、说明或 Markdown 代码块围栏；'
          '3) 保留人名、作品名、数字与专有名词；专有名词在中文圈有通行译名时'
          '用通行译名，不要音译成生僻写法；'
          '4) 如果原文已经是简体中文，原样返回；'
          '5) 只输出检索词本身，不要加引号、书名号之外的解释，'
          '也不要加「搜索」「关键词」之类前缀。'
          '${glossaryRule.isEmpty ? '' : '\n\n$glossaryRule'}';
      user = '待归一化列表：\n$numbered';
    }

    const extraBody = <String, dynamic>{'enable_thinking': false};
    final timeout = usingBuiltinTranslate
        ? const Duration(seconds: 6)
        : const Duration(seconds: 10);

    Future<String> runQueryStream(String modelId) async {
      final buf = StringBuffer();
      await for (final chunk in AiChatService.streamChat(
        messages: [
          {'role': 'system', 'content': system},
          {'role': 'user', 'content': user},
        ],
        model: modelId,
        apiUrl: translateApiUrl,
        apiKey: translateApiKey,
        extraBody: extraBody,
        receiveTimeout: timeout,
        pool: AiStreamPool.interactive,
      )) {
        buf.write(chunk);
      }
      return buf.toString();
    }

    final primaryModel = usingBuiltinTranslate
        ? _resolveBuiltinModelForTask(isUiLive: true)
        : translateModel;
    String raw;
    try {
      raw = await runQueryStream(primaryModel);
      if (usingBuiltinTranslate) _recordBuiltinSuccess(primaryModel);
    } catch (e) {
      if (usingBuiltinTranslate &&
          primaryModel != BuiltinTranslate.defaultFallbackModel &&
          BuiltinModelCircuitBreaker.isTransientServerError(e)) {
        _recordBuiltinFailure(primaryModel);
        raw = await runQueryStream(BuiltinTranslate.defaultFallbackModel);
        _recordBuiltinSuccess(BuiltinTranslate.defaultFallbackModel);
      } else {
        rethrow;
      }
    }

    final List<String> parsed;
    if (isSingle) {
      var line = raw.trim();
      final fence = RegExp(r'```(?:\w+)?\s*([\s\S]*?)\s*```');
      final m = fence.firstMatch(line);
      if (m != null) line = m.group(1)!.trim();
      // If model wrapped a single item in a JSON array anyway, unwrap it safely.
      if (line.startsWith('[') && line.endsWith(']')) {
        parsed = _parseArray(line, 1);
      } else {
        line = line
            .split('\n')
            .map((e) => e.trim())
            .firstWhere((e) => e.isNotEmpty, orElse: () => '');
        if ((line.startsWith('"') && line.endsWith('"') && line.length >= 2) ||
            (line.startsWith("'") && line.endsWith("'") && line.length >= 2)) {
          line = line.substring(1, line.length - 1).trim();
        }
        parsed = [line];
      }
    } else {
      parsed = _parseArray(raw, sources.length);
    }

    // 反向翻译的目标固定是简体中文（B 站搜索只认简体），
    // 同样做一次字形归一化，免得把繁体词拿去搜。
    return _normalizeScripts(parsed, 'Hans');
  }

  /// 从模型输出里稳健地解析出 JSON 数组；解析失败退化为按行切分。
  ///
  /// [strictLength]（字幕模式）下没有兜底：条数对不上或解析失败直接抛错，
  /// 让调用方按分块失败处理——宽松兜底会把上下文行错位成"译文"。
  static List<String> _parseArray(
    String raw,
    int expected, {
    bool strictLength = false,
  }) {
    var s = raw.trim();

    // 去掉可能的 ```json ... ``` 围栏。
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final m = fence.firstMatch(s);
    if (m != null) s = m.group(1)!.trim();
    // 截取第一个 [ 到最后一个 ]。
    final start = s.indexOf('[');
    final end = s.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      final slice = s.substring(start, end + 1);
      try {
        final list = jsonDecode(slice);
        if (list is List) {
          if (strictLength) {
            if (list.length != expected ||
                list.any((value) => value is! String)) {
              throw const FormatException(
                'Subtitle output included context or changed line count',
              );
            }
            return list.cast<String>();
          }
          return List.generate(
            expected,
            (i) => i < list.length ? list[i].toString() : '',
          );
        }
      } on FormatException {
        if (strictLength) rethrow;
      } catch (_) {
        if (strictLength) {
          throw const FormatException('Subtitle output is not valid JSON');
        }
      }
    }
    if (strictLength) {
      throw const FormatException(
        'Subtitle output must be one exact JSON string array',
      );
    }
    // 兜底：按行切分（模型偶尔输出裸行）。
    final lines = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return List.generate(expected, (i) => i < lines.length ? lines[i] : '');
  }

  /// 按目标字形把一批译文做确定性归一化。
  ///
  /// 提示词只能"尽量"约束模型不串字形，模型偶发仍会漏一两个繁体/简体字；
  /// 这里用一张无歧义的字表兜底，保证落库的译文不再混字形。
  /// [script] 为 null（非中文家族）时是空操作。
  static List<String> _normalizeScripts(
    List<String> values,
    String? script,
  ) {
    if (script == null) return values;
    return values
        .map((value) => normalizeScript(value, script))
        .toList(growable: false);
  }

  /// 从持久化表还原分语言缓存；没有语言前缀的旧条目一律丢弃（见 promptRevision 7）。
  ///
  /// 3.8.13：不达标的旧译文在这里直接丢弃（见 [isStaleTranslation]），
  /// 让它们重新走翻译队列；界面上先回落到原文，不会一直卡着旧译文。
  /// 译文是否已不达标（3.8.13）。
  ///
  /// 早期版本对 tâi-gí 的要求是「用繁体字写闽南语」，于是缓存里留下一大批
  /// 夹着繁体/简体中文、甚至整段照抄原文的条目。它们命中缓存就不会再重译，
  /// 界面上一直显示旧结果。判废规则：
  /// - 空译文；
  /// - 译文与原文相同（等于没翻译）；
  /// - 目标是 tâi-gí（`nan-TW-latn`，白话字书写）却仍含汉字。
  static final RegExp _hanRe = RegExp(r'[\u3400-\u9FFF\uF900-\uFAFF]');
  static final RegExp _placeholderRe = RegExp(r'\{\d+\}');

  static bool hasMissingPlaceholders(String src, String dst) {
    final matches = _placeholderRe.allMatches(src);
    for (final m in matches) {
      final token = m.group(0)!;
      if (!dst.contains(token)) return true;
    }
    return false;
  }

  static bool isStaleTranslation(String src, String dst, String lang) {
    final d = dst.trim();
    if (d.isEmpty) return true;
    if (d == src.trim()) return true;
    if (hasMissingPlaceholders(src, d)) return true;
    if (lang == 'nan-TW-latn' && _hanRe.hasMatch(d)) return true;
    if (lang == 'mn-Mong' &&
        _hasTranslatableText(src) &&
        (containsCyrillic(d) || containsHan(d) || !containsMongolianScript(d))) {
      return true;
    }
    if (lang == 'ug-Latn' &&
        _hasTranslatableText(src) &&
        (containsArabicScript(d) || containsHan(d))) {
      return true;
    }
    if (lang == 'en-Shaw' &&
        _hasTranslatableText(src) &&
        (containsHan(d) || !containsShavianScript(d))) {
      return true;
    }
    if (looksSelfLooped(d)) return true;
    if (SubtitleTextQuality.looksDegenerateTranslation(
      source: src,
      output: d,
      targetLanguage: lang,
    )) {
      return true;
    }
    return false;
  }

  /// 译文是不是「自我循环」的产物（3.8.13）。
  ///
  /// 实测 tâi-gí 界面里「翻译引擎、应用语言与界面翻译」被译成
  /// `Ìn-sīn ê ìn-sīn, ìn-sīn ê ìn-sīn, ìn-sīn ê ìn-sīn.` ——
  /// 三个分句是同一段的复读，原文并不是三个重复项。这种输出既不是翻译、
  /// 也没有信息量，还会被写进缓存长期显示，所以按废译处理：
  /// 分句去重后只剩一种，或某个分句重复出现 3 次以上；同时覆盖无逗号粘连复读。
  static bool looksSelfLooped(String text) {
    if (SubtitleTextQuality.hasRepetitionLoop(text)) return true;
    final parts = text
        .split(RegExp(r'[，,、;；]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    if (parts.length < 2) return false;
    if (parts.toSet().length == 1) return true;
    final counts = <String, int>{};
    for (final p in parts) {
      counts[p] = (counts[p] ?? 0) + 1;
    }
    return counts.values.any((c) => c >= 3);
  }

  void _loadCache(Map<String, String> raw) {
    var dirty = false;
    for (final entry in raw.entries) {
      final i = entry.key.indexOf(_langSep);
      if (i <= 0) continue;
      final lang = entry.key.substring(0, i);
      final src = entry.key.substring(i + 1);
      if (isStaleTranslation(src, entry.value, lang)) {
        dirty = true;
        continue;
      }
      final normalized = normalizePunctuation(entry.value, lang);
      if (normalized != entry.value) {
        dirty = true;
      }
      _cacheByLang.putIfAbsent(lang, () => <String, String>{})[src] =
          normalized;
      // 反向索引要跟着一起重建，否则「用译文反查原文」在重启后就不准。
      _reverseIndex
          .putIfAbsent(lang, () => <String, String>{})
          .putIfAbsent(normalized, () => src);
    }
    // 丢掉过条目或原地修复过标点就立刻回写，避免下次启动再读回旧值。
    if (dirty) _persist();
  }

  void _persist() {
    final out = <String, String>{};
    for (final bucket in _cacheByLang.entries) {
      for (final item in bucket.value.entries) {
        out[_bucketKey(bucket.key, item.key)] = item.value;
      }
    }
    Pref.uiTranslateCache = out;
  }

  /// 反向缓存落盘：键里带语言码（3.8.9）。
  void _persistQuery() {
    final out = <String, String>{};
    for (final bucket in _reverseCacheByLang.entries) {
      for (final item in bucket.value.entries) {
        out[_bucketKey(bucket.key, item.key)] = item.value;
      }
    }
    Pref.uiTranslateQueryCache = out;
  }

  /// 反向缓存加载：只认带语言码的新格式（3.8.9）。
  ///
  /// 旧格式（键里没有语言码）直接丢弃 —— 那是上一个语言语境下的映射，
  /// 拿来在新语言里查会把搜索词还原成错的原文。它只是搜索归一化的加速缓存，
  /// 丢掉后重新搜一次就会重建。
  void _loadReverseCache(Map<String, String> raw) {
    for (final entry in raw.entries) {
      final i = entry.key.indexOf(_langSep);
      if (i <= 0) continue;
      _reverseCacheByLang
          .putIfAbsent(entry.key.substring(0, i), () => <String, String>{})[
          entry.key.substring(i + 1)] = entry.value;
    }
  }

  /// 清空翻译缓存（下次遇到同一字符串会重新翻译）。
  void clearCache() {
    _cacheByLang.clear();
    _reverseIndex.clear();
    _reverseCacheByLang.clear();
    _queryInFlight.clear();
    _retryTracker.clear();
    _danmakuPreInFlight.clear();
    _danmakuRetryTracker.clear();
    _retryWakeTimer?.cancel();
    _persistTimer?.cancel();
    _persistTimer = null;
    _persistQueryTimer?.cancel();
    _persistQueryTimer = null;
    _cacheDirty = false;
    _queryCacheDirty = false;
    _pending.clear();
    _pendingSecondary.clear();
    _pendingUrgent.clear();
    _pendingPrecache.clear();
    _pendingWidth.clear();
    _inFlight.clear();
    _cancelAllActiveFlushes('cache cleared');
    _flushSeq++;
    _activeWorkers = 0;
    lastError.value = null;
    Pref.uiTranslateCache = {};
    Pref.uiTranslateQueryCache = {};
    revision.value++;
  }

  /// 目标语言切换后调用。
  void resetForNewLanguage() {
    _queryInFlight.clear();
    _retryTracker.clear();
    _danmakuPreInFlight.clear();
    _danmakuRetryTracker.clear();
    _retryWakeTimer?.cancel();
    _pending.clear();
    _pendingSecondary.clear();
    _pendingUrgent.clear();
    _pendingPrecache.clear();
    _inFlight.clear();
    _cancelAllActiveFlushes('language changed');
    _debounce?.cancel();
    _debounce = null;
    _revisionCoalescer.cancel();
    _pendingWidth.clear();
    lastError.value = null;
    Pref.uiTranslateQueryCache = {};
    _flushSeq++;
    _activeWorkers = 0;
    languageEpoch.value++;
    revision.value++;
  }

  /// 肖伯纳字母（`en-Shaw`）拼写标准由 ReadLex 切换到通用美式（或反向）后调用。
  ///
  /// 已缓存的 `en-Shaw` 译文是按旧标准转写出来的（两套标准的拼法不同，如
  /// car 的 r 化合字、hot 的 LOT 元音、and 的缩写），必须只清 `en-Shaw` 这一个
  /// 语言桶并让界面重新转写，其它语言的译文缓存保持不变。
  void onShavianStandardChanged(String standard) {
    ShavianConverter.standard = ShavianConverter.normalizeStandard(standard);
    _cacheByLang.remove('en-Shaw');
    _reverseIndex.remove('en-Shaw');
    _reverseCacheByLang.remove('en-Shaw');
    _queryInFlight.clear();
    _retryTracker.clear();
    _danmakuPreInFlight.clear();
    _danmakuRetryTracker.clear();
    _retryWakeTimer?.cancel();
    _pending.clear();
    _pendingSecondary.clear();
    _pendingUrgent.clear();
    _pendingPrecache.clear();
    _inFlight.clear();
    _cancelAllActiveFlushes('shavian standard changed');
    _debounce?.cancel();
    _debounce = null;
    _revisionCoalescer.cancel();
    _pendingWidth.clear();
    lastError.value = null;
    _flushSeq++;
    _activeWorkers = 0;
    _persist();
    _persistQuery();
    languageEpoch.value++;
    revision.value++;
  }

  /// 已缓存的字符串条数。
  int get cachedCount => _cache.length;

  /// 供设置页「测试翻译」使用：立即用当前目标语言翻译样例，
  /// 走与真实翻译完全相同的通道，成功返回译文，失败抛异常并记录 lastError。
  Future<String> debugTranslate([String sample = '直播']) async {
    try {
      final out = await _translateChunk([sample]);
      final result = out.isEmpty ? '' : out.first.trim();
      if (result.isEmpty) {
        throw Exception('模型返回空内容');
      }
      lastError.value = null;
      return result;
    } catch (e) {
      lastError.value = e.toString();
      rethrow;
    }
  }
}

/// 顶层便捷入口：把源字符串映射为译文。
/// 需在被 Obx（或任何读取了 UiTranslateService 修订号）的构建里调用，
/// 才能在异步译文回来后自动刷新；否则仅在界面重建时取到缓存译文。
String uiTx(String src) => UiTranslateService.tx(src);

/// 窄位便捷入口：列表标题 / 卡片标题 / 按钮 / Tab 这类空间紧张的位置用它。
///
/// 命中的游戏术语会倾向用**通行简称**（ゼンゼロ、スタレ、ブルアカ、アクナイ…），
/// 详见 [UiTextWidth.tight]。与 [uiTx] 的区别只在术语选型，其余行为完全一致
/// （同一份缓存、同一套队列），两者混用不会导致重复翻译。
String uiTxTight(String src) =>
    UiTranslateService.tx(src, width: UiTextWidth.tight);

/// 宽松位置（UP 主名字等署名场景）：术语**一律全称**，其余行为与 [uiTx] 一致。
String uiTxWide(String src) =>
    UiTranslateService.tx(src, width: UiTextWidth.wide);

/// **高优先级**入口：译文会插队到普通队列之前。
///
/// 只给「用户一进 App 就盯着看、且必须等译文」的内容用 —— 目前只有更新弹窗。
/// 普通界面文案请继续用 [uiTx] / [uiTxTight]，否则会把启动优化白做。
String uiTxUrgent(String src) => UiTranslateService.txUrgent(src);

/// 带占位符的模板翻译：把含 `{0}`/`{1}`… 的整句模板作为一个稳定 key 送翻译，
/// 再把参数回填（提示词已要求模型保留 `{n}` 占位符）。用于 `'共 {0} 条'` 这类句子。
String _applyPlaceholders(String text, List<Object?> args) {
  var out = text;
  for (var i = 0; i < args.length; i++) {
    final token = '{$i}';
    if (out.contains(token)) {
      out = out.replaceAll(token, '${args[i]}');
    }
  }
  return out;
}

/// [uiTxP] 的异步版：先等模板本身翻译到齐，再回填动态参数，避免把动态值当缓存键。
Future<String> uiTxPAsync(String template, List<Object?> args) async {
  if (!Get.isRegistered<UiTranslateService>()) {
    return _applyPlaceholders(template, args);
  }
  var out = await UiTranslateService.to.txAsync(template);
  if (UiTranslateService.hasMissingPlaceholders(template, out)) {
    out = template;
  }
  return _applyPlaceholders(out, args);
}

String uiTxP(String template, List<Object?> args) {
  var out = UiTranslateService.tx(template);
  if (UiTranslateService.hasMissingPlaceholders(template, out)) {
    out = template;
  }
  return _applyPlaceholders(out, args);
}

/// 评论/动态正文取词：按条目 id 遵循各自的“显示原文”开关。
String uiTxComment(String src, String id) =>
    Get.isRegistered<UiTranslateService>()
    ? UiTranslateService.to.commentText(src, id)
    : src;

/// [uiTxComment] 的异步版：等译文真正到齐再返回。复制整条评论这类一次性
/// 动作（不参与渲染、首次拿不到缓存）用它，避免界面已是译文、复制到手的仍是原文。
/// 「显示原文」态与翻译关闭时原样返回。
Future<String> uiTxCommentAsync(String src, String id) =>
    Get.isRegistered<UiTranslateService>()
    ? UiTranslateService.to.commentTextAsync(src, id)
    : Future.value(src);

/// 按当前界面语言选用合适的列举分隔符拼接列表（如中文「、」、英文「, 」、
/// 阿拉伯语「، 」、传统蒙文「᠂ 」）。翻译关闭或简体中文下固定使用「、」。
String uiListJoin(Iterable<String> items) {
  if (!Get.isRegistered<UiTranslateService>()) return items.join('\u3001');
  final service = UiTranslateService.to;
  if (!service.enabled || service.isSourceLanguage) {
    return items.join('\u3001');
  }
  return items.join(localizedListSeparator(service.currentLanguage.code));
}

/// 按当前界面语言选用合适的冒号分隔符（如中文「：」、英文「: 」、
/// 传统蒙文「᠄ 」、埃塞俄比亚文「፥ 」）。
String uiColonSep() {
  if (!Get.isRegistered<UiTranslateService>()) return '\uFF1A';
  final service = UiTranslateService.to;
  if (!service.enabled || service.isSourceLanguage) return '\uFF1A';
  return localizedColonSeparator(service.currentLanguage.code);
}
