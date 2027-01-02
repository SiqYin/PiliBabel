import 'dart:io' show File;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_bridge.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class _FakeUiTranslateService extends GetxService
    with Fake
    implements UiTranslateService {
  @override
  final RxInt revision = 0.obs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(AppDesignConfig.resetForTest);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('PiliNara'), null);
    if (Get.isRegistered<UiTranslateService>()) {
      Get.delete<UiTranslateService>(force: true);
    }
  });

  test('AndroidManifest declares ShizukuProvider with required attributes', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:name="rikka.shizuku.ShizukuProvider"'));
    expect(manifest, contains('android:authorities="\${applicationId}.shizuku"'));
    expect(manifest, contains('android:enabled="true"'));
    expect(manifest, contains('android:exported="true"'));
    expect(manifest, contains('android:multiprocess="false"'));
    expect(
      manifest,
      contains('android:permission="android.permission.INTERACT_ACROSS_USERS_FULL"'),
    );
  });

  test('DownloadPage no longer auto-triggers official cache detection on entry', () {
    final viewSrc = File('lib/pages/download/view.dart').readAsStringSync();
    expect(viewSrc, isNot(contains('isAutoPrompt')));
    expect(viewSrc, isNot(contains('showOfficialCacheAutoPromptDialog')));

    final dialogSrc = File(
      'lib/pages/download/widgets/official_cache_migration_dialog.dart',
    ).readAsStringSync();
    expect(dialogSrc, isNot(contains('不再提示')));
    expect(dialogSrc, isNot(contains('showOfficialCacheAutoPromptDialog')));
  });

  test('OfficialCacheBridge.listTree propagates PlatformException for Shizuku and SAF', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('PiliNara'), (call) {
      throw PlatformException(
        code: 'OFFICIAL_CACHE_ERROR',
        message: 'Shizuku binder not alive',
      );
    });

    await expectLater(
      () => OfficialCacheBridge.listTree(
        accessMode: OfficialCacheAccessMode.shizuku,
        rootRef: '/storage/emulated/0/Android/data/tv.danmaku.bili/download',
      ),
      throwsA(isA<PlatformException>()),
    );
    await expectLater(
      () => OfficialCacheBridge.listTree(
        accessMode: OfficialCacheAccessMode.saf,
        rootRef: 'content://com.android.externalstorage.documents/tree/primary%3A',
      ),
      throwsA(isA<PlatformException>()),
    );
  });

  testWidgets(
    'StaticPopupMenuButton opens frosted glass menu below button without overlapping it',
    (tester) async {
      String? picked;
      final btnKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 120, right: 16),
                child: StaticPopupMenuButton<String>(
                  key: btnKey,
                  onSelected: (value) => picked = value,
                  itemBuilder: (_) => const [
                    PopupMenuItem<String>(value: 'detail', child: Text('View Detail')),
                    PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final buttonRect = tester.getRect(find.byKey(btnKey));
      await tester.tap(find.byKey(btnKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      // Verify real BackdropFilter frosted glass is active mid-expand.
      expect(find.byType(BackdropFilter), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('View Detail'), findsOneWidget);

      // Menu surface must NOT cover the 3-dot anchor button.
      final menuRect = tester.getRect(find.byType(BackdropFilter));
      expect(menuRect.overlaps(buttonRect), isFalse);
      expect(menuRect.top, greaterThanOrEqualTo(buttonRect.bottom + 5.0));

      // Tapping an item selects and closes smoothly.
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(picked, 'delete');
      expect(find.text('View Detail'), findsNothing);
    },
  );

  testWidgets(
    'showExpressiveDialog reactively rebuilds when UiTranslateService revision changes',
    (tester) async {
      final fakeTx = Get.put<UiTranslateService>(_FakeUiTranslateService());
      var label = '原始中文';

      await tester.pumpWidget(
        GetMaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  showExpressiveDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(title: Text(label)),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('原始中文'), findsOneWidget);

      label = 'Translated Text';
      fakeTx.revision.value++;
      await tester.pump();
      expect(find.text('Translated Text'), findsOneWidget);
    },
  );
}
