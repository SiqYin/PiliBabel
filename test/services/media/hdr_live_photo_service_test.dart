import 'dart:convert';
import 'dart:typed_data';

import 'package:PiliPlus/services/media/hdr_live_photo_service.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _minimalJpeg() => Uint8List.fromList(const [
  0xFF, 0xD8, // SOI
  0xFF, 0xDA, 0x00, 0x04, 0x00, 0x00, // SOS (minimal)
  0x12, 0x34,
  0xFF, 0xD9, // EOI
]);

Uint8List _wrapApp1Xmp(Uint8List baseJpeg, String xmpBody) {
  final payload = utf8.encode('http://ns.adobe.com/xap/1.0/\x00$xmpBody');
  final segLen = payload.length + 2;
  return Uint8List.fromList([
    0xFF, 0xD8,
    0xFF, 0xE1,
    (segLen >> 8) & 0xFF,
    segLen & 0xFF,
    ...payload,
    ...baseJpeg.sublist(2),
  ]);
}

Uint8List _fakeMp4({int bodyLen = 32}) {
  final total = 8 + 4 + bodyLen; // ftyp box
  final out = BytesBuilder()
    ..add([
      (total >> 24) & 0xFF,
      (total >> 16) & 0xFF,
      (total >> 8) & 0xFF,
      total & 0xFF,
    ])
    ..add(utf8.encode('ftyp'))
    ..add(utf8.encode('isom'))
    ..add(List<int>.filled(bodyLen, 0x42));
  return out.toBytes();
}

void main() {
  group('HdrLivePhotoService binary inspection', () {
    test('detects Ultra HDR JPEG via APP1 hdrgm XMP', () {
      final jpeg = _wrapApp1Xmp(
        _minimalJpeg(),
        '<x:xmpmeta xmlns:hdrgm="http://ns.adobe.com/hdr-gain-map/1.0/" '
        'hdrgm:Version="1.0"/>',
      );
      final info = HdrLivePhotoService.inspectBytes(jpeg);
      expect(info.isHdr, isTrue);
      expect(info.hdrFormat, 'UltraHDR');
      expect(info.isMotionPhoto, isFalse);
    });

    test('detects Apple GainMap JPEG via APP1 XMP', () {
      final jpeg = _wrapApp1Xmp(
        _minimalJpeg(),
        '<x:xmpmeta xmlns:HDRGainMap="http://ns.apple.com/HDRGainMap/1.0/" '
        'HDRGainMap:HDRGainMapVersion="131072"/>',
      );
      final info = HdrLivePhotoService.inspectBytes(jpeg);
      expect(info.isHdr, isTrue);
      expect(info.hdrFormat, 'Apple GainMap');
      expect(info.isMotionPhoto, isFalse);
    });

    test('detects PNG HDR via cICP chunk (PQ 16 and HLG 18)', () {
      for (final transfer in const [16, 18]) {
        final png = Uint8List.fromList([
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
          0x00, 0x00, 0x00, 0x04, // length = 4
          0x63, 0x49, 0x43, 0x50, // 'cICP'
          0x09, transfer, 0x00, 0x01, // BT.2020 + PQ/HLG
          0x00, 0x00, 0x00, 0x00, // dummy CRC
        ]);
        final info = HdrLivePhotoService.inspectBytes(png);
        expect(info.isHdr, isTrue, reason: 'transfer=$transfer');
        expect(info.hdrFormat, 'PNG HDR');
      }
    });

    test('detects HEIF/AVIF HDR via tmap box', () {
      final avif = Uint8List.fromList([
        0x00, 0x00, 0x00, 0x18,
        ...utf8.encode('ftypavif'),
        0x00, 0x00, 0x00, 0x00,
        ...utf8.encode('mif1'),
        ...utf8.encode('tmap'),
      ]);
      final info = HdrLivePhotoService.inspectBytes(avif);
      expect(info.isHdr, isTrue);
      expect(info.hdrFormat, 'HEIF/AVIF HDR');
    });

    test('round-trips Android Motion Photo build -> inspect -> extract MP4', () {
      final mp4 = _fakeMp4(bodyLen: 48);
      final motion = HdrLivePhotoService.buildMotionPhotoJpeg(
        _minimalJpeg(),
        mp4,
      );
      expect(motion, isNotNull);

      final info = HdrLivePhotoService.inspectBytes(motion!);
      expect(info.isMotionPhoto, isTrue);
      expect(info.motionVideoLength, mp4.length);

      final extracted = HdrLivePhotoService.extractMotionVideoBytes(motion, info);
      expect(extracted, isNotNull);
      expect(extracted, equals(mp4));
    });

    test('detects combined Ultra HDR + Motion Photo JPEG', () {
      final mp4 = _fakeMp4(bodyLen: 24);
      final hdrBase = _wrapApp1Xmp(
        _minimalJpeg(),
        '<x:xmpmeta hdrgm:Version="1.0"/>',
      );
      final combined = HdrLivePhotoService.buildMotionPhotoJpeg(hdrBase, mp4)!;
      final info = HdrLivePhotoService.inspectBytes(combined);
      expect(info.isHdr, isTrue);
      expect(info.isMotionPhoto, isTrue);
      expect(info.motionVideoLength, mp4.length);
    });

    test('returns none for ordinary SDR JPEG and corrupt/short bytes', () {
      expect(HdrLivePhotoService.inspectBytes(_minimalJpeg()), MediaFeatureInfo.none);
      expect(HdrLivePhotoService.inspectBytes(Uint8List(0)), MediaFeatureInfo.none);
      expect(
        HdrLivePhotoService.inspectBytes(Uint8List.fromList([1, 2, 3, 4])),
        MediaFeatureInfo.none,
      );
      expect(
        HdrLivePhotoService.buildMotionPhotoJpeg(Uint8List(2), _fakeMp4()),
        isNull,
      );
    });
  });
}
