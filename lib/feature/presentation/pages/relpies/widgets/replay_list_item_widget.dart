import 'package:auto_direction/auto_direction.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/launch_url.dart';
import 'package:shura_app_v1/core/utilities/parst_html_text_span.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/domain/entities/file/reply.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/widgets/image_viewer_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/widgets/upload_file_item_widget.dart';

class ReplyListItemWidget extends StatefulWidget {
  final Reply? reply;
  final Discussion? discussion;
  final bool? locked;
  final bool? showUploadingWidget;

  ReplyListItemWidget(
      {this.reply, this.discussion, this.locked, this.showUploadingWidget});

  @override
  _ReplyListItemWidgetState createState() => _ReplyListItemWidgetState();
}

class _ReplyListItemWidgetState extends State<ReplyListItemWidget> {
  bool likedByMe = false;
  int? likesCount = 0;

  onLikeButtonPressed(FileBloc _replyBloc) {
    _replyBloc
        .add(AddLikeToDiscussionEvent(id: widget.reply!.id, type: TranslationConstants.reply.t(context)));
    setState(() {
      if (!likedByMe) {
        likesCount = likesCount! + 1;
        likedByMe = true;
      } else {
        likesCount = likesCount! - 1;
        likedByMe = false;
      }
    });
  }

  @override
  void initState() {
    likedByMe = widget.reply!.likedByMe == 1;
    likesCount = widget.reply!.likeCount;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _replyBloc = BlocProvider.of<FileBloc>(context);
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(top: 6, bottom: 6, left: 6, right: 22),
          decoration: BoxDecoration(
            color: AppTheme.dashBoardReplayItemColor,
            border: Border.all(color: Color(0xFFE8EEEB), width: 1),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                child: Row(
                  children: [
                    Text(
                      widget.reply!.writer!,
                      style: TextStyle(
                          color: widget.locked!
                              ? Color(0xFFB0A48D)
                              : AppTheme.dashBoardReplayGreenColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                        child: Text(
                          widget.reply!.date!,
                          style: TextStyle(
                              color: widget.locked!
                                  ? Color(0xFFB0AA9E)
                                  : AppTheme.dashBoardReplayGreenColor,
                              fontSize: 12.sp),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.thumb_up,
                          color: likedByMe
                              ? widget.locked!
                                  ? Color(0xFFD1A847)
                                  : AppTheme.smaGreen
                              : Color(0xFFACB9B3),
                          size: 16,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '${likesCount.toString()}',
                          style: TextStyle(
                              color: likedByMe
                                  ? widget.locked!
                                      ? Color(0xFFD1A847)
                                      : AppTheme.smaGreen
                                  : Color(0xFFACB9B3),
                              fontWeight: FontWeight.w600,
                              fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 12.0,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6.0, left: 4, right: 4),
                child: Container(
                  padding: const EdgeInsets.only(right: 20, left: 8, bottom: 5),
                  child: widget.reply!.type == TranslationConstants.textType.t(context)
                      ? AutoDirection(
                          text: widget.reply!.content ?? '',
                          child: RichText(
                            text: TextSpan(
                                style: TextStyle(
                                  color: widget.locked!
                                      ? Color(0xFF807767)
                                      : Color(0xFF4E5753),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                                children: parseHtmlTextSpan(
                                    widget.reply!.content ?? '', 14)),
                          ),
                        )
                      : widget.reply!.type == TranslationConstants.imgType.t(context)
                          ? GestureDetector(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => ImageViewerWidget(
                                              imageUrl: widget.reply!.url,
                                            )));
                              },
                              child: Container(
                                child: CachedNetworkImage(
                                  imageUrl: widget.reply!.url!,
                                  imageBuilder: (context, imageProvider) =>
                                      Container(
                                    constraints: BoxConstraints(
                                        maxHeight: 300, minHeight: 100),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.rectangle,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(5)),
                                      image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover),
                                    ),
                                  ),
                                  placeholder: (context, url) => Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Icon(Icons.error),
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: () {
                                //TODO: write code here to update download method
                                launchUrl("https://shurasystem.com" +
                                    widget.reply!.url!);
                              },
                              child: Container(
                                color: Colors.transparent,
                                height: 48,
                                child: Flex(
                                  direction: Axis.horizontal,
                                  children: <Widget>[
                                    Flexible(
                                      flex: 1,
                                      child: Center(
                                        child: Container(
                                          alignment: Alignment.center,
                                          height: 40,
                                          width: 40,
                                          decoration: BoxDecoration(
                                              color: widget.locked!
                                                  ? Color(0xFFEDEAE3)
                                                  : AppTheme
                                                      .messageFileFromHimIconBackgroundColor,
                                              shape: BoxShape.circle),
                                          child: SvgPicture.asset(
                                            'assets/shura_icons/attachment.svg',
                                            height: 24,
                                            width: 24,
                                            color: widget.locked!
                                                ? Color(0xFFAB9154)
                                                : AppTheme
                                                    .messageFileFromHimIconColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      flex: 5,
                                      child: Flex(
                                        direction: Axis.vertical,
                                        children: <Widget>[
                                          Flexible(
                                            child: Container(
                                              alignment: Alignment.centerLeft,
                                              padding: EdgeInsets.only(left: 8),
                                              child: Text(
                                                widget.discussion!.fileName!,
                                                textAlign: TextAlign.left,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    color: Color(0xFF5D94B9),
                                                    fontWeight:
                                                        FontWeight.w700),
                                              ),
                                            ),
                                            flex: 1,
                                          ),
                                          Flexible(
                                            child: Container(
                                              padding: EdgeInsets.only(left: 8),
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                widget.discussion!.size!,
                                                textAlign: TextAlign.left,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: Color(0xFFBBBBBB),
                                                    fontWeight:
                                                        FontWeight.w400),
                                              ),
                                            ),
                                            flex: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                ),
              ),
              Container(
                height: 32,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0xFFE8EEEB), width: 1),
                  ),
                ),
                child: Flex(
                  direction: Axis.horizontal,
                  children: <Widget>[
                    Flexible(
                      flex: 6,
                      child: Material(
                        color: AppTheme.dashBoardReplayItemColor,
                        child: InkWell(
                          onTap: () {
                            onLikeButtonPressed(_replyBloc);
                          },
                          child: Container(
                            decoration: BoxDecoration(),
                            alignment: Alignment.center,
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 4,
                              direction: Axis.horizontal,
                              children: <Widget>[
                                Icon(
                                  likedByMe ? Icons.thumb_down : Icons.thumb_up,
                                  color: widget.locked!
                                      ? Color(0xFFB9B5AC)
                                      : Color(0xFFACB9B3),
                                  size: 16,
                                ),
                                Text(
                                  likedByMe ? TranslationConstants.unlike.t(context): TranslationConstants.likeButton.t(context),
                                  style: TextStyle(
                                      color: widget.locked!
                                          ? Color(0xFFB9B5AC)
                                          : Color(0xFFACB9B3),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        widget.showUploadingWidget! ? UploadingFileItemWidget() : SizedBox(),
      ],
    );
  }
}
