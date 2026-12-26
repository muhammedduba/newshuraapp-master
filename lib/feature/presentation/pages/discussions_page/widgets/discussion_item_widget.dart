import 'package:auto_direction/auto_direction.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/launch_url.dart';
import 'package:shura_app_v1/core/utilities/parst_html_text_span.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/widgets/upload_file_item_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/files_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/relpies/replies_page.dart';
import 'image_viewer_widget.dart';

class DiscussionItemWidget extends StatefulWidget {
  final Discussion? discussion;
  final bool? showUploadingWidget;

  DiscussionItemWidget({this.discussion, this.showUploadingWidget});

  @override
  _DiscussionItemWidgetState createState() => _DiscussionItemWidgetState();
}

class _DiscussionItemWidgetState extends State<DiscussionItemWidget> {
  bool locked = false;
  bool likedByMe = false;
  bool isDiscussionVisible = true;
  int? likesCount = 0;

  void manageDiscussionState() {
    likesCount = widget.discussion!.likeCount;
    likedByMe = widget.discussion!.likedByMe == 1;
    int? discussionState = widget.discussion!.state;
    if (discussionState == 0)
      locked = false;
    else if (discussionState == 1)
      locked = true;
    else if (discussionState == 4) isDiscussionVisible = false;
  }

  void onLikeButtonPressed(FileBloc fileBloc) {
    fileBloc.add(
        AddLikeToDiscussionEvent(id: widget.discussion!.sId, type: TranslationConstants.commentType.t(context)));
    setState(() {
      if (likedByMe) {
        likedByMe = false;
        likesCount = likesCount! - 1;
      } else {
        likedByMe = true;
        likesCount = likesCount! + 1;
      }
    });
  }

  void onLockButtonPressed(FileBloc fileBloc) {
    if (locked == false) {
      fileBloc.add(SetDiscussionsStateEvent(
          discussionId: widget.discussion!.sId, state: "1"));
      setState(() {
        locked = true;
      });
    } else if (locked == true) {
      fileBloc.add(SetDiscussionsStateEvent(
          discussionId: widget.discussion!.sId, state: "4"));
      setState(() {
        isDiscussionVisible = false;
      });
    } else if (widget.discussion!.state == 4) {
      //to be sure
    }
  }

