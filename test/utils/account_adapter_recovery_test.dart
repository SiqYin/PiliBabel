import 'dart:io';

import 'package:PiliPlus/models/common/account_type.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/accounts/account_adapter.dart';
import 'package:PiliPlus/utils/accounts/account_type_adapter.dart';
import 'package:PiliPlus/utils/accounts/cookie_jar_adapter.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

/// 精確重現 v3.11.4 (commit 6a3f53b88) 的錯誤寫入格式：
/// 頭部宣告 6 個欄位，但實際僅寫入 5 個欄位（0, 1, 2, 3, 5）。
class _V3114BuggyLoginAccountAdapter extends TypeAdapter<LoginAccount> {
  @override
  final int typeId = 9;

  @override
  LoginAccount read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoginAccount(
      cookieJar: fields[0] as DefaultCookieJar,
      accessKey: fields[1] as String?,
      refresh: fields[2] as String?,
      type: (fields[3] as List?)?.cast<AccountType>().toSet(),
      expiresIn: fields[5] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, LoginAccount obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.cookieJar)
      ..writeByte(1)
      ..write(obj.accessKey)
      ..writeByte(2)
      ..write(obj.refresh)
      ..writeByte(3)
      ..write(obj.type.toList())
      ..writeByte(5)
      ..write(obj.expiresIn);
  }
}

/// 精確重現 v3.11.3 的 4 欄位舊格式（無 expiresIn）。
class _V3113LoginAccountAdapter extends TypeAdapter<LoginAccount> {
  @override
  final int typeId = 9;

  @override
  LoginAccount read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoginAccount(
      cookieJar: fields[0] as DefaultCookieJar,
      accessKey: fields[1] as String?,
      refresh: fields[2] as String?,
      type: (fields[3] as List?)?.cast<AccountType>().toSet(),
    );
  }

  @override
  void write(BinaryWriter writer, LoginAccount obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.cookieJar)
      ..writeByte(1)
      ..write(obj.accessKey)
      ..writeByte(2)
      ..write(obj.refresh)
      ..writeByte(3)
      ..write(obj.type.toList());
  }
}

