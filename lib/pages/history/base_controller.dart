import 'package:PiliPlus/services/local_history_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/http/user.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/design/design.dart';

class HistoryBaseController extends GetxController {
  RxBool pauseStatus = false.obs;

  RxBool enableMultiSelect = false.obs;
  RxInt checkedCount = 0.obs;

  final account = Accounts.history;

  // 清空观看历史
  void onClearHistory(BuildContext context, VoidCallback onSuccess) {
    showExpressiveDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(uiTx('提示')),
        content: Text(uiTx('啊叻？你要清空历史记录功能吗？')),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(uiTx('取消'),
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              if (!account.isLogin) {
                await LocalHistoryService.clear();
                SmartDialog.showToast(uiTx('清空观看历史'));
                onSuccess();
                return;
              }
              SmartDialog.showLoading(msg: uiTx('请求中'));
              final res = await UserHttp.clearHistory(account: account);
              SmartDialog.dismiss();
              if (res.isSuccess) {
                SmartDialog.showToast(uiTx('清空观看历史'));
                onSuccess();
              } else {
                res.toast();
              }
            },
            child: Text(uiTx('确认清空')),
          ),
        ],
      ),
    );
  }

  // 暂停观看历史
  void onPauseHistory(BuildContext context) {
    final pauseStatus = !this.pauseStatus.value;
    showExpressiveDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(uiTx('提示')),
        content: Text(pauseStatus ? uiTx('啊叻？你要暂停历史记录功能吗？') : uiTx('啊叻？要恢复历史记录功能吗？')),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(uiTx('取消'),
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (!account.isLogin) {
                this.pauseStatus.value = pauseStatus;
                await GStorage.localCache.put(
                  LocalCacheKey.historyPause,
                  pauseStatus,
                );
                SmartDialog.showToast(
                  pauseStatus ? uiTx('暂停观看历史') : uiTx('恢复观看历史'),
                );
                Get.back();
                return;
              }
              SmartDialog.showLoading(msg: uiTx('请求中'));
              final res = await UserHttp.pauseHistory(
                pauseStatus,
                account: account,
              );
              SmartDialog.dismiss();
              if (res.isSuccess) {
                SmartDialog.showToast(pauseStatus ? uiTx('暂停观看历史') : uiTx('恢复观看历史'));
                this.pauseStatus.value = pauseStatus;
                GStorage.localCache.put(
                  LocalCacheKey.historyPause,
                  pauseStatus,
                );
              } else {
                res.toast();
              }
              Get.back();
            },
            child: Text(pauseStatus ? uiTx('确认暂停') : uiTx('确认恢复')),
          ),
        ],
      ),
    );
  }
}
