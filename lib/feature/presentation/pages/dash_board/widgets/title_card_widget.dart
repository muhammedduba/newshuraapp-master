import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
class CardTitleWidget extends StatefulWidget {
  final bool isMention;
  final Discussion discussion;
  CardTitleWidget({required this.isMention, required this.discussion});

  @override
  State<CardTitleWidget> createState() => _CardTitleWidgetState();
}

class _CardTitleWidgetState extends State<CardTitleWidget> {
  bool isLikedByMe = false;
  int? likeCount = 0;

  void onLikeButtonPressed(FileBloc fileBloc) {
    if (isLikedByMe) {
      setState(() {
        likeCount = likeCount! - 1;
        isLikedByMe = false;
      });
    } else {
      setState(() {
        likeCount = likeCount! + 1;
        isLikedByMe = true;
      });
    }
    fileBloc.add(AddLikeToDiscussionEvent(
      id: widget.discussion.sId,
      type: TranslationConstants.commentType.t(context),
    ));
  }

  @override
  void initState() {
    super.initState();
    isLikedByMe = widget.discussion.likedByMe == 0 ? false : true;
    likeCount = widget.discussion.likeCount;
  }

  @override
  Widget build(BuildContext context) {
    final fileBloc = BlocProvider.of<FileBloc>(context);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(right: ScreenUtil().setWidth(10)),
            child: ClipOval(
              child: widget.isMention
                  ? Container(
                      width: 32,
                      height: 32,
                      color: AppTheme.mentionDashBoardBackgroundColor,
                      child: Icon(
                        Icons.alternate_email,
                        size: 16,
                        color: Colors.white,
                      ),
                    )
                  : CachedNetworkImage(
                      width: 32,
                      height: 32,
                      imageUrl: widget.discussion.writerImg!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          CircularProgressIndicator(),
                      errorWidget: (context, url, error) => Container(
                        width: 32,
                        height: 32,
                        color: AppTheme.dashBoardBackgroundColor,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                        ),
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  children: [
                    Text(
                      widget.discussion.writer ?? '',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: AppTheme.greenDashBoardTitleColor,
                        fontSize: ScreenUtil().setSp(14),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(
                      Icons.arrow_right_outlined,
                      color: AppTheme.greyDashBoardTitleColor,
                      size: 20,
                    ),
                    Text(
                      widget.discussion.dashboardPageName ?? "",
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: AppTheme.greyDashBoardTitleColor,
                        fontSize: ScreenUtil().setSp(14),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  widget.discussion.lastOpenDate ?? '',
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(10),
                    color: AppTheme.greyDashBoardSmallTextColor,
                  ),
                )
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: ScreenUtil().setHeight(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () {
                    onLikeButtonPressed(fileBloc);
                  },
                  child: Icon(
                    Icons.thumb_up,
                    color: isLikedByMe
                        ? AppTheme.greenDashBoardTitleColor
                        : AppTheme.greyDashBoardSmallTextColor,
                    size: ScreenUtil().setSp(15),
                  ),
                ),
                SizedBox(width: ScreenUtil().setWidth(4)),
                Text(
                  "$likeCount",
                  style: TextStyle(
                    color: isLikedByMe
                        ? AppTheme.greenDashBoardTitleColor
                        : AppTheme.greyDashBoardSmallTextColor,
                    fontSize: ScreenUtil().setSp(12),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
