import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/common/constants/app_constants.dart';
import 'package:shura_app_v1/core/utilities/shared_prefrences.dart';
import 'package:shura_app_v1/core/utilities/show_toast_message.dart';
import 'package:shura_app_v1/feature/domain/entities/file/page.dart';
import 'package:shura_app_v1/feature/presentation/bloc/export_page/export_discussion_bloc.dart';

class PageListItemWidget extends StatefulWidget {
  final Pages page;
  final bool isExport;
  final bool activeProgressIndicator;
  final Function onItemTap;

  PageListItemWidget({
    required this.page,
    required this.isExport,
    required this.activeProgressIndicator,
    required this.onItemTap,
  });

  @override
  _PageListItemWidgetState createState() => _PageListItemWidgetState();
}

class _PageListItemWidgetState extends State<PageListItemWidget> {
  bool? activeProgressIndicator;

  String setFileIcon(String type) {
    if (type.toLowerCase() == 'text') {
      return 'assets/shura_icons/shurapage.svg';
    } else if (type.toLowerCase() == 'googleDrive') {
      return 'assets/shura_icons/drive_page.svg';
    } else if (type.toLowerCase() == 'doc' ||
        type.toLowerCase() == 'docx' ||
        type.toLowerCase() == 'rtf') {
      return 'assets/shura_icons/word_page.svg';
    } else if (type.toLowerCase() == 'xlsx' ||
        type.toLowerCase() == 'xls' ||
        type.toLowerCase() == 'xml') {
      return 'assets/shura_icons/excel_page.svg';
    } else if (type.toLowerCase() == 'pptx' ||
        type.toLowerCase() == 'ppt' ||
        type.toLowerCase() == 'pptm' ||
        type.toLowerCase() == 'pot') {
      return 'assets/shura_icons/powerpoint_page.svg';
    } else if (type.toLowerCase() == 'zip' ||
        type.toLowerCase() == 'rar' ||
        type.toLowerCase() == 'ios' ||
        type.toLowerCase() == 'jar' ||
        type.toLowerCase() == 'tar' ||
        type.toLowerCase() == 'gzip') {
      return 'assets/shura_icons/zip_page.svg';
    } else if (type.toLowerCase() == 'mp3' ||
        type.toLowerCase() == 'mp4' ||
        type.toLowerCase() == 'm4a' ||
        type.toLowerCase() == 'wav' ||
        type.toLowerCase() == 'flac' ||
        type.toLowerCase() == 'aac' ||
        type.toLowerCase() == 'wma') {
      return 'assets/shura_icons/audio_page.svg';
    } else if (type.toLowerCase() == 'png' ||
        type.toLowerCase() == 'jpeg' ||
        type.toLowerCase() == 'jpg' ||
        type.toLowerCase() == 'jpe' ||
        type.toLowerCase() == 'gif' ||
        type.toLowerCase() == 'jfif' ||
        type.toLowerCase() == 'tiff' ||
        type.toLowerCase() == 'svg') {
      return 'assets/shura_icons/image_page.svg';
    } else if (type.toLowerCase() == 'mp4' ||
        type.toLowerCase() == 'vob' ||
        type.toLowerCase() == 'avi' ||
        type.toLowerCase() == 'ogg' ||
        type.toLowerCase() == 'ogv' ||
        type.toLowerCase() == 'mov' ||
        type.toLowerCase() == 'mpeg' ||
        type.toLowerCase() == 'mpg' ||
        type.toLowerCase() == 'm4v') {
      return 'assets/shura_icons/video_page.svg';
    } else if (type.toLowerCase() == 'pub') {
      return 'assets/shura_icons/publisher_page.svg';
    } else if (type.toLowerCase() == 'accdb' ||
        type.toLowerCase() == 'mdb' ||
        type.toLowerCase() == 'accdt') {
      return 'assets/shura_icons/access_page.svg';
    } else
      return 'assets/shura_icons/other_page.svg';
  }

  copyPageUrl() async {
    final wsId = await spGetValue(AppConstants.WORK_SPACE_ID);
    String pageUrl =
        "https://shurasystem.com/v8/client/editPage?pageId=${widget.page.sId}&wsId=$wsId";
    Clipboard.setData(ClipboardData(text: pageUrl)).then((value) {
      HapticFeedback.vibrate();
      showToastMessage(TranslationConstants.toastForPageLinkCopy.t(context));
    });
  }

  @override
  void initState() {
    //selectedPageId = "";
    activeProgressIndicator = widget.activeProgressIndicator;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //pageSelected = selectedPageId == widget.page.sId;

    return GestureDetector(
      onTap: () {
        widget.onItemTap();
      },
      onLongPress: () {
        copyPageUrl();
      },
      child: BlocBuilder<ExportDiscussionBloc, ExportDiscussionState>(
        builder: (context, state) {
          return Container(
            constraints: BoxConstraints(minHeight: 48),
            margin: EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: (state is ExportPageSelectedState
                      ? state.selectedPageId == widget.page.sId
                      : false)
                  ? AppTheme.smaGreen
                  : Colors.white,
              // 1 smaGreen
              border: Border.all(color: Color(0xFFE8EEEB), width: 1),
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
            child: Flex(
              direction: Axis.horizontal,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Flexible(
                  flex: 1,
                  child: Container(
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      setFileIcon(widget.page.type!),
                      color: (state is ExportPageSelectedState
                              ? state.selectedPageId == widget.page.sId
                              : false)
                          ? Colors.white
                          : AppTheme.smaGreen, // 2 white
                      height: 20,
                      width: 20,
                    ),
                  ),
                ),
                Flexible(
                  flex: 5,
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.page.name!,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: (state is ExportPageSelectedState
                                ? state.selectedPageId == widget.page.sId
                                : false)
                            ? Colors.white
                            : Color(0xFF444444), // 3 white
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
