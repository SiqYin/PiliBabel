import 'package:PiliPlus/services/ui_translate/rich_text_merge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<String> merge(
    List<RichSegment<String>> segments,
    String Function(String src) translate, {
    int maxPlaceholders = RichTextTranslationMerger.defaultMaxPlaceholders,
  }) =>
      RichTextTranslationMerger.mergeAndTranslate<String, String>(
        segments,
        translate: translate,
        buildText: (t) => t,
        buildToken: (tok) => '<$tok>',
        maxPlaceholders: maxPlaceholders,
      );

  group('RichTextTranslationMerger', () {
    test('0 段可译文本（纯表情/标点）不触发翻译且原样保留', () {
      var calls = 0;
      final out = merge(
        const [
          RichTokenSegment('e1'),
          RichTextSegment('  ...  '),
          RichTokenSegment('e2'),
        ],
        (src) {
          calls++;
          return src;
        },
      );
      expect(calls, 0);
      expect(out, ['<e1>', '  ...  ', '<e2>']);
    });

    test('1 段可译文本 + 首尾表情仅调用 1 次且不带占位符', () {
      final asked = <String>[];
      final out = merge(
        const [
          RichTokenSegment('e1'),
          RichTextSegment('你好'),
          RichTextSegment('世界'),
          RichTokenSegment('e2'),
        ],
        (src) {
          asked.add(src);
          return 'こんにちは世界';
        },
      );
      expect(asked, ['你好世界']);
      expect(out, ['<e1>', 'こんにちは世界', '<e2>']);
    });

    test('多段可译文本合并为单模板并支持目标语序重排', () {
      final asked = <String>[];
      final out = merge(
        const [
          RichTextSegment('今天看到'),
          RichTokenSegment('@UP'),
          RichTextSegment('发了新视频'),
          RichTokenSegment('doge'),
          RichTextSegment('真不错'),
        ],
        (src) {
          asked.add(src);
          // 模拟目标语言将 {1} 与 {0} 调换顺序
          return 'Really nice {1} new video from {0}!';
        },
      );
      expect(asked, ['今天看到{0}发了新视频{1}真不错']);
      expect(out, ['Really nice ', '<doge>', ' new video from ', '<@UP>', '!']);
    });

    test('连续多个内联组件折叠为单个占位符', () {
      final asked = <String>[];
      final out = merge(
        const [
          RichTextSegment('前面'),
          RichTokenSegment('e1'),
          RichTokenSegment('e2'),
          RichTokenSegment('e3'),
          RichTextSegment('后面'),
        ],
        (src) {
          asked.add(src);
          return src.replaceAll('前面', 'FRONT').replaceAll('后面', 'BACK');
        },
      );
      expect(asked, ['前面{0}后面']);
      expect(out, ['FRONT', '<e1>', '<e2>', '<e3>', 'BACK']);
    });

    test('原文自带字面量占位符时安全退回逐段翻译', () {
      final asked = <String>[];
      final out = merge(
        const [
          RichTextSegment('模板 {0} 测试'),
          RichTokenSegment('e1'),
          RichTextSegment('结尾'),
        ],
        (src) {
          asked.add(src);
          return '[$src]';
        },
      );
      expect(asked, ['模板 {0} 测试', '结尾']);
      expect(out, ['[模板 {0} 测试]', '<e1>', '[结尾]']);
    });

    test('模型丢弃或重复占位符时回退原顺序切片，不丢不重组件', () {
      final dropped = merge(
        const [
          RichTextSegment('甲'),
          RichTokenSegment('tok0'),
          RichTextSegment('乙'),
        ],
        (_) => '丢了占位符',
      );
      expect(dropped, ['甲', '<tok0>', '乙']);

      final duplicated = merge(
        const [
          RichTextSegment('甲'),
          RichTokenSegment('tok0'),
          RichTextSegment('乙'),
        ],
        (_) => '{0} 重复 {0}',
      );
      expect(duplicated, ['甲', '<tok0>', '乙']);
    });

    test('RichBreakSegment 块级边界隔离上下段落，不跨图重排', () {
      final asked = <String>[];
      final out = merge(
        const [
          RichTextSegment('图前'),
          RichTokenSegment('e1'),
          RichTextSegment('句子'),
          RichBreakSegment('GRID'),
          RichTextSegment('图后'),
          RichTokenSegment('e2'),
          RichTextSegment('补充'),
        ],
        (src) {
          asked.add(src);
          return 'T:$src';
        },
      );
      expect(asked, ['图前{0}句子', '图后{0}补充']);
      expect(out, ['T:图前', '<e1>', '句子', '<GRID>', 'T:图后', '<e2>', '补充']);
    });

    test('RichBreakSegment 搭配混合加粗/链接与普通文本时各自独立合段并支持重排', () {
      final asked = <String>[];
      final out = merge(
        const [
          RichTextSegment('请看'),
          RichTokenSegment('bold_term'),
          RichTextSegment('的说明'),
          RichBreakSegment('IMG_GRID'),
          RichTextSegment('点击'),
          RichTokenSegment('link_here'),
          RichTextSegment('查看详情'),
        ],
        (src) {
          asked.add(src);
          if (src == '请看{0}的说明') return 'Read {0} guide';
          if (src == '点击{0}查看详情') return 'Details at {0}!';
          return src;
        },
      );
      expect(asked, ['请看{0}的说明', '点击{0}查看详情']);
      expect(
        out,
        ['Read ', '<bold_term>', ' guide', '<IMG_GRID>', 'Details at ', '<link_here>', '!'],
      );
    });

    test('超过 maxPlaceholders 自动分块且不丢失任何节点', () {
      final segments = <RichSegment<String>>[];
      for (var i = 0; i < 6; i++) {
        segments.add(RichTextSegment('段$i'));
        if (i < 5) segments.add(RichTokenSegment('e$i'));
      }
      final asked = <String>[];
      final out = merge(
        segments,
        (src) {
          asked.add(src);
          return src;
        },
        maxPlaceholders: 2,
      );
      expect(asked, ['段0{0}段1{1}段2', '段3{0}段4{1}段5']);
      expect(
        out,
        ['段0', '<e0>', '段1', '<e1>', '段2', '<e2>', '段3', '<e3>', '段4', '<e4>', '段5'],
      );
    });
  });
}
