import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/services/ui_translate/game_glossary.dart';
import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'pili-glossary-matcher-test-',
    );
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    UiTranslateService.warmGlossaryForTest();
  });

  setUp(() {
    Pref.uiTranslateEnabled = true;
    Pref.uiTranslateProvider = TranslateProvider.builtin;
    Pref.uiTranslateLang = 'ja';
    Pref.glossaryDisabledTables = <String>{};
  });

  tearDown(() {
    Pref.uiTranslateEnabled = false;
    Pref.uiTranslateLang = 'zh-CN';
    Pref.glossaryDisabledTables = <String>{};
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('2 字专有名词与重叠保护（阿芙）', () {
    test('带游戏名的句子命中 阿芙 → フウ', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['白银之城 阿芙技能演示'],
        'ja',
      );
      expect(hints, contains('「阿芙」→「フウ」'));
    });

    test('不带游戏名的句子也能命中专有名词 阿芙 → フウ', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['阿芙技能演示'],
        'ja',
      );
      expect(hints, contains('「阿芙」→「フウ」'));
    });

    test('最长不重叠匹配：阿芙洛狄忒 不误拆出 阿芙 → フウ', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['阿芙洛狄忒登场'],
        'ja',
      );
      expect(hints, isNot(contains('「阿芙」→「フウ」')));
    });
  });

  group('跨游戏对义冲突消歧', () {
    test('白银之城 超导 → 電界共振；原神 超导 → 超電導；无语境不强套', () {
      final sp = UiTranslateService.glossaryPromptHintsForTest(
        const ['白银之城 超导机制'],
        'ja',
      );
      expect(sp, contains('「超导」→「電界共振」'));

      final gi = UiTranslateService.glossaryPromptHintsForTest(
        const ['原神 超导反应'],
        'ja',
      );
      expect(gi, contains('「超导」→「超電導」'));

      final none = UiTranslateService.glossaryPromptHintsForTest(
        const ['室温超导论文'],
        'ja',
      );
      expect(none, isNot(contains('電界共振')));
      expect(none, isNot(contains('超電導')));
    });

    test('绝区零 凯撒 → シーザー；明日方舟 爱丽丝 → アイリス / 芙蓉 → ハイビスカス', () {
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['绝区零 凯撒配队'],
          'ja',
        ),
        contains('「凯撒」→「シーザー」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['明日方舟 爱丽丝精二'],
          'ja',
        ),
        contains('「爱丽丝」→「アイリス」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['明日方舟 芙蓉皮肤'],
          'ja',
        ),
        contains('「芙蓉」→「ハイビスカス」'),
      );
    });

    test('contextHint 传播游戏语境', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['超导反应很强'],
        'ja',
        contextHint: '白银之城 实机演示',
      );
      expect(hints, contains('「超导」→「電界共振」'));
    });

    test('胜出词条缺失目标语言译文时回退到有效候选（卡夫卡 → カフカ）', () {
      expect(
        UiTranslateService.glossaryTranslationForTest('卡夫卡', 'ja'),
        'カフカ',
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['卡夫卡实战攻略'],
          'ja',
        ),
        contains('「卡夫卡」→「カフカ」'),
      );
    });
  });

  group('日常词 / UI 词守卫与 1 字角色门控', () {
    test('无游戏语境时拦截 复制/取消/医生/真理/樱花/苹果', () {
      for (final w in const ['复制', '取消', '医生', '真理', '樱花', '苹果']) {
        expect(
          UiTranslateService.glossaryTranslationForTest(w, 'ja'),
          isNull,
          reason: '$w 不应在无语境时被强套为游戏术语',
        );
        expect(
          UiTranslateService.glossaryPromptHintsForTest(['测试$w按钮'], 'ja'),
          isNot(contains('「$w」→')),
          reason: '$w 不应在无语境时被注入提示词',
        );
      }
    });

    test('有对应游戏语境时解锁 医生/真理/樱花', () {
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['明日方舟 医生登场'],
          'ja',
        ),
        contains('「医生」→「Doc」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['明日方舟 真理评测'],
          'ja',
        ),
        contains('「真理」→「イースチナ」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['妮姬 樱花皮肤'],
          'ja',
        ),
        contains('「樱花」→「サクラ」'),
      );
    });

    test('1 字角色仅在游戏语境 + 非 CJK 边界下触发', () {
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['【鸣潮】椿 技能演示'],
          'ja',
        ),
        contains('「椿」→「ツバキ」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['【鸣潮】空间裂缝'],
          'ja',
        ),
        isNot(contains('「空」→')),
      );
    });
  });

  group('数据清理、归一化、词边界与长文本', () {
    test('Ruby / Wiki 脏标记已彻底清理', () {
      expect(
        UiTranslateService.glossaryTranslationForTest('三月七', 'ja'),
        '三月なのか',
      );
      expect(
        UiTranslateService.glossaryTranslationForTest('丹恒', 'ja'),
        '丹恒',
      );
      expect(
        UiTranslateService.glossaryTranslationForTest('银狼', 'ja'),
        '銀狼',
      );
      expect(
        UiTranslateService.glossaryTranslationForTest('刃', 'ja'),
        '刃',
      );
      expect(
        UiTranslateService.glossaryTranslationForTest('今汐', 'ja'),
        '今汐',
      );
      expect(kGlossaryManifest.containsKey('ananta'), isTrue);
      expect(
        UiTranslateService.glossaryTranslationForTest('爱琳', 'zh-TW'),
        '愛琳',
      );
    });

    test('中点统一与外层引号剥离', () {
      expect(
        UiTranslateService.glossaryTranslationForTest('阿芙·女仆', 'ja'),
        'フウ',
      );
      expect(
        UiTranslateService.glossaryTranslationForTest('阿芙・女仆', 'ja'),
        'フウ',
      );
      expect(
        UiTranslateService.glossaryTranslationForTest('乔克力老大', 'ja'),
        '「ボス・チョコタス」',
      );
    });

    test('纯 ASCII 形态（含 ≥5 字母）强制整词边界', () {
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['Genshin chamber guide'],
          'ja',
        ),
        isNot(contains('アンバー')),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['malice in wonderland'],
          'ja',
        ),
        isNot(contains('アリス')),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['stronger together'],
          'ja',
        ),
        isNot(contains('大壮')),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['Genshin Amber guide'],
          'ja',
        ),
        contains('「Amber」→「アンバー」'),
      );
    });

    test('超过 200 字符的长文本仍注入术语', () {
      final longText = '${'今天天气真不错。' * 40}白银之城 阿芙技能演示${'非常精彩。' * 30}';
      expect(longText.length, greaterThan(200));
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        [longText],
        'ja',
      );
      expect(hints, contains('「阿芙」→「フウ」'));
    });

    test('同形无变化词条不生成冗余提示（如日语中的 原神 → 原神）', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['原神の新バージョン'],
        'ja',
      );
      expect(hints, isNot(contains('「原神」→「原神」')));
    });
  });

  group('生命周期与搜索词术语反查', () {
    test('rebuildGlossaryIndex 后索引立即保持就绪', () {
      UiTranslateService.rebuildGlossaryIndex();
      expect(UiTranslateService.glossaryReady, isTrue);
      expect(
        UiTranslateService.glossaryTranslationForTest('阿芙', 'ja'),
        'フウ',
      );
    });

    test('translateQuery 零延迟反查术语译名（フウ → 阿芙）', () async {
      final service = UiTranslateService();
      expect(await service.translateQuery('フウ'), '阿芙');
      expect(await service.translateQuery('ゼンゼロ'), '绝区零');
    });
  });

  group('Phase B：日常 2 字词补防、繁体回退、批内共享语境与清单对齐', () {
    test('无游戏语境时不劫持 皇帝/四月/砂糖；有语境时正常解锁', () {
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['秦始皇是第一位皇帝'],
          'ja',
        ),
        isNot(contains('「皇帝」→')),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['四月新番推荐'],
          'ja',
        ),
        isNot(contains('「四月」→')),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['做蛋糕放点砂糖'],
          'ja',
        ),
        isNot(contains('「砂糖」→')),
      );

      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['赛马娘 皇帝攻略'],
          'ja',
        ),
        contains('「皇帝」→「シンボリルドルフ」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['原神 砂糖配队'],
          'ja',
        ),
        contains('「砂糖」→「スクロース」'),
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['明日方舟 四月精二'],
          'ja',
        ),
        contains('「四月」→「エイプリル」'),
      );
    });

    test('繁体中文源文本匹配仅含 zh-CN 的词条（伊索爾德 → イゾルデ）', () {
      expect(
        UiTranslateService.glossaryTranslationForTest('伊索爾德', 'ja'),
        'イゾルデ',
      );
      expect(
        UiTranslateService.glossaryPromptHintsForTest(
          const ['伊索爾德技能演示'],
          'ja',
        ),
        contains('「伊索爾德」→「イゾルデ」'),
      );
    });

    test('sharedBatchContext: true 在同一批字幕/弹幕内传播游戏语境', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['欢迎来到白银之城', '超导反应很强'],
        'ja',
        sharedBatchContext: true,
      );
      expect(hints, contains('「超导」→「電界共振」'));
    });

    test('docs/glossary-manifest.json 与 kGlossaryManifest 20 款作品完全一致', () {
      final file = File('docs/glossary-manifest.json');
      expect(file.existsSync(), isTrue);
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final games = (data['games'] as Map<String, dynamic>).keys.toSet();
      expect(games, equals(kGlossaryManifest.keys.toSet()));
      expect(games.length, 20);
      expect(games.contains('ananta'), isTrue);
    });
  });

  group('前缀位掩码与单遍扫描性能及边界回归', () {
    test('500 字以上中英混合长评论准确命中且耗时远低于 50ms', () {
      const longMixed =
          '说实话这个版本更新的内容真的非常丰富，从开服玩到现在，不管是白银之城的阿芙还是原神的芙宁娜、那维莱特，'
          '还有崩坏星穹铁道的卡夫卡、黄泉、流萤，以及绝区零的星见雅、安比、猫又，每个角色的剧情塑造都很有深度。'
          '特别是这次活动的关卡设计，前面几关用常规配队就能轻松过，后面高难本需要仔细考虑元素反应比如超导、融化、蒸发，'
          '还要注意队伍的充能循环和圣遗物词条搭配。另外顺便提一下，平时看视频的时候如果弹幕太多或者字幕加载太慢，'
          '建议把缓冲区调大一点，同时检查一下网络连接和CDN节点。总的来说这次更新诚意满满，期待后续的更多角色和主线剧情！'
          '再来一段补充说明：The gameplay mechanics in Genshin Impact, Honkai: Star Rail, Zenless Zone Zero, and Wuthering Waves '
          'combine fast-paced action with deep team synergy and elemental combos across different regions and bosses.';
      expect(longMixed.length, greaterThan(350));
      // 预热一次
      UiTranslateService.glossaryPromptHintsForTest(const [longMixed], 'ja');
      final sw = Stopwatch()..start();
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const [longMixed],
        'ja',
      );
      sw.stop();
      expect(hints, contains('「阿芙」→「フウ」'));
      expect(hints, contains('「卡夫卡」→「カフカ」'));
      expect(hints, contains('「芙宁娜」→「フリーナ」'));
      expect(sw.elapsedMilliseconds, lessThan(50));
    });

    test('混合 ASCII+CJK 词条（11th原典 / 天童Kei）与 ASCII 词边界准确匹配', () {
      final mixHints = UiTranslateService.glossaryPromptHintsForTest(
        const ['蓝档天童Kei剧情与崩坏3 11th原典评测'],
        'ja',
      );
      expect(mixHints, contains('「天童Kei」→「天童ケイ」'));

      final boundaryBad = UiTranslateService.glossaryPromptHintsForTest(
        const ['I checked banner details for Silverlight'],
        'ja',
      );
      expect(boundaryBad, isNot(contains('「ba」→')));
    });

    test('sharedBatchContext 单遍扫描下仍正确阻挡长词误拆并传播游戏语境', () {
      final hints = UiTranslateService.glossaryPromptHintsForTest(
        const ['白银之城与阿芙洛狄忒登场', '这里触发超导反应', '阿芙真可爱'],
        'ja',
        sharedBatchContext: true,
      );
      expect(hints, contains('「超导」→「電界共振」'));
      expect(hints, contains('「阿芙」→「フウ」'));
      // 第一句里的阿芙洛狄忒不应被拆出阿芙，但第三句独立出现的阿芙必须命中
      final onlyAphrodite = UiTranslateService.glossaryPromptHintsForTest(
        const ['阿芙洛狄忒登场', '白银之城'],
        'ja',
        sharedBatchContext: true,
      );
      expect(onlyAphrodite, isNot(contains('「阿芙」→')));
    });
  });
}