  onMoveDiscussionToPage(FileBloc fileBloc) async {
    final pageId = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FilesPage(isExport: true),
      ),
    );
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
    manageDiscussionState();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _fileBloc = BlocProvider.of<FileBloc>(context);

    return Column(
      children: [
        isDiscussionVisible
            ? Container(
                margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Text(
                              widget.discussion!.writer!,
                              style: TextStyle(
                                  color: locked
                                      ? Color(0xFFB0A48D)
                                      : Color(0xFF8DB0A0),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Text(
                                widget.discussion!.lastOpenDate!,
                                style: TextStyle(
                                    color: locked
                                        ? Color(0xFFB0AA9E)
                                        : Colors.grey,
                                    fontSize: 12),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onLikeButtonPressed(_fileBloc);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Icon(
                                    Icons.thumb_up,
                                    color: likedByMe
                                        ? locked
                                            ? Color(0xFFD1A847)
                                            : AppTheme.smaGreen
                                        : Color(0xFFACB9B3),
                                    size: 16,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '$likesCount',
                                  style: TextStyle(
                                      color: likedByMe
                                          ? locked
                                              ? Color(0xFFD1A847)
                                              : AppTheme.smaGreen
                                          : Color(0xFFACB9B3),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 12.0,
                    ),
                    Container(
                      padding:
                          const EdgeInsets.only(right: 20, left: 8, bottom: 5),
                      child: widget.discussion!.type == TranslationConstants.textType.t(context)
                          ? AutoDirection(
                              text: widget.discussion!.content ?? '',
                              child: RichText(
                                text: TextSpan(
                                    style: TextStyle(
                                      color: locked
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
                                            builder: (context) =>
                                                ImageViewerWidget(
                                                  imageUrl:
                                                      widget.discussion!.url,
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
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(5)),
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
                                                  color: locked
                                                      ? Color(0xFFEDEAE3)
                                                      : AppTheme
                                                          .messageFileFromHimIconBackgroundColor,
                                                  shape: BoxShape.circle),
                                              child: SvgPicture.asset(
                                                'assets/shura_icons/attachment.svg',
                                                height: 24,
                                                width: 24,
                                                color: locked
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
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  padding:
                                                      EdgeInsets.only(left: 8),
                                                  child: Text(
                                                    widget
                                                        .discussion!.fileName!,
                                                    textAlign: TextAlign.left,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        color:
                                                            Color(0xFF5D94B9),
                                                        fontWeight:
                                                            FontWeight.w700),
                                                  ),
                                                ),
                                                flex: 1,
                                              ),
                                              Flexible(
                                                child: Container(
                                                  padding:
                                                      EdgeInsets.only(left: 8),
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    widget.discussion!.size!,
                                                    textAlign: TextAlign.left,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            Color(0xFFBBBBBB),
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
                    widget.discussion!.repliesCount != 0
                        ? Container(
                            height: 30,
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Flex(
                              direction: Axis.horizontal,
                              children: <Widget>[
                                Flexible(
                                  flex: 6,
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                          MaterialPageRoute(builder: (context) {
                                        return RepliesPage(
                                          discussion: widget.discussion,
                                          isArchive: locked,
                                          likesCount: likesCount,
                                          likedByMe: likedByMe,
                                        );
                                      }));
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 4.0),
                                        child: Text(
                                          '${widget.discussion!.repliesCount} '+ TranslationConstants.repliesPart.t(context),
                                          style: TextStyle(
                                              color: locked
                                                  ? Color(0xFFD1A847)
                                                  : AppTheme.smaGreen,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12),
                                        ),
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
                      child: Flex(
                        direction: Axis.horizontal,
                        children: <Widget>[
                          Flexible(
                            flex: 6,
                            child: Material(
                              color: Colors.white,
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                      MaterialPageRoute(builder: (context) {
                                    return RepliesPage(
                                      discussion: widget.discussion,
                                      isArchive: locked,
                                      likesCount: likesCount,
                                      likedByMe: likedByMe,
                                    );
                                  }));
                                },
                                child: Container(
                                  decoration: BoxDecoration(),
                                  alignment: Alignment.center,
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 4,
                                    direction: Axis.horizontal,
                                    children: <Widget>[
                                      Icon(
                                        locked
                                            ? Icons.remove_red_eye
                                            : Icons.reply,
                                        color: locked
                                            ? Color(0xFFB9B5AC)
                                            : Color(0xFFACB9B3),
                                        size: 16,
                                      ),
                                      Text(
                                        locked ? TranslationConstants.view.t(context) : TranslationConstants.reply.t(context),
                                        style: TextStyle(
                                            color: locked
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
                                  onMoveDiscussionToPage(_fileBloc);
                                },
                                child: Container(
                                  decoration: !locked
                                      ? BoxDecoration(
                                          border: Border(
                                          right: BorderSide(
                                              color: Color(0xFFE8EEEB),
                                              width: 1),
                                          left: BorderSide(
                                              color: Color(0xFFE8EEEB),
                                              width: 1),
                                        ))
                                      : BoxDecoration(
                                          border: Border(
                                          right: BorderSide(
                                              color: Color(0xFFE8EEEB),
                                              width: 1),
                                          left: BorderSide(
                                              color: Color(0xFFE8EEEB),
                                              width: 1),
                                        )),
                                  alignment: Alignment.center,
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 4,
                                    direction: Axis.horizontal,
                                    children: <Widget>[
                                      SvgPicture.asset(
                                        'assets/shura_icons/forward.svg',
                                        width: 16,
                                        height: 16,
                                        color: locked
                                            ? Color(0xFFB9B5AC)
                                            : Color(0xFFACB9B3),
                                      ),
                                      Text(
                                       TranslationConstants.moveButton.t(context),
                                        style: TextStyle(
                                            color: locked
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
                                  onLockButtonPressed(_fileBloc);
                                },
                                child: Container(
                                  decoration: !locked
                                      ? BoxDecoration(
                                          border: Border(
                                          right: BorderSide(
                                              color: Color(0xFFE8EEEB),
                                              width: 1),
                                        ))
                                      : BoxDecoration(),
                                  alignment: Alignment.center,
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 4,
                                    direction: Axis.horizontal,
                                    children: <Widget>[
                                      Icon(
                                        locked
                                            ? Icons.archive
                                            : Icons.lock_outline,
                                        color: locked
                                            ? Color(0xFFB9B5AC)
                                            : Color(0xFFACB9B3),
                                        size: 16,
                                      ),
                                      Text(
                                        locked ? TranslationConstants.archive.t(context) : TranslationConstants.lockButton.t(context),
                                        style: TextStyle(
                                            color: locked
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
              )
            : SizedBox(),
        widget.showUploadingWidget! ? UploadingFileItemWidget() : SizedBox(),
      ],
    );
  }
}
