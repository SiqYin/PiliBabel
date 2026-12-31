import 'package:PiliPlus/grpc/bilibili/main/community/reply/v1.pb.dart'
    show MainListReply, ReplyInfo;
import 'package:PiliPlus/grpc/reply.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/common/common_controller.dart';
import 'package:PiliPlus/pages/common/reply_controller.dart';
import 'package:get/get.dart';

class MainReplyController extends ReplyController<MainListReply>
    with CommonReloadMixin {
  late final int oid;
  late final int replyType;
  late final String? heroTag;

  @override
  int get sourceId => oid;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    oid = args['oid'];
    replyType = args['replyType'];
    heroTag = args['heroTag'];

    queryData();
  }

  @override
  Future<LoadingState<MainListReply>> customGetData() async {
    // D1：首屏命中评论预取就直接用
    final cached = await prefetchedFirstPage(oid, replyType);
    if (cached != null) {
      return cached;
    }
    return ReplyGrpc.mainList(
      type: replyType,
      oid: oid,
      mode: mode,
      cursorNext: cursorNext,
      offset: paginationReply?.nextOffset,
    );
  }

  @override
  List<ReplyInfo>? getDataList(MainListReply response) => response.replies;
}
