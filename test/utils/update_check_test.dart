import 'dart:io' show HttpStatus;

import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(Update.resetStateForTest);

  test('Api.latestApp requests a bounded page of 10 releases', () {
    expect(Api.latestApp, contains('per_page=10'));
  });

  test('compareVersion handles stable, commit-hash and prerelease versions', () {
    expect(Update.compareVersion('v3.12.1', '3.12.0'), greaterThan(0));
    expect(Update.compareVersion('v3.12.0', '3.11.5'), greaterThan(0));
    expect(Update.compareVersion('v3.12.0', '3.12.0'), 0);
    expect(Update.compareVersion('v3.12.0', '3.12.0-1127f28be'), 0);
    expect(Update.compareVersion('v3.12.0', '3.12.0-beta.7'), greaterThan(0));
    expect(Update.compareVersion('3.12.0-beta.7', 'v3.12.0'), lessThan(0));
    expect(
      Update.compareVersion('v3.12.0-beta.7', '3.12.0-beta.6'),
      greaterThan(0),
    );
    expect(
      Update.compareVersion('v3.12.0-rc.1', '3.12.0-beta.7'),
      greaterThan(0),
    );
    expect(Update.compareVersion('v3.12.0', 'SNAPSHOT'), isNull);
  });

  test('parseTagFromRedirectLocation extracts release tags accurately', () {
    expect(
      Update.parseTagFromRedirectLocation(
        'https://github.com/SiqYin/PiliBabel/releases/tag/v3.12.1',
      ),
      'v3.12.1',
    );
    expect(
      Update.parseTagFromRedirectLocation('/SiqYin/PiliBabel/releases/tag/v3.12.0?foo=1'),
      'v3.12.0',
    );
    expect(
      Update.parseTagFromRedirectLocation(
        'https://github.com/SiqYin/PiliBabel/releases',
      ),
      isNull,
    );
    expect(Update.parseTagFromRedirectLocation(null), isNull);
    expect(Update.parseTagFromRedirectLocation(''), isNull);
  });

  test('isRateLimitedResponse flags HTTP 403 and 429 only', () {
    Response build(int code) => Response(
      requestOptions: RequestOptions(path: Api.latestApp),
      statusCode: code,
    );

    expect(Update.isRateLimitedResponse(build(HttpStatus.forbidden)), isTrue);
    expect(
      Update.isRateLimitedResponse(build(HttpStatus.tooManyRequests)),
      isTrue,
    );
    expect(Update.isRateLimitedResponse(build(HttpStatus.ok)), isFalse);
    expect(Update.isRateLimitedResponse(build(HttpStatus.notFound)), isFalse);
    expect(
      Update.isRateLimitedResponse(build(HttpStatus.internalServerError)),
      isFalse,
    );
    expect(Update.isRateLimitedResponse(build(-1)), isFalse);
    expect(Update.isRateLimitedResponse(null), isFalse);
  });

  test('shouldSkipForcedAutoRetry stays false initially and on manual checks', () {
    expect(
      Update.shouldSkipForcedAutoRetry(isAuto: true, force: true),
      isFalse,
    );
    expect(
      Update.shouldSkipForcedAutoRetry(isAuto: false, force: true),
      isFalse,
    );
    expect(
      Update.shouldSkipForcedAutoRetry(isAuto: true, force: false),
      isFalse,
    );
  });
}
