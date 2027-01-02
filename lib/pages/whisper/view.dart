import 'dart:async' show unawaited;

import 'package:PiliPlus/common/skeleton/whisper_item.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/widgets/draggable_pop_badge.dart';
import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/grpc/bilibili/app/im/v1.pb.dart' hide Offset;
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/whisper/controller.dart';
import 'package:PiliPlus/pages/whisper/widgets/item.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/extension/three_dot_ext.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class WhisperPage extends StatefulWidget {
  const WhisperPage({super.key});

  @override
  State<WhisperPage> createState() => _WhisperPageState();
}

class _WhisperPageState extends State<WhisperPage> {
  final _controller = Get.put(WhisperController());
  final _cascadeCoordinator = WhisperCascadePopCoordinator();

  int _totalUnreadCount() {
    var total = 0;
    for (final c in _controller.unreadCounts) {
      total += c;
    }
    final state = _controller.loadingState.value;
    if (state case Success(:final response) when response != null) {
      for (final s in response) {
        if (!s.isMuted &&
            s.hasUnread() &&
            s.unread.style != UnreadStyle.UNREAD_STYLE_NONE) {
          total += s.unread.style == UnreadStyle.UNREAD_STYLE_NUMBER
              ? s.unread.number.toInt()
              : 1;
        }
      }
    }
    return total;
  }

  Future<void> _cascadeClearAllUnread() async {
    await _cascadeCoordinator.triggerCascadePop(
      stagger: const Duration(milliseconds: 55),
      invokeCallbacks: false,
    );
    _controller.unreadCounts.assignAll(
      List.filled(_controller.msgFeedTopItems.length, 0),
    );
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().clearUnreadMsg();
    }
    await _controller.onClearUnread();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = MediaQuery.viewPaddingOf(context);
    return SimpleScaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(uiTx('消息')),
            const SizedBox(width: 8),
            Obx(() {
              final total = _totalUnreadCount();
              return DraggablePopBadge(
                visible: total > 0,
                label: total > 99 ? '99+' : total.toString(),
                participateInCascade: false,
                onPopped: () => unawaited(_cascadeClearAllUnread()),
              );
            }),
          ],
        ),
        actions: [
          IconButton(
            tooltip: uiTx('新增粉丝'),
            onPressed: () => Get.toNamed(
              '/webview',
              parameters: {
                'url':
                    'https://www.bilibili.com/h5/follow/newFans?navhide=1&${ThemeUtils.themeUrl(theme.isDark)}',
              },
            ),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          Obx(() {
            final outsideItem = _controller.outsideItem.value;
            if (outsideItem != null && outsideItem.isNotEmpty) {
              return Row(
                mainAxisSize: .min,
                children: outsideItem.map((e) {
                  return IconButton(
                    tooltip: e.hasTitle() ? e.title : null,
                    onPressed: () => e.type.action(
                      context: context,
                      controller: _controller,
                      item: e,
                    ),
                    icon: e.type.icon,
                  );
                }).toList(),
              );
            }
            return const SizedBox.shrink();
          }),
          Obx(() {
            final threeDotItems = _controller.threeDotItems.value;
            if (threeDotItems != null && threeDotItems.isNotEmpty) {
              return StaticPopupMenuButton(
                itemBuilder: (context) {
                  return threeDotItems
                      .map(
                        (e) => PopupMenuItem(
                          onTap: () => e.type.action(
                            context: context,
                            controller: _controller,
                            item: e,
                          ),
                          child: Row(
                            children: [
                              e.type.icon,
                              Text('  ${uiTx(e.title)}'),
                            ],
                          ),
                        ),
                      )
                      .toList();
                },
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(width: 5),
        ],
      ),
      body: refreshIndicator(
        onRefresh: _controller.onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildTopItems(theme, padding),
            SliverPadding(
              padding: EdgeInsets.only(bottom: padding.bottom + 100),
              sliver: Obx(() => _buildBody(_controller.loadingState.value)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(LoadingState<List<Session>?> loadingState) {
    switch (loadingState) {
      case Loading():
        return const SliverPrototypeExtentList(
          prototypeItem: WhisperItemSkeleton(),
          delegate: SliverSingleChildDelegate(
            count: 12,
            child: WhisperItemSkeleton(),
          ),
        );
      case Success(:final response):
        if (response != null && response.isNotEmpty) {
          final divider = Divider(
            indent: 72,
            endIndent: 20,
            height: 0,
            color: Colors.grey.withValues(alpha: 0.1),
          );
          return SliverList.separated(
            itemCount: response.length,
            itemBuilder: (context, index) {
              if (index == response.length - 1) {
                _controller.onLoadMore();
              }
              final item = response[index];
              return WhisperSessionItem(
                item: item,
                cascadeCoordinator: _cascadeCoordinator,
                onSetTop: (isTop, id) =>
                    _controller.onSetTop(item, index, isTop, id),
                onSetMute: (isMuted, talkerUid) =>
                    _controller.onSetMute(item, isMuted, talkerUid),
                onRemove: (talkerId) => _controller.onRemove(index, talkerId),
              );
            },
            separatorBuilder: (context, index) => divider,
          );
        }
        return HttpError(onReload: _controller.onReload);
      case Error(:final errMsg):
        return HttpError(
          errMsg: errMsg,
          onReload: _controller.onReload,
        );
    }
  }

  Widget _buildTopItems(ThemeData theme, EdgeInsets padding) {
    return SliverPadding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      sliver: SliverToBoxAdapter(
        child: Row(
          // 每项 Expanded 等分宽度：译文（如日语「回信してください」）比中文长，
          // 不加约束会把最后一项挤出屏幕、点不到；等分后间距也自然均匀
          // （原先 spaceEvenly 只均分剩余空隙，条目宽度不一时间距就参差）。
          children: List.generate(_controller.msgFeedTopItems.length, (index) {
            final item = _controller.msgFeedTopItems[index];
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(
                        () {
                          final count = _controller.unreadCounts[index];
                          return DraggablePopBadge(
                            visible: count > 0,
                            label: count > 99 ? '99+' : count.toString(),
                            cascadeCoordinator: _cascadeCoordinator,
                            compact: true,
                            alignment: Alignment.topRight,
                            offset: const Offset(-12, 12),
                            onPopped: () {
                              _controller.unreadCounts[index] = 0;
                              if (Get.isRegistered<MainController>()) {
                                Get.find<MainController>().queryUnreadMsg();
                              }
                            },
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: .circle,
                                color: theme.colorScheme.onInverseSurface,
                              ),
                              child: Icon(
                                item.icon,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        uiTx(item.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                onTap: () {
                  if (!item.enabled) {
                    SmartDialog.showToast(uiTx('已禁用'));
                    return;
                  }
                  _controller.unreadCounts[index] = 0;
                  Get.toNamed(item.route);
                },
              ),
            );
          }),
        ),
      ),
    );
  }
}
