import 'package:PiliPlus/common/design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:PiliPlus/services/ai_chat/ai_chat_service.dart';
import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

class AiSettingController extends GetxController {
  final enableAiChat = true.obs;
  final apiUrl = ''.obs;
  final apiKey = ''.obs;
  final model = ''.obs;
  final modelList = <String>[].obs;
  final isLoadingModels = false.obs;
  final templates = <AiPromptTemplate>[].obs;

  // --- AI 界面翻译（使用独立 API）---
  final uiTranslateEnabled = false.obs;
  final videoTitleFull = Pref.videoTitleFull.obs;
  final uiTranslateProvider = TranslateProvider.builtin.obs;
  final uiTranslateBuiltinModel = BuiltinTranslateModel.auto.obs;
  final uiTranslateLang = 'zh-CN'.obs;
  /// 肖伯纳字母（en-Shaw）拼写标准：`'readlex'`（默认，左侧）／`'ga'`（通用美式，右侧）。
  final shavianStandard = 'readlex'.obs;
  final translateApiUrl = ''.obs;
  final translateApiKey = ''.obs;
  final translateModel = ''.obs;
  final translateModelList = <String>[].obs;
  final isLoadingTranslateModels = false.obs;
  final thinking = false.obs;

  late final TextEditingController apiUrlCtl;
  late final TextEditingController apiKeyCtl;
  late final TextEditingController modelCtl;
  late final TextEditingController translateApiUrlCtl;
  late final TextEditingController translateApiKeyCtl;
  late final TextEditingController translateModelCtl;

  @override
  void onInit() {
    super.onInit();
    enableAiChat.value = Pref.enableAiChat;
    apiUrl.value = Pref.aiApiUrl;
    apiKey.value = Pref.aiApiKey;
    model.value = Pref.aiModel;
    apiUrlCtl = TextEditingController(text: apiUrl.value);
    apiKeyCtl = TextEditingController(text: apiKey.value);
    modelCtl = TextEditingController(text: model.value);
    templates.value = AiChatService.getTemplates();
    uiTranslateEnabled.value = Pref.uiTranslateEnabled;
    videoTitleFull.value = Pref.videoTitleFull;
    uiTranslateProvider.value = Pref.uiTranslateProvider;
    uiTranslateBuiltinModel.value = Pref.uiTranslateBuiltinModel;
    uiTranslateLang.value = Pref.uiTranslateLang;
    shavianStandard.value = Pref.uiTranslateShavianStandard;

    translateApiUrl.value = Pref.uiTranslateApiUrl;
    translateApiKey.value = Pref.uiTranslateApiKey;
    translateModel.value = Pref.uiTranslateModel;
    thinking.value = Pref.uiTranslateThinking;
    translateApiUrlCtl = TextEditingController(text: translateApiUrl.value);
    translateApiKeyCtl = TextEditingController(text: translateApiKey.value);
    translateModelCtl = TextEditingController(text: translateModel.value);
    _loadCachedModels();
  }

  @override
  void onClose() {
    apiUrlCtl.dispose();
    apiKeyCtl.dispose();
    modelCtl.dispose();
    translateApiUrlCtl.dispose();
    translateApiKeyCtl.dispose();
    translateModelCtl.dispose();
    super.onClose();
  }

  void _loadCachedModels() {
    final cacheTime = Pref.aiModelListCacheTime;
    final now = DateTime.now().millisecondsSinceEpoch;
    // Cache valid for 1 hour
    if (now - cacheTime < 3600000) {
      modelList.value = Pref.aiModelListCache;
    }
  }

  Future<void> fetchModels() async {
    isLoadingModels.value = true;
    try {
      final models = await AiChatService.fetchModels();
      modelList.value = models;
      Pref.aiModelListCache = models;
      Pref.aiModelListCacheTime = DateTime.now().millisecondsSinceEpoch;
      if (models.isEmpty) {
        SmartDialog.showToast(uiTx('未获取到模型列表，请检查 API 配置'));
      }
    } catch (e) {
      SmartDialog.showToast(uiTxP('获取模型列表失败: {0}', [e]));
    } finally {
      isLoadingModels.value = false;
    }
  }

  void saveApiUrl(String value) {
    apiUrl.value = value;
    Pref.aiApiUrl = value;
  }

  void saveApiKey(String value) {
    apiKey.value = value;
    Pref.aiApiKey = value;
  }

  void saveModel(String value) {
    model.value = value;
    if (modelCtl.text != value) {
      modelCtl.text = value;
    }
    Pref.aiModel = value;
  }

