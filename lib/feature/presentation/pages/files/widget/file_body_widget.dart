import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/download_file.dart';
import 'package:shura_app_v1/core/utilities/show_toast_message.dart';
import 'package:shura_app_v1/feature/domain/entities/file/folder.dart';
import 'package:shura_app_v1/feature/domain/entities/file/page.dart';
import 'package:shura_app_v1/feature/domain/entities/file/tree.dart';
import 'package:shura_app_v1/feature/presentation/bloc/backdropped/back_dropped_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/export_page/export_discussion_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/document_viewer/document_viewer_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/widget/not_found_item_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/widget/page_list_item_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/widget/tree_item_splash_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/widget/tree_list_item_widget.dart';

import '../../../../../injection_container.dart';

class FileBodyWidget extends StatefulWidget {
  final bool isExport;
  final Tree? tree;
  final Function myCallBack;

  FileBodyWidget({required this.isExport, required this.myCallBack, this.tree});

  @override
  _FileBodyWidgetState createState() => _FileBodyWidgetState();
}

class _FileBodyWidgetState extends State<FileBodyWidget> {
  bool _activeProgressIndicator = false;
  List<Widget> _filesTreeItems = [];

  void _onFolderPressed(
      Folder folder, FileBloc fileBloc, BackDroppedBloc backDroppedBloc) {
    fileBloc.add(GetFolderAndPageEvent(folderId: folder.id));
    backDroppedBloc.add(PressBackEvent(isHome: false));
  }

  void onFolderBackPressed(
      FileBloc fileBloc, BackDroppedBloc backDroppedBloc, bool isHome) {
    if (!isHome) {
      String? folderId;

      if (widget.tree!.folderPath!.length == 1) {
        backDroppedBloc.add(PressBackEvent(isHome: true));
      }
      if (widget.tree!.folderPath!.length > 1) {
        folderId =
            widget.tree!.folderPath![widget.tree!.folderPath!.length - 2].sId;
      }
      fileBloc.add(GetFolderAndPageEvent(folderId: folderId));
    }
  }

  void _initPageTree() {
    final backDroppedBloc = sl<BackDroppedBloc>();
    _filesTreeItems.add(TreeListItemWidget(
      title: TranslationConstants.Home.t(context),
    ));

    _filesTreeItems.add(TreeItemSlashWidget());
    backDroppedBloc
        .add(PressBackEvent(isHome: widget.tree!.folderPath!.length == 0));
    //isHome = widget.tree.folderPath.length == 0;
    int fileTreeSize = widget.tree!.folderPath!.length;
    for (int i = 0; i < fileTreeSize; i++) {
      _filesTreeItems.insert(_filesTreeItems.length - 1, TreeItemSlashWidget());
      _filesTreeItems.insert(
        _filesTreeItems.length - 1,
        TreeListItemWidget(
          title: widget.tree!.folderPath![i].name,
          folderId: widget.tree!.folderPath![i].sId,
        ),
      );
    }
  }

  void openOtherTypeFile(Pages page) async {
    await downloadFile(page.downloadUrl!, page.name).then((value) {
      setState(() {
        _activeProgressIndicator = false;
      });
    });
  }

  void openShuraFile(Pages page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) {
        return DocumentViewerPage(
          pageId: page.sId,
          name: page.name,
        );
      }),
    );
  }

  void openFile(Pages page) {
    if (page.type != TranslationConstants.textType.t(context)) {
      openOtherTypeFile(page);
    } else {
      openShuraFile(page);
    }
  }

  String? pickUpPageId(
      {required Pages page,
      required ExportDiscussionBloc bloc,
      required String? selectedPageId,
      required bool isPageSelected}) {
    if (selectedPageId == page.sId) {
      bloc.add(SelectExportPageEvent(selectPageId: '', isPageSelected: false));
    } else {
      bloc.add(
          SelectExportPageEvent(selectPageId: page.sId, isPageSelected: true));
    }
    return page.sId;
  }

  void onFilePressed(
      {required Pages page,
      required ExportDiscussionBloc bloc,
      required String? selectedPageId,
      required bool isPageSelected}) {
    if (widget.isExport) {
      pickUpPageId(
          page: page,
          bloc: bloc,
          isPageSelected: isPageSelected,
          selectedPageId: selectedPageId);
    } else {
      openShuraFile(page);
    }
  }

  copyFolderUrl(folder) {
    String pageUrl =
        "https://shurasystem.com/v8/client/files?currentFolderId=${folder.id}";
    Clipboard.setData(ClipboardData(text: pageUrl)).then((value) {
      HapticFeedback.vibrate();
      showToastMessage(TranslationConstants.toastForfolderLinkCopy.t(context));
    });
  }

  @override
  void initState() {
    //_initPageTree();
    super.initState();
  }
