// 视频简介区稿件编号的显示规则：只显示一个编号，BV 号优先。
//
// 背景：3.8.12～3.10.27 视频页同时显示 BV 号与 av 号；3.10.28 起改成只保留
// 一个——绝大多数稿件显示 BV 号，只有确实没有 BV 号（接口未返回 bvid、
// 只剩 av 号的早期稿件）时才显示 av 号；已经分配到 BV 号的早期稿件同样
// 只显示 BV 号。
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IdUtils.videoIdLabel', () {
    test('有 BV 号时只返回 BV 号，不再附带 av 号', () {
      expect(IdUtils.videoIdLabel(bvid: 'BV17x411w7KC', aid: 170001), 'BV17x411w7KC');
    });

    test('BV 号上线前的早期稿件：只要已有 BV 号就显示 BV 号', () {
      // av2 是站内最早的稿件之一；bvid 由 av 号确定性编码得到，接口会返回。
      const aid = 2;
      final bv = IdUtils.av2bv(aid);
      expect(IdUtils.videoIdLabel(bvid: bv, aid: aid), bv);
    });

    test('确实没有 BV 号的稿件才退回 av 号', () {
      expect(IdUtils.videoIdLabel(bvid: null, aid: 2), 'av2');
    });

    test('bvid 为空白字符串时视同没有 BV 号', () {
      expect(IdUtils.videoIdLabel(bvid: '', aid: 170001), 'av170001');
      expect(IdUtils.videoIdLabel(bvid: '  ', aid: 170001), 'av170001');
    });

    test('BV 与 av 号都没有时不显示（返回 null）', () {
      expect(IdUtils.videoIdLabel(bvid: null, aid: null), isNull);
      expect(IdUtils.videoIdLabel(bvid: '', aid: null), isNull);
      expect(IdUtils.videoIdLabel(bvid: null, aid: 0), isNull);
    });
  });
}