LoginAccount _buildAccount({
  required String mid,
  required String csrf,
  required String sessdata,
  String? accessKey,
  String? refresh,
  Set<AccountType> type = const {AccountType.main},
  int? expiresIn,
}) {
  return LoginAccount(
    cookieJar: BiliCookieJar.fromJson({
      'DedeUserID': mid,
      'bili_jct': csrf,
      'SESSDATA': sessdata,
    }),
    accessKey: accessKey,
    refresh: refresh,
    type: Set<AccountType>.of(type),
    expiresIn: expiresIn,
  );
}

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('pilibabel_account_recovery_');
    Hive
      ..init(tempDir.path)
      ..registerAdapter(BiliCookieJarAdapter(), override: true)
      ..registerAdapter(AccountTypeAdapter(), override: true);
    LoginAccountAdapter.recoveredTruncatedRecord = false;
  });

  tearDown(() async {
    LoginAccountAdapter.recoveredTruncatedRecord = false;
    await Hive.deleteFromDisk();
    if (tempDir.existsSync() && tempDir.listSync().isEmpty) {
      tempDir.deleteSync();
    }
  });

  test('reproduces v3.11.4 crash and self-heals losslessly via Accounts.init', () async {
    // 1. 以 v3.11.4 錯誤格式寫入帳戶並落盤
    Hive.registerAdapter(_V3114BuggyLoginAccountAdapter(), override: true);
    var box = await Hive.openBox<LoginAccount>('account');
    await box.put(
      '123456',
      _buildAccount(
        mid: '123456',
        csrf: 'csrf_123',
        sessdata: 'sess_123',
        accessKey: 'ak_test',
        refresh: 'rf_test',
        type: {AccountType.main, AccountType.video},
        expiresIn: 1798500000,
      ),
    );
    await Hive.close();

    // 2. 用 v3.11.4 讀取同一磁碟檔案，確認必現 RangeError
    Hive.init(tempDir.path);
    await expectLater(
      () => Hive.openBox<LoginAccount>('account'),
      throwsA(isA<RangeError>()),
    );
    await Hive.close();

    // 3. 切換為修復後的 LoginAccountAdapter，呼叫 Accounts.init() 完成端到端無損自癒
    Hive
      ..init(tempDir.path)
      ..registerAdapter(LoginAccountAdapter(), override: true);
    await Accounts.init();

    final recovered = Accounts.account.get('123456');
    expect(recovered, isNotNull);
    expect(recovered!.mid, 123456);
    expect(recovered.csrf, 'csrf_123');
    expect(recovered.accessKey, 'ak_test');
    expect(recovered.refresh, 'rf_test');
    expect(recovered.type, {AccountType.main, AccountType.video});
    expect(recovered.expiresIn, 1798500000);
    expect(LoginAccountAdapter.recoveredTruncatedRecord, isFalse);

    // 4. 再次關閉並重開，確認磁碟上的 account.hive 已永久修復
    await Hive.close();
    Hive.init(tempDir.path);
    LoginAccountAdapter.recoveredTruncatedRecord = false;
    box = await Hive.openBox<LoginAccount>('account');
    final reopened = box.get('123456');
    expect(reopened, isNotNull);
    expect(reopened!.mid, 123456);
    expect(reopened.csrf, 'csrf_123');
    expect(reopened.accessKey, 'ak_test');
    expect(reopened.refresh, 'rf_test');
    expect(reopened.type, {AccountType.main, AccountType.video});
    expect(reopened.expiresIn, 1798500000);
    expect(LoginAccountAdapter.recoveredTruncatedRecord, isFalse);
  });

  test('recovers multi-account box with mixed v3.11.3 and buggy v3.11.4 frames', () async {
    // 先以 v3.11.3 4 欄位格式寫入帳戶 1
    Hive.registerAdapter(_V3113LoginAccountAdapter(), override: true);
    var box = await Hive.openBox<LoginAccount>('account');
    await box.put(
      '10001',
      _buildAccount(
        mid: '10001',
        csrf: 'csrf_a',
        sessdata: 'sess_a',
        accessKey: 'ak_a',
        refresh: 'rf_a',
        type: {AccountType.main},
      ),
    );
    await Hive.close();

    // 再以 v3.11.4 錯誤格式寫入帳戶 2（expiresIn: null）並更新帳戶 1（expiresIn: 1800000000）
    Hive
      ..init(tempDir.path)
      ..registerAdapter(_V3114BuggyLoginAccountAdapter(), override: true);
    box = await Hive.openBox<LoginAccount>('account');
    await box.put(
      '10002',
      _buildAccount(
        mid: '10002',
        csrf: 'csrf_b',
        sessdata: 'sess_b',
        accessKey: 'ak_b',
        refresh: 'rf_b',
        type: {AccountType.video},
        expiresIn: null,
      ),
    );
    await box.put(
      '10001',
      _buildAccount(
        mid: '10001',
        csrf: 'csrf_a',
        sessdata: 'sess_a',
        accessKey: 'ak_a',
        refresh: 'rf_a',
        type: {AccountType.main},
        expiresIn: 1800000000,
      ),
    );
    await Hive.close();

    // 切換修復版 adapter 重開並驗證雙帳戶無損還原
    Hive
      ..init(tempDir.path)
      ..registerAdapter(LoginAccountAdapter(), override: true);
    LoginAccountAdapter.recoveredTruncatedRecord = false;
    box = await Hive.openBox<LoginAccount>('account');
    expect(LoginAccountAdapter.recoveredTruncatedRecord, isTrue);

    final a1 = box.get('10001');
    final a2 = box.get('10002');
    expect(a1, isNotNull);
    expect(a2, isNotNull);
    expect(a1!.mid, 10001);
    expect(a1.expiresIn, 1800000000);
    expect(a1.type, {AccountType.main});
    expect(a2!.mid, 10002);
    expect(a2.expiresIn, isNull);
    expect(a2.type, {AccountType.video});

    // 重寫 + 壓縮後重開，確認不再觸發截斷自癒標記
    for (final entry in box.toMap().entries) {
      await box.put(entry.key, entry.value);
    }
    await box.compact();
    await Hive.close();

    Hive.init(tempDir.path);
    LoginAccountAdapter.recoveredTruncatedRecord = false;
    box = await Hive.openBox<LoginAccount>('account');
    expect(LoginAccountAdapter.recoveredTruncatedRecord, isFalse);
    expect(box.get('10001')?.expiresIn, 1800000000);
    expect(box.get('10002')?.expiresIn, isNull);
  });

  test('clean round-trip with fixed writeByte(5) format', () async {
    Hive.registerAdapter(LoginAccountAdapter(), override: true);
    var box = await Hive.openBox<LoginAccount>('account');
    await box.put(
      '20001',
      _buildAccount(
        mid: '20001',
        csrf: 'csrf_1',
        sessdata: 'sess_1',
        accessKey: 'ak_1',
        refresh: 'rf_1',
        type: {AccountType.main},
        expiresIn: 1812345678,
      ),
    );
    await box.put(
      '20002',
      _buildAccount(
        mid: '20002',
        csrf: 'csrf_2',
        sessdata: 'sess_2',
        type: {AccountType.heartbeat},
        expiresIn: null,
      ),
    );
    await Hive.close();

    Hive.init(tempDir.path);
    LoginAccountAdapter.recoveredTruncatedRecord = false;
    box = await Hive.openBox<LoginAccount>('account');
    expect(LoginAccountAdapter.recoveredTruncatedRecord, isFalse);
    final a1 = box.get('20001');
    final a2 = box.get('20002');
    expect(a1?.mid, 20001);
    expect(a1?.csrf, 'csrf_1');
    expect(a1?.accessKey, 'ak_1');
    expect(a1?.refresh, 'rf_1');
    expect(a1?.type, {AccountType.main});
    expect(a1?.expiresIn, 1812345678);
    expect(a2?.mid, 20002);
    expect(a2?.csrf, 'csrf_2');
    expect(a2?.accessKey, isNull);
    expect(a2?.refresh, isNull);
    expect(a2?.type, {AccountType.heartbeat});
    expect(a2?.expiresIn, isNull);
  });
}
