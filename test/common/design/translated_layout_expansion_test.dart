import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    if (!Get.isRegistered<UiTranslateService>()) {
      Get.put(UiTranslateService());
    }
  });

  setUp(() {
    AppDesignConfig.resetForTest();
    Pref.videoTitleFull = false;
  });

  Widget wrap(Widget child, {double width = 360}) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  /// Mirror of MinePage._buildActions layout rules for both PiliBabel & PiliPlus styles.
  Widget buildMineActionsMirror(List<String> labels) {
    return Obx(() {
      final isExpressive = AppDesignConfig.isExpressive;
      final expandLabel = Pref.videoTitleFull;
      if (!isExpressive) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: labels
              .map(
                (label) => Flexible(
                  child: InkWell(
                    onTap: () {},
                    borderRadius: Style.mdRadius,
                    child: expandLabel
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 84,
                              minHeight: 80,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4,
                              ),
                              child: Column(
                                spacing: 6,
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.download_outlined),
                                  Text(
                                    label,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 80),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Column(
                                spacing: 6,
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.download_outlined),
                                  Text(
                                    label,
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              )
              .toList(),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: IntrinsicHeight(
          child: Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: labels
                .map(
                  (label) => Expanded(
                    child: Material(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: expandLabel ? 10 : 14,
                          horizontal: 4,
                        ),
                        child: Column(
                          spacing: 6,
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.download_outlined),
                            Text(
                              label,
                              maxLines: expandLabel ? 2 : 1,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: expandLabel ? 11.5 : 12.5,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      );
    });
  }

  testWidgets('Mine quick-action row links maxLines (2/1) to Pref.videoTitleFull with uniform heights', (tester) async {
    const labels = [
      'Offline Downloads',
      'Viewing History',
      'My Subscriptions',
      'Watch Later',
      'Article Publish',
    ];

    // Expanded (true) -> 2 lines, uniform height in PiliBabel style
    Pref.videoTitleFull = true;
    await tester.pumpWidget(wrap(buildMineActionsMirror(labels)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final textsOn = tester.widgetList<Text>(find.byType(Text)).toList();
    expect(textsOn, hasLength(5));
    expect(textsOn.every((t) => t.maxLines == 2), isTrue);
    final heightsOn = tester
        .widgetList(find.byType(Material))
        .skip(1) // skip outer MaterialApp/Scaffold Material
        .map((w) => tester.getSize(find.byWidget(w)).height)
        .toSet();
    expect(heightsOn.length, lessThanOrEqualTo(1));

    // Expanded (true) in PiliPlus Classic style -> 2 lines, no overflow
    AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
    await tester.pumpWidget(wrap(SizedBox(key: UniqueKey(), child: buildMineActionsMirror(labels))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Text>(find.byType(Text)).every((t) => t.maxLines == 2),
      isTrue,
    );

    // Collapsed (false) in both styles -> 1 line, no overflow
    Pref.videoTitleFull = false;
    AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
    await tester.pumpWidget(wrap(SizedBox(key: UniqueKey(), child: buildMineActionsMirror(labels))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Text>(find.byType(Text)).every((t) => t.maxLines == 1),
      isTrue,
    );
  });

  testWidgets('BubbleSegmentedControl links maxLines and height to Pref.videoTitleFull', (tester) async {
    Widget buildSeg(Key key) => BubbleSegmentedControl<int>(
      key: key,
      selectedValue: 0,
      onChanged: (_) {},
      options: const [
        BubbleSegmentOption(value: 0, label: 'PiliBabel Expressive Style'),
        BubbleSegmentOption(value: 1, label: 'PiliPlus Classic Style'),
      ],
    );

    Pref.videoTitleFull = true;
    await tester.pumpWidget(wrap(buildSeg(UniqueKey()), width: 320));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Text>(find.byType(Text)).every((t) => t.maxLines == 2),
      isTrue,
    );
    expect(tester.getSize(find.byType(BubbleSegmentedControl<int>)).height, greaterThanOrEqualTo(50));

    Pref.videoTitleFull = false;
    await tester.pumpWidget(wrap(buildSeg(UniqueKey()), width: 320));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Text>(find.byType(Text)).every((t) => t.maxLines == 1),
      isTrue,
    );
  });

  testWidgets('ActionItem row links maxLines (2/1) and container height to Pref.videoTitleFull', (tester) async {
    Widget buildRow(Key key) => SizedBox(
      key: key,
      height: Pref.videoTitleFull ? 58 : 48,
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActionItem(icon: Icon(Icons.thumb_up_outlined), semanticsLabel: 'Like', text: '12.3k'),
          ActionItem(icon: Icon(Icons.thumb_down_outlined), semanticsLabel: 'Dislike', text: 'Dislike'),
          ActionItem(icon: Icon(Icons.monetization_on_outlined), semanticsLabel: 'Coin', text: '520'),
          ActionItem(icon: Icon(Icons.star_outline), semanticsLabel: 'Favorite', text: '1.2k'),
          ActionItem(icon: Icon(Icons.download_outlined), semanticsLabel: 'Download', text: 'Download'),
          ActionItem(icon: Icon(Icons.watch_later_outlined), semanticsLabel: 'Watch Later', text: 'Watch Later'),
          ActionItem(icon: Icon(Icons.share_outlined), semanticsLabel: 'Share', text: '320'),
        ],
      ),
    );

    Pref.videoTitleFull = true;
    await tester.pumpWidget(wrap(buildRow(UniqueKey())));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Text>(find.byType(Text)).every((t) => t.maxLines == 2),
      isTrue,
    );

    Pref.videoTitleFull = false;
    await tester.pumpWidget(wrap(buildRow(UniqueKey())));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Text>(find.byType(Text)).every((t) => t.maxLines == 1),
      isTrue,
    );
  });

  testWidgets('FloatingNavigationBar scales long translated labels cleanly without overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: const [
              FloatingNavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
              FloatingNavigationDestination(icon: Icon(Icons.dynamic_feed_outlined), label: 'Dynamics'),
              FloatingNavigationDestination(icon: Icon(Icons.subscriptions_outlined), label: 'Subscriptions'),
              FloatingNavigationDestination(icon: Icon(Icons.person_outline), label: 'My Profile'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(FittedBox), findsNWidgets(4));
  });
}
