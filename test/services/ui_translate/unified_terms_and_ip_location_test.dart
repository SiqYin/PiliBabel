import 'dart:typed_data';

import 'package:PiliPlus/pages/setting/ui_translate/view.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/unified_terms.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
  });

  tearDownAll(() async {
    Get.reset();
    await GStorage.setting.close();
  });

  setUp(() async {
    await GStorage.setting.clear();
    await GStorage.setting.put(SettingBoxKey.uiTranslateEnabled, true);
    await GStorage.setting.put(SettingBoxKey.uiTranslateUnifiedTerms, true);
    Get.reset();
  });

  group('unified_terms parsing & short region normalization', () {
    test('parseIpLocation handles fullwidth/ASCII colons and non-IP text', () {
      final p1 = parseIpLocation('IP属地：中国香港');
      expect(p1, isNotNull);
      expect(p1!.label, 'IP属地');
      expect(p1.separator, '：');
      expect(p1.normalizedRegion, '香港');

      final p2 = parseIpLocation('IP 属地: 美利坚合众国 ');
      expect(p2, isNotNull);
      expect(p2!.label, 'IP属地');
      expect(p2.separator, ':');
      expect(p2.normalizedRegion, '美国');

      expect(parseIpLocation('这是一条普通评论'), isNull);
      expect(parseIpLocation('IP地址查询'), isNull);
    });

    test('normalizeIpRegion simplifies HK/MO/TW and verbose official country names', () {
      expect(normalizeIpRegion('中国香港'), '香港');
      expect(normalizeIpRegion('中国香港特别行政区'), '香港');
      expect(normalizeIpRegion('香港特别行政区'), '香港');
      expect(normalizeIpRegion('中国澳门'), '澳门');
      expect(normalizeIpRegion('中国澳门特别行政区'), '澳门');
      expect(normalizeIpRegion('中国台湾'), '台湾');
      expect(normalizeIpRegion('中国台湾省'), '台湾');
      expect(normalizeIpRegion('台湾省'), '台湾');
      expect(normalizeIpRegion('美利坚合众国'), '美国');
      expect(normalizeIpRegion('大不列颠及北爱尔兰联合王国'), '英国');
      expect(normalizeIpRegion('阿拉伯联合酋长国'), '阿联酋');
      expect(normalizeIpRegion('俄罗斯联邦'), '俄罗斯');
      expect(normalizeIpRegion('法兰西共和国'), '法国');
      expect(normalizeIpRegion('德意志联邦共和国'), '德国');
      expect(normalizeIpRegion('印度尼西亚'), '印尼');
    });

    test('buildUnifiedTermsPromptRule reflects switch state accurately', () {
      final both = buildUnifiedTermsPromptRule(
        unifiedTermsEnabled: true,
        hasIpLocation: true,
      );
      expect(both, contains('特定术语统一'));
      expect(both, contains('IP属地简称规则'));
      expect(both, contains('香港、澳门、台湾'));

      final ipOnly = buildUnifiedTermsPromptRule(
        unifiedTermsEnabled: false,
        hasIpLocation: true,
      );
      expect(ipOnly, isNot(contains('特定术语统一')));
      expect(ipOnly, contains('IP属地简称规则'));

      final none = buildUnifiedTermsPromptRule(
        unifiedTermsEnabled: false,
        hasIpLocation: false,
      );
      expect(none, isEmpty);
    });
  });

  group('UiTranslateService unified IP location & setting integration', () {
    test('unifies IP location prefix & shortens HK/MO/TW/countries in ja/en/ko/zh-Hant', () {
      final svc = Get.put(UiTranslateService());

      // Japanese
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'ja');
      expect(UiTranslateService.tx('IP属地：广东'), 'IP所在地：広東');
      expect(UiTranslateService.tx('IP属地：北京'), 'IP所在地：北京');
      expect(UiTranslateService.tx('IP属地：上海'), 'IP所在地：上海');
      expect(UiTranslateService.tx('IP属地：中国香港'), 'IP所在地：香港');
      expect(UiTranslateService.tx('IP属地：中国澳门'), 'IP所在地：マカオ');
      expect(UiTranslateService.tx('IP属地：中国台湾'), 'IP所在地：台湾');
      expect(UiTranslateService.tx('IP属地：美利坚合众国'), 'IP所在地：アメリカ');
      expect(UiTranslateService.tx('IP属地：大不列颠及北爱尔兰联合王国'), 'IP所在地：イギリス');
      expect(UiTranslateService.tx('IP属地：阿拉伯联合酋长国'), 'IP所在地：UAE');

      // English
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'en');
      expect(UiTranslateService.tx('IP属地：广东'), 'IP Location: Guangdong');
      expect(UiTranslateService.tx('IP属地：中国香港'), 'IP Location: Hong Kong');
      expect(UiTranslateService.tx('IP属地：中国澳门'), 'IP Location: Macau');
      expect(UiTranslateService.tx('IP属地：中国台湾'), 'IP Location: Taiwan');
      expect(UiTranslateService.tx('IP属地：美国'), 'IP Location: US');
      expect(UiTranslateService.tx('IP属地：英国'), 'IP Location: UK');
      expect(UiTranslateService.tx('IP属地：阿拉伯联合酋长国'), 'IP Location: UAE');

      // Korean
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'ko');
      expect(UiTranslateService.tx('IP属地：中国香港'), 'IP 위치: 홍콩');
      expect(UiTranslateService.tx('IP属地：中国澳门'), 'IP 위치: 마카오');
      expect(UiTranslateService.tx('IP属地：中国台湾'), 'IP 위치: 대만');
      expect(UiTranslateService.tx('IP属地：美国'), 'IP 위치: 미국');

      // Traditional Chinese
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'zh-TW');
      expect(UiTranslateService.tx('IP属地：中国香港'), 'IP屬地：香港');
      expect(UiTranslateService.tx('IP属地：中国澳门'), 'IP屬地：澳門');
      expect(UiTranslateService.tx('IP属地：中国台湾'), 'IP屬地：台灣');
      expect(UiTranslateService.tx('IP属地：阿拉伯联合酋长国'), 'IP屬地：阿聯酋');

      // Verify `svc` is registered cleanly.
      expect(svc, same(UiTranslateService.to));
    });

    test('for uncurated language shares single IP属地 prefix key and keeps normalization when off', () {
      final svc = Get.put(UiTranslateService());
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'isl-latn');

      // With unified terms ON, IP属地：广东 & IP属地：北京 share the single 'IP属地' prefix.
      final a = UiTranslateService.tx('IP属地：广东');
      final b = UiTranslateService.tx('IP属地：北京');
      expect(a, 'IP属地: 广东');
      expect(b, 'IP属地: 北京');

      // With unified terms OFF, HK/MO/TW simplification still applies (Item 4).
      Pref.uiTranslateUnifiedTerms = false;
      final beforeRev = svc.revision.value;
      svc.onUnifiedTermsSettingChanged();
      expect(svc.revision.value, greaterThan(beforeRev));

      final simplified = UiTranslateService.tx('IP属地：中国香港');
      expect(simplified, 'IP属地：香港');
    });

    testWidgets('UiTranslateSettingPage renders and persists unified terms switch', (
      tester,
    ) async {
      Get.put(UiTranslateService());
      expect(Pref.uiTranslateUnifiedTerms, isTrue);

      await tester.pumpWidget(
        const MaterialApp(
          home: UiTranslateSettingPage(showAppBar: false),
        ),
      );
      await tester.pumpAndSettle();

      final titleFinder = find.text('特定术语统一翻译');
      expect(titleFinder, findsOneWidget);

      await tester.ensureVisible(titleFinder);
      await tester.pumpAndSettle();
      await tester.tap(titleFinder);
      await tester.pumpAndSettle();
      expect(Pref.uiTranslateUnifiedTerms, isFalse);

      await tester.tap(titleFinder);
      await tester.pumpAndSettle();
      expect(Pref.uiTranslateUnifiedTerms, isTrue);

      // Drain UiTranslateService.onInit()'s 2s delayed auto-model probe timer.
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
