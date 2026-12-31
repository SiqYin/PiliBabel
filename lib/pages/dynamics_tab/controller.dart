import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/http/dynamics.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/msg.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/common/common_controller.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/services/account_service.dart';
import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

class DynamicsTabController
    extends CommonListController<DynamicsDataModel, DynamicItemModel>
    with AccountMixin, CommonReloadMixin {
  DynamicsTabController({required this.dynamicsType});
  final DynamicsTabType dynamicsType;

  String? offset;

  late final mainController = Get.find<MainController>();
  final dynamicsController = Get.find<DynamicsController>();

  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  Future<void> onRefresh() {
    if (dynamicsType == .all) {
      mainController.setDynCount();
    }
    offset = null;
    return super.onRefresh();
  }

  @override
  List<DynamicItemModel>? getDataList(DynamicsDataModel response) {
    offset = response.offset;
    return response.items;
  }

  @override
  void handleListResponse(List<DynamicItemModel> dataList) {
    try {
      final skip = page == 1 ? 4 : 0;
      if (dataList.length <= skip) return;
      final titles = <String>[];
      for (final item in dataList.skip(skip)) {
        final moduleDynamic = item.modules.moduleDynamic;
        final major = moduleDynamic?.major;
        final opusTitle = major?.opus?.title;
        if (opusTitle != null && opusTitle.isNotEmpty) titles.add(opusTitle);
        final archiveTitle = major?.archive?.title;
        if (archiveTitle != null && archiveTitle.isNotEmpty) {
          titles.add(archiveTitle);
        }
        final pgcTitle = major?.pgc?.title;
        if (pgcTitle != null && pgcTitle.isNotEmpty) titles.add(pgcTitle);
        final liveTitle = major?.live?.title;
        if (liveTitle != null && liveTitle.isNotEmpty) titles.add(liveTitle);
        final desc = moduleDynamic?.desc;
        if (desc != null) {
          final nodes = desc.richTextNodes;
          if (nodes == null || nodes.isEmpty) {
            final text = desc.text;
            if (text != null && text.isNotEmpty) titles.add(text);
          } else if (nodes.length == 1 &&
              nodes.first.type == 'RICH_TEXT_NODE_TYPE_TEXT') {
            final orig = nodes.first.origText;
            if (orig != null && orig.isNotEmpty) titles.add(orig);
          }
        }
      }
      if (titles.isNotEmpty) {
        UiTranslateService.precache(titles, width: UiTextWidth.tight);
      }
    } catch (_) {}
  }

  @override
  Future<LoadingState<DynamicsDataModel>> customGetData() =>
      DynamicsHttp.followDynamic(
        offset: offset,
        type: dynamicsType,
        hostMid: dynamicsController.hostMid,
        tempBannedList: dynamicsController.tempBannedList,
      );

  Future<void> onRemove(int index, dynamic dynamicId) async {
    final res = await MsgHttp.removeDynamic(dynIdStr: dynamicId);
    if (res.isSuccess) {
      loadingState
        ..value.data!.removeAt(index)
        ..refresh();
      SmartDialog.showToast(uiTx('删除成功'));
    } else {
      res.toast();
    }
  }

  @override
  bool handleError(String? errMsg) => keepLastDataOnError(errMsg);

  @override
  Future<void> onReload() {
    scrollController.jumpToTop();
    return super.onReload();
  }

  void onBlock(int index) {
    if (dynamicsType != .up) {
      loadingState
        ..value.data!.removeAt(index)
        ..refresh();
    }
  }

  void onUnfold(DynamicItemModel item, int index) {
    try {
      final list = loadingState.value.data!;
      final ids = item.modules.moduleFold!.ids!;
      final flag = index + ids.length + 1;
      for (int i = index + 1; i < flag; i++) {
        list[i].visible = true;
      }
      item.modules.moduleFold = null;
      loadingState.refresh();
    } catch (_) {}
  }

  @override
  void onChangeAccount(bool isLogin) => onReload();
}
