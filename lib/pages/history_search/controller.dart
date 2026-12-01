import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/user.dart';
import 'package:PiliPlus/models_new/history/data.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/pages/common/multi_select/base.dart';
import 'package:PiliPlus/services/local_history_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/pages/common/search/common_search_controller.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

class HistorySearchController
    extends CommonSearchController<HistoryData, HistoryItemModel>
    with CommonMultiSelectMixin<HistoryItemModel>, DeleteItemMixin {
  @override
  Future<LoadingState<HistoryData>> fetchData(String keyword, int page) {
    if (!account.isLogin) {
      return Future.value(
        Success(
          LocalHistoryService.searchHistory(
            keyword: keyword,
            page: page,
          ),
        ),
      );
    }
    return UserHttp.searchHistory(
      pn: page,
      keyword: keyword,
      account: account,
    );
  }

  @override
  List<HistoryItemModel>? getDataList(HistoryData response) {
    return response.list;
  }

  final account = Accounts.history;

  Future<void> onDelHistory(int index, kid, String business) async {
    if (!account.isLogin) {
      await LocalHistoryService.deleteByKeys(['${business}_$kid']);
      loadingState
        ..value.data!.removeAt(index)
        ..refresh();
      SmartDialog.showToast(uiTx('已删除'));
      return;
    }
    final res = await UserHttp.delHistory(
      '${business}_$kid',
      account: account,
    );
    if (res.isSuccess) {
      loadingState
        ..value.data!.removeAt(index)
        ..refresh();
      SmartDialog.showToast(uiTx('已删除'));
    } else {
      res.toast();
    }
  }

  @override
  void onRemove() {
    showConfirmDialog(
      context: Get.context!,
      title: Text(uiTx('提示')),
      content: Text(uiTx('确认删除所选历史记录吗？')),
      onConfirm: () async {
        final removeList = allChecked.toSet();
        if (!account.isLogin) {
          await LocalHistoryService.deleteByKeys(
            removeList.map((item) => '${item.history.business!}_${item.kid!}'),
          );
          afterDelete(removeList);
          SmartDialog.showToast(uiTx('已删除'));
          return;
        }
        SmartDialog.showLoading(msg: uiTx('请求中'));
        final response = await UserHttp.delHistory(
          removeList
              .map((item) => '${item.history.business!}_${item.kid!}')
              .join(','),
          account: account,
        );
        if (response.isSuccess) {
          afterDelete(removeList);
          SmartDialog.showToast(uiTx('已删除'));
        } else {
          response.toast();
        }
        SmartDialog.dismiss();
      },
    );
  }
}