  /// 这些目标语言的译文长度与简体原文接近，默认不需要多行标题；
  /// 其余语言（尤其外语，含 Tâi-gí / nan-TW-latn）译文通常更长，默认展开多行。
  /// 注意：这里只决定**默认值**，用户随时可在「标题完全显示」手动调整并生效。
  static const _compactTitleLangs = <String>{
    'zh-CN', // 简体中文（原文语言）
    'zh-TW', // 繁體中文
    'yue-Hant', // 粤语
    'wuu-Hans', // 简体吴语
    'wuu-Hant', // 繁體吳語
    'nan-TW', // 台湾闽南语
  };

  bool get _defaultVideoTitleFull =>
      uiTranslateEnabled.value &&
      !_compactTitleLangs.contains(uiTranslateLang.value);

  void saveUiTranslateEnabled(bool value) {
    // 打开翻译后按目标语言给「标题完全显示」一个默认值：中文/方言类默认关（2 行），
    // 其余语言默认开（多行留余量）；用户之后仍可手动调整，按钮始终生效。
    final nextTitleFull =
        value && !_compactTitleLangs.contains(uiTranslateLang.value);
    Pref.videoTitleFull = nextTitleFull;
    videoTitleFull.value = nextTitleFull;
    if (uiTranslateEnabled.value == value) return;
    uiTranslateEnabled.value = value;
    Pref.uiTranslateEnabled = value;
    // 延後重型術語索引建立、預熱與整樹刷新，讓兩個開關的滑動動畫在同一幀流暢完成。
    AppTransitionScheduler.scheduleAppUpdate(
      delay: const Duration(milliseconds: 260),
      beforeUpdate: () {
        if (Get.isRegistered<UiTranslateService>()) {
          final service = UiTranslateService.to;
          if (value) {
            Future<void>.microtask(UiTranslateService.ensureGlossaryReady);
            service.prewarm();
          } else {
            service.revision.value++;
          }
        }
      },
    );
  }

  void saveVideoTitleFull(bool value) {
    if (videoTitleFull.value == value) return;
    videoTitleFull.value = value;
    Pref.videoTitleFull = value;
    AppTransitionScheduler.scheduleAppUpdate(
      delay: const Duration(milliseconds: 220),
    );
  }

  void saveTranslateModel(String value) {
    translateModel.value = value;
    Pref.uiTranslateModel = value;
  }

  void saveThinking(bool value) {
    thinking.value = value;
    Pref.uiTranslateThinking = value;
  }

  void saveTranslateApiUrl(String value) {
    translateApiUrl.value = value;
    Pref.uiTranslateApiUrl = value;
  }

  void saveTranslateApiKey(String value) {
    translateApiKey.value = value;
    Pref.uiTranslateApiKey = value;
  }

  Future<void> fetchTranslateModels() async {
    if (translateApiUrl.value.trim().isEmpty) {
      SmartDialog.showToast(uiTx('请先填写翻译接口地址'));
      return;
    }
    isLoadingTranslateModels.value = true;
    try {
      final models = await AiChatService.fetchModels(
        apiUrl: translateApiUrl.value,
        apiKey: translateApiKey.value,
      );
      translateModelList.value = models;
      if (models.isEmpty) SmartDialog.showToast(uiTx('未获取到模型列表，请检查地址/Key'));
    } catch (e) {
      SmartDialog.showToast(uiTxP('获取翻译模型失败: {0}', [e]));
    } finally {
      isLoadingTranslateModels.value = false;
    }
  }

  /// 切换翻译引擎。
  ///
  /// **必须清缓存**：换了引擎（比如从官方模型切到你自己更强的模型）后，
  /// 不清就会继续命中旧译文，用户以为没生效。
  void saveUiTranslateProvider(TranslateProvider value) {
    if (uiTranslateProvider.value == value) return;
    uiTranslateProvider.value = value;
    Pref.uiTranslateProvider = value;
    if (Get.isRegistered<UiTranslateService>()) {
      // 换引擎必须整表清空：译文缓存按语言分桶后 resetForNewLanguage 不再清译文，
      // 而换引擎后继续命中旧译文正是「用户以为没生效」的原因（见上）。
      UiTranslateService.to.clearCache();
      // 3.8.9：弹幕翻译开关按**新引擎**重算默认值。以前它只在服务构造时算一次，
      // 于是「自备 API（默认关）→ 内置官方模型（应该默认开）」之后它仍然是关的，
      // 用户得自己再开一次。
      UiTranslateService.to.danmakuTranslate.value =
          UiTranslateService.usingBuiltinTranslate;
      UiTranslateService.to.onBuiltinModelPreferenceChanged();
      UiTranslateService.to.prewarm();
    }
  }

  /// 切换内置官方模型档位（不清空译文缓存）。
  void saveUiTranslateBuiltinModel(BuiltinTranslateModel value) {
    if (uiTranslateBuiltinModel.value == value) return;
    uiTranslateBuiltinModel.value = value;
    Pref.uiTranslateBuiltinModel = value;
    if (Get.isRegistered<UiTranslateService>()) {
      UiTranslateService.to.onBuiltinModelPreferenceChanged();
    }
  }

