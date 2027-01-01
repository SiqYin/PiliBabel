import 'dart:io' show HttpStatus;

import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  group('Update release URL resolution (empty assets / 302 fallback fix)', () {
    test('resolveReleasePageUrl prefers html_url, then tag URL, then latest', () {
      expect(
        Update.resolveReleasePageUrl({
          'html_url': 'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22',
          'tag_name': 'v3.13.22',
        }),
        'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22',
      );
      expect(
        Update.resolveReleasePageUrl({'html_url': '  ', 'tag_name': 'v3.13.22'}),
        'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22',
      );
      expect(
        Update.resolveReleasePageUrl({}),
        'https://github.com/SiqYin/PiliBabel/releases/latest',
      );
    });

    test('resolveDownloadUrl always falls back to release page when assets empty', () {
      const releaseUrl = 'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22';
      final fallbackData = <String, dynamic>{
        'tag_name': 'v3.13.22',
        'html_url': releaseUrl,
        'body': '',
        'assets': const <Map<String, dynamic>>[],
      };

      expect(
        Update.resolveDownloadUrl(
          fallbackData,
          platform: 'android',
          androidAbis: const ['arm64-v8a'],
        ),
        releaseUrl,
      );
      expect(
        Update.resolveDownloadUrl(
          fallbackData,
          ext: 'exe',
          platform: 'windows',
        ),
        releaseUrl,
      );
      expect(
        Update.resolveDownloadUrl(
          fallbackData,
          ext: 'deb',
          platform: 'linux',
        ),
        releaseUrl,
      );
    });

    test('resolveDownloadUrl matches assets or returns explicit url / fallback', () {
      const releaseUrl = 'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22';
      final fullData = <String, dynamic>{
        'tag_name': 'v3.13.22',
        'html_url': releaseUrl,
        'assets': const <Map<String, dynamic>>[
          {
            'name': 'PiliBabel.apk',
            'browser_download_url':
                'https://github.com/SiqYin/PiliBabel/releases/download/v3.13.22/PiliBabel.apk',
          },
          {
            'name': 'PiliBabel_windows_3.13.22+6633_x64_setup.exe',
            'browser_download_url':
                'https://github.com/SiqYin/PiliBabel/releases/download/v3.13.22/setup.exe',
          },
          {
            'name': 'PiliBabel_linux_3.13.22+6633_amd64.deb',
            'browser_download_url':
                'https://github.com/SiqYin/PiliBabel/releases/download/v3.13.22/app.deb',
          },
        ],
      };

      expect(
        Update.resolveDownloadUrl(
          fullData,
          ext: 'exe',
          platform: 'windows',
        ),
        'https://github.com/SiqYin/PiliBabel/releases/download/v3.13.22/setup.exe',
      );
      expect(
        Update.resolveDownloadUrl(
          fullData,
          ext: 'deb',
          platform: 'linux',
        ),
        'https://github.com/SiqYin/PiliBabel/releases/download/v3.13.22/app.deb',
      );
      // PiliBabel.apk does not contain ABI name -> falls back to release page URL.
      expect(
        Update.resolveDownloadUrl(
          fullData,
          platform: 'android',
          androidAbis: const ['arm64-v8a'],
        ),
        releaseUrl,
      );
      expect(
        Update.resolveDownloadUrl(
          fullData,
          url: 'https://example.com/custom.apk',
          platform: 'android',
        ),
        'https://example.com/custom.apk',
      );
    });
  });

  group('Update dialog widget (no extra commit link, working Github button)', () {
    testWidgets('302 fallback dialog hides commit link and routes Github button to release URL', (
      tester,
    ) async {
      const releaseUrl = 'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22';
      String? capturedUrl;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Update.buildUpdateDialog(
                context,
                data: const <String, dynamic>{
                  'tag_name': 'v3.13.22',
                  'html_url': releaseUrl,
                  'body': '',
                  'assets': <Map<String, dynamic>>[],
                },
                isAuto: true,
                onDownloadTap: (data, {ext, url}) {
                  capturedUrl = url;
                },
                onDismiss: () {},
                onSkip: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('点此查看'), findsNothing);
      expect(find.textContaining('commit'), findsNothing);
      expect(find.text('Github'), findsOneWidget);

      await tester.tap(find.text('Github'));
      await tester.pump();
      expect(capturedUrl, releaseUrl);
    });

    testWidgets('full REST dialog also omits commit link cleanly', (tester) async {
      const releaseUrl = 'https://github.com/SiqYin/PiliBabel/releases/tag/v3.13.22';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Update.buildUpdateDialog(
                context,
                data: const <String, dynamic>{
                  'tag_name': 'v3.13.22',
                  'html_url': releaseUrl,
                  'body': '## Highlights\n- Unified update button.',
                  'assets': <Map<String, dynamic>>[
                    {
                      'name': 'PiliBabel.apk',
                      'browser_download_url':
                          'https://github.com/SiqYin/PiliBabel/releases/download/v3.13.22/PiliBabel.apk',
                    },
                  ],
                },
                isAuto: false,
                onDownloadTap: (data, {ext, url}) {},
                onDismiss: () {},
                onSkip: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('点此查看'), findsNothing);
      expect(find.textContaining('commit'), findsNothing);
      expect(find.text('v3.13.22'), findsOneWidget);
    });
  });
}
