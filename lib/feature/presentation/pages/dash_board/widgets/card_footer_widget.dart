import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/bloc/dash_board/dash_board_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/relpies/replies_page.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

class CardFooterWidget extends StatefulWidget {
  final Discussion? discussion;
  final String? token;

  CardFooterWidget({this.discussion, this.token});

  @override
  State<CardFooterWidget> createState() => _CardFooterWidgetState();
}

class _CardFooterWidgetState extends State<CardFooterWidget> {
  int? repliesNum = 0;
  @override
  void initState() {
    super.initState();
    repliesNum = widget.discussion!.repliesCount;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DashBoardBloc, DashBoardState>(
      listener: (context, state) {
        if (state is DashBoardAddReplaySuccessfully) {
          if (widget.discussion!.sId == state.discussionId)
            repliesNum = state.replayCount;
        }
      },
      child: BlocBuilder<DashBoardBloc, DashBoardState>(
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.only(bottom: ScreenUtil().setHeight(4)),
            child: Row(
              children: [
                SizedBox(
                  width: ScreenUtil().setWidth(16),
                ),
                InkWell(
                    onTap: () {
                      if (repliesNum! > 0)
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RepliesPage(
                              token: widget.token,
                              discussion: widget.discussion,
                              isArchive: false,
                              likedByMe: false,
                              likesCount: widget.discussion!.likeCount,
                            ),
                          ),
                        );
                    },
                    child: Text(
                      (state is DashBoardAddReplaySuccessfully &&
                              widget.discussion!.sId == state.discussionId)
                          ? '${state.replayCount}' + TranslationConstants.repliesPart.t(context)
                          : '${widget.discussion!.repliesCount} '+ TranslationConstants.repliesPart.t(context),
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(12),
                        color: repliesNum! <= 0
                            ? AppTheme.greyDashBoardSmallTextColor
                            : AppTheme.greenDashBoardTitleColor,
                      ),
                    )),
                SizedBox(
                  width: ScreenUtil().setWidth(10),
                ),
                Text(
                  widget.discussion!.lastOpenDate == null
                      ? ''
                      : '${widget.discussion!.lastOpenDate}',
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(12),
                    color: AppTheme.greyDashBoardSmallTextColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