  void saveUiTranslateLang(String value) {
    final prev = uiTranslateLang.value;
    if (prev == value) return;
    uiTranslateLang.value = value;
    Pref.uiTranslateLang = value;
    // 切换目标语言时重算「标题完全显示」的默认值（用户之后仍可手动调整）。
    final nextTitleFull = _defaultVideoTitleFull;
    Pref.videoTitleFull = nextTitleFull;
    videoTitleFull.value = nextTitleFull;
    // 系统默认字体下，主题回退字体列表按是否使用 mn-Mong / en-Shaw 决定是否附加。
    if (Pref.appFontFamily == null &&
        (prev == 'mn-Mong' ||
            value == 'mn-Mong' ||
            prev == 'en-Shaw' ||
            value == 'en-Shaw')) {
      Get.updateMyAppTheme();
    }
    if (Get.isRegistered<UiTranslateService>()) {
      UiTranslateService.to.resetForNewLanguage();
      UiTranslateService.to.prewarm();
    }
    // 3.9.2：顺序很重要。`revision++` 只是把监听者标脏，真正的重建发生在
    // 下一帧；以前紧接着同步调 forceAppUpdate，有些页面会在标脏之前就重建完，
    // 于是仍旧渲染上一门语言的译文，而且之后不会再被顶掉。
    // 放到下一帧，保证「先标脏、再重建」。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.forceAppUpdate();
    });
  }

  /// 切换肖伯纳字母（`en-Shaw`）拼写标准：ReadLex（左侧，默认）／通用美式（右侧）。
  ///
  /// 两套标准拼法不同，切换后只清除 `en-Shaw` 的缓存并在下一帧整树刷新，
  /// 让界面上的萧伯纳字母译文按新标准重新转写。
  void saveShavianStandard(String value) {
    final next = value == 'ga' ? 'ga' : 'readlex';
    if (shavianStandard.value == next) return;
    shavianStandard.value = next;
    Pref.uiTranslateShavianStandard = next;
    if (Get.isRegistered<UiTranslateService>()) {
      final service = UiTranslateService.to
        ..onShavianStandardChanged(next);
      if (service.enabled && service.currentLanguage.code == 'en-Shaw') {
        service.prewarm();
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.forceAppUpdate();
    });
  }

  void clearTranslateCache() {
    if (Get.isRegistered<UiTranslateService>()) {
      UiTranslateService.to.clearCache();
    } else {
      Pref.uiTranslateCache = {};
    }
    SmartDialog.showToast(uiTx('已清空界面翻译缓存'));
  }

  final isTesting = false.obs;

  Future<void> testTranslate() async {
    if (!Get.isRegistered<UiTranslateService>()) {
      SmartDialog.showToast(uiTx('翻译服务未就绪'));
      return;
    }
    // **必须看引擎解析后的值，不能直接读 Pref.uiTranslateApiUrl / Model**：
    // 那两项是「自备 API」专用的输入框内容，选内置引擎时用户根本没填过、必然为空，
    // 于是选了官方模型也会被拦下来提示「请先配置」。
    if (UiTranslateService.translateApiUrl.isEmpty ||
        UiTranslateService.translateModel.isEmpty) {
      SmartDialog.showToast(uiTx('请先配置「界面翻译」的接口地址并选择翻译模型'));
      return;
    }
    isTesting.value = true;
    try {
      // 只有简体中文是"原文语言"（不翻译）；其它语言（含繁體中文/粤语/吴语/
      // 闽南语）都要真翻，所以样例用中文，才能验证 简体原文 → 目标语言 这条链路
      final isSource = UiTranslateService.to.isSourceLanguage;
      final sample = isSource ? 'Hello world' : '直播';
      final out = await UiTranslateService.to.debugTranslate(sample);
      SmartDialog.showToast(uiTxP('测试成功：{0} → {1}', [sample, out]));
    } catch (e) {
      SmartDialog.showToast(uiTxP('测试失败：{0}', [e]));
    } finally {
      isTesting.value = false;
    }
  }

  void addTemplate(String name, String prompt) {
    templates.add(AiPromptTemplate(name: name, prompt: prompt));
    _saveTemplates();
  }

  void updateTemplate(int index, String name, String prompt) {
    templates[index] = AiPromptTemplate(name: name, prompt: prompt);
    templates.refresh();
    _saveTemplates();
  }

  void deleteTemplate(int index) {
    templates.removeAt(index);
    _saveTemplates();
  }

  void reorderTemplate(int oldIndex, int newIndex) {
    final item = templates.removeAt(oldIndex);
    templates.insert(newIndex, item);
    _saveTemplates();
  }

  void restoreDefaults() {
    templates.value = List.from(AiChatService.defaultTemplates);
    _saveTemplates();
  }

  void _saveTemplates() {
    AiChatService.saveTemplates(templates);
  }
}
