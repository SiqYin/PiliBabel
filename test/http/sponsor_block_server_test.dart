import 'dart:io';

import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/sponsor_block.dart';
import 'package:PiliPlus/http/sponsor_block_api.dart';
import 'package:PiliPlus/utils/accounts/account.dart' show NoAccount;
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory('.dart_tool').createTemp('bsb-server-test-');
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.localCache = await Hive.openBox('localCache');
    await GStorage.localCache.put(LocalCacheKey.buvid, 'XYtestbuvid');
    Request();
  });

  setUp(() async {
    await GStorage.setting.clear();
    Request.dio.interceptors.clear();
  });

  tearDownAll(() async {
    Request.dio.close(force: true);
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('Pref.blockServer defaults to bsb.prts.cc', () {
    expect(Pref.blockServer, SponsorBlockApi.server);
    expect(Pref.blockServer, 'https://bsb.prts.cc');
  });

  test('Pref.blockServer migrates retired www.bsbsb.top to bsb.prts.cc', () async {
    for (final legacy in const [
      '',
      'https://www.bsbsb.top',
      'https://www.bsbsb.top/',
    ]) {
      await GStorage.setting.put(SettingBoxKey.blockServer, legacy);
      expect(Pref.blockServer, 'https://bsb.prts.cc');
    }
  });

  test('Pref.blockServer preserves custom third-party server', () async {
    const custom = 'https://custom.bsb.invalid';
    await GStorage.setting.put(SettingBoxKey.blockServer, custom);
    expect(Pref.blockServer, custom);
  });

  test('SponsorBlock.ready() hits /api/ready with NoAccount and maps status', () async {
    final seen = <RequestOptions>[];
    int statusCode = 200;
    Request.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          seen.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: statusCode,
              data: statusCode == 200 ? 'OK' : 'fail',
            ),
          );
        },
      ),
    );

    final ok = await SponsorBlock.ready();
    expect(ok, isA<Success<void>>());
    expect(seen.last.path, 'https://bsb.prts.cc/api/ready');
    expect(seen.last.extra['account'], isA<NoAccount>());

    statusCode = 500;
    final err = await SponsorBlock.ready();
    expect(err, isA<Error>());
    expect((err as Error).code, 500);
  });
}
