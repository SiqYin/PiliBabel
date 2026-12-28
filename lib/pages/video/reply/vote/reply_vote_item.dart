import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/grpc/bilibili/main/community/reply/v1.pb.dart'
    show VoteCard;
import 'package:PiliPlus/pages/dynamics/widgets/vote.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:material_ui/material_ui.dart';

Widget buildVoteCard(
  BuildContext context,
  ColorScheme colorScheme,
  VoteCard voteCard,
) {
  return InkWell(
    onTap: () => showVoteDialog(context, voteCard.voteId.toInt()),
    child: Padding(
      padding: const .symmetric(horizontal: 12, vertical: 6),
      child: Row(
        spacing: 10,
        children: [
          Container(
            decoration: BoxDecoration(
              color: colorScheme.onInverseSurface,
              borderRadius: const .all(.circular(8)),
            ),
            width: 60,
            height: 42,
            child: Icon(
              Icons.bar_chart_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(uiTx(voteCard.title), maxLines: 1, overflow: .ellipsis),
                Text(uiTxP('{0}人参与', [NumUtils.numFormat(voteCard.count.toInt())]),
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: TextStyle(fontSize: 13, color: colorScheme.outline),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
