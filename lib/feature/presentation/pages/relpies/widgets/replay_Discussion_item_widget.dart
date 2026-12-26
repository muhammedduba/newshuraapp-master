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
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/widgets/image_viewer_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/files_page.dart';

class ReplayDiscussionItemWidget extends StatefulWidget {
  final Discussion? discussion;
  final bool? locked;
  final bool? likedByMe;
  final int? likesCount;

  ReplayDiscussionItemWidget(
      {this.discussion,
      this.locked,
      required this.likesCount,
      this.likedByMe = false,
      bool? showUploadingWidget});

  @override
  _ReplayDiscussionItemWidgetState createState() =>
      _ReplayDiscussionItemWidgetState();
}

class _ReplayDiscussionItemWidgetState
    extends State<ReplayDiscussionItemWidget> {
  bool? locked;
  bool? likedByMe;
  int? likesCount;
  bool? isDiscussionVisible;

  onLikeButtonPressed(FileBloc fileBloc) {
    if (!locked!) {
      fileBloc.add(AddLikeToDiscussionEvent(
        id: widget.discussion!.sId,
        type: TranslationConstants.commentType.t(context),
      ));
      setState(() {
        if (!likedByMe!) {
          likedByMe = true;
          likesCount = likesCount! + 1;
        } else {
          likedByMe = false;
          likesCount = likesCount! - 1;
        }
      });
    } else {
      fileBloc.add(SetDiscussionsStateEvent(
          discussionId: widget.discussion!.sId, state: "4"));
      Navigator.pop(context);
    }
  }

  onLockButtonPressed(FileBloc fileBloc) {
    if (locked == false) {
      fileBloc.add(SetDiscussionsStateEvent(
          discussionId: widget.discussion!.sId, state: "1"));
      setState(() {
        locked = true;
      });
    } else if (locked == true) {
      fileBloc.add(SetDiscussionsStateEvent(
          discussionId: widget.discussion!.sId, state: "4"));
    } else if (widget.discussion!.state == 4) {
      //to be sure
    }
  }

  onMoveButtonPressed(FileBloc fileBloc) async {
    final pageId = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FilesPage(isExport: true),
        ));
    // setState(() {
    //   selectedPageId = pageId;
    // });
    if (pageId != "") {
      fileBloc.add(
        MoveDiscussionToPageEvent(
            discussionId: widget.discussion!.sId, pageId: pageId),
      );
      setState(() {
        isDiscussionVisible = false;
      });
    }
  }

  @override
  void initState() {
    locked = widget.locked;
    likedByMe = widget.likedByMe;
    likesCount = widget.likesCount;
    isDiscussionVisible = true;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _fileBloc = BlocProvider.of<FileBloc>(context);
    return Column(
      children: [
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                widget.discussion!.writer ?? "",
                style: TextStyle(
                    color: locked!
                        ? Color(0xFFB0A48D)
                        : AppTheme.dashBoardReplayGreenColor,
                    fontSize: 14.sp),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  widget.discussion!.lastOpenDate!,
                  style: TextStyle(
                      color: locked!
                          ? Color(0xFFB0A48D)
                          : AppTheme.dashBoardReplayGreenColor,
                      fontSize: 14.sp),
                ),
              ),
            ),
            Row(
              children: [
                Icon(
                  Icons.thumb_up,
                  color: likedByMe!
                      ? locked!
                          ? Color(0xFFD1A847)
                          : AppTheme.smaGreen
                      : Color(0xFFACB9B3),
                  size: 16,
                ),
                SizedBox(width: 4),
                Text(
                  '$likesCount',
                  style: TextStyle(
                      color: likedByMe!
                          ? locked!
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
        SizedBox(
          height: 8,
        ),
        Container(
          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Color(0xFFE8EEEB), width: 1),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(
                    right: 20, left: 12, bottom: 12, top: 8),
                child: widget.discussion!.type == TranslationConstants.textType.t(context)
                    ? AutoDirection(
                        text: widget.discussion!.content ?? '',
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
                                  widget.discussion!.content ?? '', 14)),
                        ),
                      )
                    : widget.discussion!.type == TranslationConstants.imgType.t(context)
                        ? GestureDetector(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ImageViewerWidget(
                                            imageUrl: widget.discussion!.url,
                                          )));
                            },
                            child: Container(
                              child: CachedNetworkImage(
                                imageUrl: widget.discussion!.url!,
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
                                  widget.discussion!.url!);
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
                                                  fontWeight: FontWeight.w700),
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
                                                  fontWeight: FontWeight.w400),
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
              widget.discussion!.repliesCount != 0
                  ? Container(
                      height: 30,
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Flex(
                        direction: Axis.horizontal,
                        children: <Widget>[
                          Flexible(
                            flex: 6,
                            child: Container(
                              color: Colors.transparent,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4.0),
                                child: Text(
                                  '${widget.discussion!.repliesCount} '+ TranslationConstants.repliesPart.t(context),
                                  style: TextStyle(
                                      color: widget.locked!
                                          ? Color(0xFFD1A847)
                                          : AppTheme.smaGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : SizedBox(),
              Container(
                height: 32,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0xFFE8EEEB), width: 1),
                  ),
                ),
                child: Flex(direction: Axis.horizontal, children: <Widget>[
                  locked!
                      ? SizedBox()
                      : Flexible(
                          flex: 6,
                          child: Material(
                            color: Colors.white,
                            child: InkWell(
                              onTap: () {
                                onMoveButtonPressed(_fileBloc);
                              },
                              child: Container(
                                decoration: BoxDecoration(),
                                alignment: Alignment.center,
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  direction: Axis.horizontal,
                                  children: <Widget>[
                                    SvgPicture.asset(
                                      'assets/shura_icons/forward.svg',
                                      width: 16,
                                      height: 16,
                                      color: widget.locked!
                                          ? Color(0xFFB9B5AC)
                                          : Color(0xFFACB9B3),
                                    ),
                                    Text(
                                     TranslationConstants.moveButton.t(context),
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
                  Flexible(
                    flex: 6,
                    child: Material(
                      color: Colors.white,
                      child: InkWell(
                        onTap: () {
                          locked!
                              ? onMoveButtonPressed(_fileBloc)
                              : onLockButtonPressed(_fileBloc);
                        },
                        child: Container(
                          decoration: !widget.locked!
                              ? BoxDecoration(
                                  border: Border(
                                  right: BorderSide(
                                      color: Color(0xFFE8EEEB), width: 1),
                                  left: BorderSide(
                                      color: Color(0xFFE8EEEB), width: 1),
                                ))
                              : BoxDecoration(
                                  border: Border(
                                  right: BorderSide(
                                      color: Color(0xFFE8EEEB), width: 1),
                                  left: BorderSide(
                                      color: Color(0xFFE8EEEB), width: 1),
                                )),
                          alignment: Alignment.center,
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            direction: Axis.horizontal,
                            children: <Widget>[
                              locked!
                                  ? SvgPicture.asset(
                                      'assets/shura_icons/forward.svg',
                                      width: 16,
                                      height: 16,
                                      color: locked!
                                          ? Color(0xFFB9B5AC)
                                          : Color(0xFFACB9B3),
                                    )
                                  : Icon(
                                      Icons.lock_outline,
                                      color: Color(0xFFACB9B3),
                                      size: 16,
                                    ),
                              Text(
                                locked! ?   TranslationConstants.moveButton.t(context) : TranslationConstants.lockButton.t(context),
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
                  Flexible(
                    flex: 6,
                    child: Material(
                      color: Colors.white,
                      child: InkWell(
                        onTap: () async {
                          onLikeButtonPressed(_fileBloc);
                        },
                        child: Container(
                          decoration: !locked!
                              ? BoxDecoration(
                                  border: Border(
                                  right: BorderSide(
                                      color: Color(0xFFE8EEEB), width: 1),
                                ))
                              : BoxDecoration(),
                          alignment: Alignment.center,
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            direction: Axis.horizontal,
                            children: <Widget>[
                              Icon(
                                locked! ? Icons.archive : Icons.thumb_up,
                                color: Color(0xFFACB9B3),
                                size: 16,
                              ),
                              Text(
                                locked!
                                    ? TranslationConstants.archive.t(context)
                                    : likedByMe!
                                        ? TranslationConstants.unlike.t(context)
                                        : TranslationConstants.likeButton.t(context),
                                style: TextStyle(
                                    color: locked!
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
                ]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
