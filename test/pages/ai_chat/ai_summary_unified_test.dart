import 'dart:io';

import 'package:PiliPlus/common/design/bubble_segmented.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/data.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/model_result.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/outline.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/part_outline.dart';
import 'package:PiliPlus/pages/ai_chat/controller.dart';
import 'package:PiliPlus/pages/ai_chat/models.dart';
import 'package:PiliPlus/pages/ai_chat/view.dart';
import 'package:PiliPlus/pages/video/ai_conclusion/view.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

AiConclusionResult _sampleResult() => AiConclusionResult(
  summary: '这是一段视频总结',
  outline: [
    Outline(
      title: '第一部分',
      partOutline: [
        PartOutline(timestamp: 65, content: '开场介绍'),
      ],
    ),
  ],
);

void main() {
  late Directory tmpDir;

  setUpAll(() async {
    tmpDir = await Directory('.dart_tool').createTemp('ai-summary-test-');
    Hive.init(tmpDir.path);
    GStorage.setting = await Hive.openBox('setting');
  });

  tearDownAll(() async {
    await Hive.close();
    if (tmpDir.existsSync()) {
      tmpDir.deleteSync(recursive: true);
    }
  });

  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(Get.reset);

  group('AiChatController unified official summary state machine', () {
    test('resolveInitialMode picks official only when unconfigured and empty', () {
      expect(
        AiChatController.resolveInitialMode(
          isCustomConfigured: false,
          hasChatMessages: false,
        ),
        AiSummaryMode.official,
      );
      expect(
        AiChatController.resolveInitialMode(
          isCustomConfigured: true,
          hasChatMessages: false,
        ),
        AiSummaryMode.custom,
      );
      expect(
        AiChatController.resolveInitialMode(
          isCustomConfigured: false,
          hasChatMessages: true,
        ),
        AiSummaryMode.custom,
      );
    });

    test('handles notLoggedIn, success, caching, clearChatMessagesOnly and clearMessages', () async {
      var calls = 0;
      var loggedIn = false;
      final ctl = Get.put(
        AiChatController(
          heroTag: 'test_hero',
          isLoggedInChecker: () => loggedIn,
          customApiChecker: () => false,
          videoMetaProvider: () => (bvid: 'BV1test', cid: 12345, upMid: 1),
          officialFetcher: ({required bvid, required cid, upMid}) async {
            calls++;
            return Success(AiConclusionData(modelResult: _sampleResult()));
          },
        ),
        tag: 'test_hero',
      )..prepareOnOpen();
      await Future<void>.delayed(Duration.zero);
      expect(ctl.activeMode.value, AiSummaryMode.official);
      expect(ctl.officialState.value, AiOfficialSummaryState.notLoggedIn);
      expect(calls, 0);

      loggedIn = true;
      await ctl.fetchOfficialSummary(force: true);
      expect(ctl.officialState.value, AiOfficialSummaryState.success);
      expect(ctl.officialResult.value?.summary, '这是一段视频总结');
      expect(calls, 1);

      // Cached when not forced
      await ctl.fetchOfficialSummary();
      expect(calls, 1);

      // Clearing chat messages only preserves official summary
      ctl.messages.add(ChatMessage(role: 'user', content: 'hi'));
      ctl.clearChatMessagesOnly();
      expect(ctl.messages, isEmpty);
      expect(ctl.officialState.value, AiOfficialSummaryState.success);
      expect(ctl.officialResult.value, isNotNull);

      // Full clearMessages resets everything (on video switch)
      ctl.clearMessages();
      expect(ctl.officialState.value, AiOfficialSummaryState.idle);
      expect(ctl.officialResult.value, isNull);
    });

    test('maps processing, unsupported, and error states accurately', () async {
      LoadingState<AiConclusionData> nextRes = const Error(null, code: 1);
      final ctl = Get.put(
        AiChatController(
          heroTag: 'test_states',
          isLoggedInChecker: () => true,
          customApiChecker: () => false,
          videoMetaProvider: () => (bvid: 'BV1state', cid: 1, upMid: null),
          officialFetcher: ({required bvid, required cid, upMid}) async =>
              nextRes,
        ),
        tag: 'test_states',
      );

      await ctl.fetchOfficialSummary(force: true);
      expect(ctl.officialState.value, AiOfficialSummaryState.processing);

      nextRes = Success(AiConclusionData(modelResult: AiConclusionResult()));
      await ctl.fetchOfficialSummary(force: true);
      expect(ctl.officialState.value, AiOfficialSummaryState.unsupported);

      nextRes = const Error(null, code: -1);
      await ctl.fetchOfficialSummary(force: true);
      expect(ctl.officialState.value, AiOfficialSummaryState.unsupported);

      nextRes = const Error('网络错误');
      await ctl.fetchOfficialSummary(force: true);
      expect(ctl.officialState.value, AiOfficialSummaryState.error);
      expect(ctl.officialErrorMsg.value, '网络错误');
    });
  });

  group('AiConclusionPanel', () {
    test('formatPlainText formats summary and outline cleanly', () {
      final text = AiConclusionPanel.formatPlainText(_sampleResult());
      expect(text, contains('这是一段视频总结'));
      expect(text, contains('第一部分'));
      expect(text, contains('01:05 开场介绍'));
    });

    testWidgets('renders summary, outline, and triggers onSeek on timestamp tap', (
      tester,
    ) async {
      Duration? seeked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => AiConclusionPanel.buildContent(
                context,
                Theme.of(context),
                _sampleResult(),
                onSeek: (d) => seeked = d,
              ),
            ),
          ),
        ),
      );

      expect(find.text('这是一段视频总结'), findsOneWidget);
      expect(find.text('第一部分'), findsOneWidget);
      expect(find.textContaining('01:05'), findsOneWidget);
      expect(find.textContaining('开场介绍'), findsOneWidget);

      // Find the timestamp TextSpan inside RichText and trigger its recognizer.
      TextSpan? tsSpan;
      for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
        final root = rich.text;
        if (root is TextSpan) {
          root.visitChildren((child) {
            if (child is TextSpan && child.text == '01:05') {
              tsSpan = child;
              return false;
            }
            return true;
          });
        }
        if (tsSpan != null) break;
      }
      expect(tsSpan, isNotNull);
      expect(tsSpan!.recognizer, isNotNull);
      (tsSpan!.recognizer as dynamic).onTap();
      expect(seeked, const Duration(seconds: 65));
    });
  });

  group('AiChatPage unified dual-mode UI', () {
    testWidgets('opens on official summary and switches to custom onboarding', (
      tester,
    ) async {
      Get.put(
        AiChatController(
          heroTag: 'ui_hero',
          isLoggedInChecker: () => true,
          customApiChecker: () => false,
          videoMetaProvider: () => (bvid: 'BV1ui', cid: 99, upMid: 1),
          officialFetcher: ({required bvid, required cid, upMid}) async =>
              Success(AiConclusionData(modelResult: _sampleResult())),
        ),
        tag: 'ui_hero',
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: AiChatPage(heroTag: 'ui_hero'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AI 视频总结'), findsOneWidget);
      expect(
        find.byType(BubbleSegmentedControl<AiSummaryMode>),
        findsOneWidget,
      );
      expect(find.text('这是一段视频总结'), findsOneWidget);
      expect(find.text('去配置'), findsOneWidget);

      await tester.tap(find.text('AI 对话'));
      await tester.pumpAndSettle();

      expect(find.text('配置自定义 AI 接口'), findsOneWidget);
      expect(find.text('前往配置'), findsOneWidget);
      expect(find.text('先使用 B 站官方免费总结'), findsOneWidget);
    });
  });
}