@override
  void didChangeDependencies() {
     _initPageTree();
    super.didChangeDependencies();
  }
  @override
  Widget build(BuildContext context) {
    final _fileBloc = BlocProvider.of<FileBloc>(context);
    final _exportBloc = BlocProvider.of<ExportDiscussionBloc>(context);
    final _backDroppedBloc = BlocProvider.of<BackDroppedBloc>(context);

    Widget buildFileTree({Tree? tree}) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          //BackButton
          BlocBuilder<BackDroppedBloc, BackDroppedState>(
            builder: (context, state) {
              return Container(
                width: 40,
                height: 40,
                padding: EdgeInsets.all(0),
                child: GestureDetector(
                  onTap: () {
                    onFolderBackPressed(_fileBloc, _backDroppedBloc,
                        (state is BackPressedState ? state.isHome : true));
                  },
                  //Home or Arrow Back Icon
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                    child: Icon(
                      (state is BackPressedState ? state.isHome : true)
                          ? Icons.home
                          : Icons.arrow_upward,
                      color: AppTheme.smaGreen,
                      size: 20,
                    ),
                  ),
                ),
              );
            },
          ),
          //Files tree
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Container(
                constraints: BoxConstraints(minHeight: 40),
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                    color: Colors.white),
                child: Wrap(
                  children: _filesTreeItems,
                  direction: Axis.horizontal,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.start,
                  runAlignment: WrapAlignment.start,
                  spacing: 5,
                  runSpacing: 5,
                ),
              ),
            ),
          )
        ],
      );
    }

    Widget buildFolderListItem({required Folder folder}) {
      return GestureDetector(
          onTap: () {
            _onFolderPressed(folder, _fileBloc, _backDroppedBloc);
          },
          onLongPress: () {
            copyFolderUrl(folder);
          },
          child: Container(
            constraints: BoxConstraints(minHeight: 48),
            margin: EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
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
                      'assets/shura_icons/shura-folder.svg',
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
                      folder.name!,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF444444)),
                    ),
                  ),
                )
              ],
            ),
          ));
    }

    Widget buildFolderList({required List<Folder> list}) {
      return ListView.builder(
        physics: NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          Folder folder = list[index];
          return buildFolderListItem(folder: folder);
        },
        itemCount: list.length,
      );
    }

    Widget buildPageList({required List<Pages> list}) {
      return ListView.builder(
        physics: NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          Pages page = list[index];
          return BlocBuilder<ExportDiscussionBloc, ExportDiscussionState>(
            builder: (context, state) {
              return PageListItemWidget(
                page: page,
                isExport: widget.isExport,
                activeProgressIndicator: _activeProgressIndicator,
                onItemTap: () {
                  state is ExportPageSelectedState
                      ? onFilePressed(
                          page: page,
                          bloc: _exportBloc,
                          selectedPageId: state.selectedPageId,
                          isPageSelected: state.isPageSelected,
                        )
                      : onFilePressed(
                          page: page,
                          bloc: _exportBloc,
                          selectedPageId: '',
                          isPageSelected: false,
                        );
                },
              );
            },
          );
        },
        itemCount: list.length,
      );
    }

    Widget buildFolderOrPageTitle({required int itemNum, String? title}) {
      return itemNum > 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 0),
              child: Text(
                title!,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF8DB0A0)),
              ),
            )
          : SizedBox();
    }

    return LoadingOverlay(
      opacity: 0.1,
      progressIndicator: CircularProgressIndicator(),
      color: AppTheme.smaGreen,
      isLoading: _activeProgressIndicator,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildFileTree(tree: widget.tree),
            (widget.tree!.folders!.isEmpty && widget.tree!.pages!.isEmpty)
                ? Expanded(
                    child: NotFoundItemWidget(
                    message: TranslationConstants.NoFilesFound.t(context),
                  ))
                : Expanded(
                    child: ListView(
                    shrinkWrap: true,
                    children: [
                      SizedBox(height: 16),
                      buildFolderOrPageTitle(
                          itemNum: widget.tree!.folders!.length,
                          title: TranslationConstants.Folders.t(context)),
                      buildFolderList(list: widget.tree!.folders!),
                      SizedBox(height: 8),
                      buildFolderOrPageTitle(
                          itemNum: widget.tree!.pages!.length, title:TranslationConstants.Pages.t(context)),
                      buildPageList(list: widget.tree!.pages!),
                    ],
                  ))
          ],
        ),
      ),
    );
  }
}
