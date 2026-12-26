import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/set_file_icon.dart';
import 'package:shura_app_v1/core/utilities/show_toast_message.dart';
import 'package:shura_app_v1/feature/domain/entities/bookmark.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/document_viewer/document_viewer_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/files_page.dart';

class BookMarkItemWidget extends StatefulWidget {
  final Bookmark bookmarkItem;

  BookMarkItemWidget({required this.bookmarkItem});

  @override
  _BookMarkItemWidgetState createState() => _BookMarkItemWidgetState();
}

class _BookMarkItemWidgetState extends State<BookMarkItemWidget> {
  bool isBookmark = true;
  void goToBookmarkedFile(context) {
    if (widget.bookmarkItem.type == 'f') {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.bookmarkItem.name! + TranslationConstants.Folders.t(context)),
          ),
          body: FilesPage(
            isExport: false,
            folderId: widget.bookmarkItem.sId,
          ),
        );
      }));
    } else {
      // BlocProvider.of<PagesBloc>(context)..dispatch(PageLoading(pageId: item.sId));
      Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        return DocumentViewerPage(
          pageId: widget.bookmarkItem.sId,
          name: widget.bookmarkItem.name,
        );
      }));
    }
  }

  void addOrRemovePageFromBookmarks(fileBloc) {
    setState(() {
      if (isBookmark) {
        isBookmark = false;
        removePageFromBookMark(fileBloc);
      } else {
        isBookmark = true;
        addPageToBookMark(fileBloc);
      }
    });
  }

  void addPageToBookMark(fileBloc) {
    showToastMessage(TranslationConstants.addPageToBookmarks.t(context));
    fileBloc.add(
        AddPageToBookMarkEvent(type: "p", pageId: widget.bookmarkItem.sId));
  }

  void removePageFromBookMark(fileBloc) {
    showToastMessage(TranslationConstants.removePageFromBookmarks.t(context));
    fileBloc.add(RemovePageFromBookMarkEvent(
        type: "p", pageId: widget.bookmarkItem.sId));
  }

  @override
  Widget build(BuildContext context) {
    final _fileBloc = BlocProvider.of<FileBloc>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Material(
        child: GestureDetector(
          onTap: () {
            goToBookmarkedFile(context);
          },
          child: Container(
            constraints: BoxConstraints(minHeight: 48),
            padding: EdgeInsets.only(top: 0, bottom: 0),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Color(0xFFE8EEEB), width: 1),
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
            child: Flex(
              direction: Axis.horizontal,
              children: <Widget>[
                Flexible(
                  flex: 1,
                  child: Container(
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      widget.bookmarkItem.type == 'f'
                          ? 'assets/shura_icons/shura-folder.svg'
                          : setFileIcon(widget.bookmarkItem.type!),
                      color: AppTheme.smaGreen,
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
                      widget.bookmarkItem.name!,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF444444)),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Flexible(
                  flex: 1,
                  child: InkWell(
                    onTap: () {
                      addOrRemovePageFromBookmarks(_fileBloc);
                    },
                    child: Container(
                      padding: EdgeInsets.all(8.0),
                      alignment: Alignment.center,
                      child: SvgPicture.asset(
                        'assets/shura_icons/bookmark.svg',
                        color: isBookmark ? Color(0xFFF0C65D) : Colors.grey,
                        height: 24,
                        width: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
