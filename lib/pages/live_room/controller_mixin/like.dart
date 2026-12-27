part of 'package:PiliPlus/pages/live_room/controller.dart';

mixin _LiveLikeMixin on GetxController {
  int get roomId;
  int get mid;
  bool get isLogin;
  Rxn<RoomInfoH5Data> get roomInfoH5;

  Future<void> onLike(int clickTime) async {
    if (!isLogin) {
      return;
    }
    final res = await LiveHttp.liveLikeReport(
      clickTime: clickTime,
      roomId: roomId,
      uid: mid,
      anchorId: roomInfoH5.value?.roomInfo?.uid,
    );
    if (isClosed) {
      return;
    }
    if (res.isSuccess) {
      SmartDialog.showToast(uiTx('点赞成功'));
    } else {
      res.toast();
    }
  }
}