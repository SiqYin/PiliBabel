import 'dart:io';

import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pili-video-utils-test-');
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.localCache = await Hive.openBox('localCache');
  });

  setUp(() {
    VideoUtils.cdnService = CDNService.baseUrl;
    VideoUtils.customCDNUrl = null;
    VideoUtils.disableAudioCDN = false;
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('getCdnUrl custom host & akamai', () {
    const mirrorUrl =
        'https://upos-sz-mirrorcos.bilivideo.com/upgcxcode/12/34/video.m4s?e=1';

    test('custom host bypasses akamai enum semantics', () {
      VideoUtils.cdnService = CDNService.akamai;
      VideoUtils.customCDNUrl = 'custom.cdn.test';
      const akamaiUrl =
          'https://upos-hz-mirrorakam.akamaized.net/upgcxcode/12/34/video.m4s?os=akam';
      expect(
        VideoUtils.getCdnUrl([mirrorUrl, akamaiUrl]),
        'https://custom.cdn.test/upgcxcode/12/34/video.m4s?e=1',
      );
      VideoUtils.customCDNUrl = null;
      expect(
        VideoUtils.getCdnUrl(
          [mirrorUrl, akamaiUrl],
          customHost: 'probe.cdn.test',
        ),
        'https://probe.cdn.test/upgcxcode/12/34/video.m4s?e=1',
      );
    });
  });

  group('getCdnUrl mcdn port and fallback handling', () {
    const mcdnPortUrl =
        'https://xy1x2x3x4xy.mcdn.bilivideo.cn:4483/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=ali';
    const httpMcdnPortUrl =
        'http://xy1x2x3x4xy.mcdn.bilivideo.cn:4483/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=ali';
    const mcdnMirrorUrl =
        'https://upos-sz-mirrorcoso1.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=cos';
    const ipMcdnPortUrl =
        'https://114.114.114.114:4483/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn';

    test('strips non-standard port when replacing mcdn with builtin mirror', () {
      expect(
        VideoUtils.getCdnUrl(
          [mcdnPortUrl],
          defaultCDNService: CDNService.alib,
        ),
        'https://upos-sz-mirroralib.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=ali',
      );
    });

    test('strips non-standard port when backupUrl falls back to ali', () {
      expect(
        VideoUtils.getCdnUrl(
          [mcdnPortUrl],
          defaultCDNService: CDNService.backupUrl,
        ),
        'https://upos-sz-mirrorali.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=ali',
      );
    });

    test('strips non-standard port when replacing mcdn with custom host', () {
      expect(
        VideoUtils.getCdnUrl(
          [mcdnPortUrl],
          defaultCDNService: CDNService.backupUrl,
          customHost: 'cn-sh-ct-01-01.bilivideo.com',
        ),
        'https://cn-sh-ct-01-01.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=ali',
      );
    });

    test('normalizes http scheme and port to https default port', () {
      expect(
        VideoUtils.getCdnUrl(
          [httpMcdnPortUrl],
          defaultCDNService: CDNService.alib,
        ),
        'https://upos-sz-mirroralib.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=ali',
      );
      expect(
        VideoUtils.getCdnUrl(
          [ipMcdnPortUrl],
          defaultCDNService: CDNService.alib,
          customHost: 'cn-sh-ct-01-01.bilivideo.com',
        ),
        'https://upos-sz-mirroralib.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn',
      );
    });

    test('disableAudioCDN preserves original mcdn url including port', () {
      VideoUtils.disableAudioCDN = true;
      VideoUtils.customCDNUrl = 'cn-sh-ct-01-01.bilivideo.com';
      expect(
        VideoUtils.getCdnUrl(
          [mcdnPortUrl],
          defaultCDNService: CDNService.alib,
          isAudio: true,
        ),
        mcdnPortUrl,
      );
    });

    test('prefers mirror os=mcdn candidate regardless of order', () {
      const expected =
          'https://upos-sz-mirroralib.bilivideo.com/upgcxcode/72/61/44695816172/44695816172-1-30280.m4s?os=mcdn&og=cos';
      expect(
        VideoUtils.getCdnUrl(
          [mcdnMirrorUrl, mcdnPortUrl],
          defaultCDNService: CDNService.alib,
        ),
        expected,
      );
      expect(
        VideoUtils.getCdnUrl(
          [mcdnPortUrl, mcdnMirrorUrl],
          defaultCDNService: CDNService.alib,
        ),
        expected,
      );
    });

    const edgeTypeALr =
        'https://nqys06l.edge.mountaintoys.cn:4483/upgcxcode/08/52/44671895208/44671895208_qe1-1-30080.m4s'
        '?e=sig&deadline=1798047847&trid=0000ebee&os=mcdn&sche=lr&uparams=e,deadline,trid,os&upsig=abc';
    const edgeTypeARspull =
        'https://b-baaaz.edge.mountaintoys.cn:4483/upgcxcode/08/52/44671895208/44671895208_qe1-1-30080.m4s'
        '?e=sig&deadline=1798047847&trid=0000ebee&os=mcdn&sche=rspull&uparams=e,deadline,trid,os&upsig=abc';
    const edgeTypeBV1Resource =
        'https://xy120x222x159x49xy.edge.mountaintoys.cn:8082/v1/resource/upgcxcode/08/52/44671895208/44671895208_qe1-1-30280.m4s'
        '?e=sig%3D&deadline=1798047847&os=mcdn&sche=rspull&sign=fccd03&traceid=tr123&uparams=e%2Cdeadline%2Ctrid%2Cos&upsig=def';
    const missingTridUpgcxcode =
        'https://xy120x222x159x49xy.edge.mountaintoys.cn:4483/upgcxcode/08/52/44671895208/44671895208_qe1-1-30280.m4s'
        '?e=sig&deadline=1798047847&os=mcdn&uparams=e,deadline,trid,os&upsig=def';

    test('replaces edge.mountaintoys.cn subdomain type A with builtin or custom host', () {
      expect(
        VideoUtils.getCdnUrl(
          [edgeTypeALr],
          defaultCDNService: CDNService.hw_08c,
        ),
        'https://upos-sz-mirror08c.bilivideo.com/upgcxcode/08/52/44671895208/44671895208_qe1-1-30080.m4s'
        '?e=sig&deadline=1798047847&trid=0000ebee&os=mcdn&sche=lr&uparams=e,deadline,trid,os&upsig=abc',
      );
      expect(
        VideoUtils.getCdnUrl(
          [edgeTypeARspull],
          defaultCDNService: CDNService.backupUrl,
          customHost: 'cn-sh-ct-01-01.bilivideo.com',
        ),
        'https://cn-sh-ct-01-01.bilivideo.com/upgcxcode/08/52/44671895208/44671895208_qe1-1-30080.m4s'
        '?e=sig&deadline=1798047847&trid=0000ebee&os=mcdn&sche=rspull&uparams=e,deadline,trid,os&upsig=abc',
      );
    });

    test('skips v1/resource type B and selects later replaceable type A', () {
      expect(
        VideoUtils.getCdnUrl(
          [edgeTypeBV1Resource, edgeTypeALr],
          defaultCDNService: CDNService.hw_08c,
        ),
        'https://upos-sz-mirror08c.bilivideo.com/upgcxcode/08/52/44671895208/44671895208_qe1-1-30080.m4s'
        '?e=sig&deadline=1798047847&trid=0000ebee&os=mcdn&sche=lr&uparams=e,deadline,trid,os&upsig=abc',
      );
    });

    test('preserves v1/resource type B or missing-trid url when no replaceable candidate exists', () {
      expect(
        VideoUtils.getCdnUrl(
          [edgeTypeBV1Resource],
          defaultCDNService: CDNService.hw_08c,
        ),
        edgeTypeBV1Resource,
      );
      expect(
        VideoUtils.getCdnUrl(
          [missingTridUpgcxcode],
          defaultCDNService: CDNService.hw_08c,
        ),
        missingTridUpgcxcode,
      );
    });

    test('UPOS mirror with explicit port keeps signed host for backup', () {
      const cosov =
          'https://upos-sz-mirrorcosov.bilivideo.com/upgcxcode/01/video.m4s'
          '?os=cosovbv&upsig=cosov-signature';
      const cosov4483 =
          'https://upos-sz-mirrorcosov.bilivideo.com:4483/upgcxcode/01/video.m4s'
          '?os=cosovbv&upsig=cosov-signature';
      const cos =
          'https://upos-sz-mirrorcos.bilivideo.com/upgcxcode/01/video.m4s'
          '?os=cos&upsig=cos-signature';
      const cos4483 =
          'https://upos-sz-mirrorcos.bilivideo.com:4483/upgcxcode/01/video.m4s'
          '?os=cos&upsig=cos-signature';
      expect(
        VideoUtils.getCdnUrl(
          [cosov4483],
          defaultCDNService: CDNService.backupUrl,
        ),
        cosov,
      );
      expect(
        VideoUtils.getCdnUrl([cos4483], defaultCDNService: CDNService.ali),
        Uri.parse(cos).replace(host: CDNService.ali.host, port: 443).toString(),
      );
    });
  });

  group('openFailureHint', () {
    test('reports custom host when set', () {
      VideoUtils.cdnService = CDNService.alib;
      VideoUtils.customCDNUrl = 'cn-sh-ct-01-01.bilivideo.com';
      final (msg, duration) = VideoUtils.openFailureHint();
      expect(msg, contains('cn-sh-ct-01-01.bilivideo.com'));
      expect(duration, const Duration(milliseconds: 3000));
    });

    test('reports builtin non-baseUrl cdn service', () {
      VideoUtils.cdnService = CDNService.alib;
      VideoUtils.customCDNUrl = null;
      final (msg, duration) = VideoUtils.openFailureHint();
      expect(msg, contains(CDNService.alib.desc));
      expect(duration, const Duration(milliseconds: 3000));
    });

    test('keeps brief generic hint for baseUrl', () {
      VideoUtils.cdnService = CDNService.baseUrl;
      VideoUtils.customCDNUrl = null;
      final (msg, duration) = VideoUtils.openFailureHint();
      expect(msg, '视频链接打开失败，重试中');
      expect(duration, const Duration(milliseconds: 2500));
    });
  });
}
