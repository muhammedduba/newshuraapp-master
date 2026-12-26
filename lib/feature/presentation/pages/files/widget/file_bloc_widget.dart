import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/core/utilities/page_error_widget.dart';
import 'package:shura_app_v1/feature/domain/entities/file/tree.dart';
import 'package:shura_app_v1/feature/presentation/bloc/backdropped/back_dropped_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/export_page/export_discussion_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/document_viewer/document_viewer_page.dart';
import 'file_body_widget.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';

class FileBlocWidget extends StatefulWidget {
  final String? linkWsId;
  final String? linkPageId;
  final bool isExport;

  FileBlocWidget({required this.isExport, this.linkPageId, this.linkWsId});

  @override
  _FileBlocWidgetState createState() => _FileBlocWidgetState();
}

class _FileBlocWidgetState extends State<FileBlocWidget> {
  Tree? gTree;
  bool isSearchFocused = false;
  bool isFolderEmpty = false;
  TextEditingController searchTextEditingController = TextEditingController();

  bool onFolderBackPressed(FileBloc fileBloc, bool isHome) {
    if (isFolderEmpty) {
      String? folderId;
      if (gTree!.folderPath!.length >= 1) {
        folderId = gTree!.folderPath![gTree!.folderPath!.length - 1].sId;
      }
      fileBloc.add(GetFolderAndPageEvent(folderId: folderId));
      return false;
    } else if (!isHome) {
      String? folderId;
      if (gTree!.folderPath!.length > 1)
        folderId = gTree!.folderPath![gTree!.folderPath!.length - 2].sId;
      fileBloc.add(GetFolderAndPageEvent(folderId: folderId));
      return false;
    } else {
      return true;
    }
  }

  goToDocumentViewPageFromLink(wsId, sId, cxt) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (cxt) {
        return DocumentViewerPage(
          wsId: wsId,
          pageId: sId,
          name: "",
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    FileBloc fileBloc = BlocProvider.of<FileBloc>(context);
    ExportDiscussionBloc exportBloc =
        BlocProvider.of<ExportDiscussionBloc>(context);
    return BlocBuilder<BackDroppedBloc, BackDroppedState>(
      builder: (context, state) {
        return WillPopScope(
          onWillPop: () async {
            return onFolderBackPressed(
                fileBloc, state is BackPressedState ? state.isHome : true);
          },
          child: Scaffold(
            backgroundColor: AppTheme.dashBoardBackgroundColor,
            appBar: widget.isExport
                ? AppBar(
                    title: Text(TranslationConstants.SelectedPage.t(context)))
                : AppBar(
                    title: Text(
                      TranslationConstants.Files.t(context),
                    ),
                    leading: GestureDetector(
                        onTap: () {
                          Scaffold.of(context).openDrawer();
                        },
                        child: Icon(Icons.menu)),
                    actions: [
                      isSearchFocused
                          ? Flexible(
                              flex: 1,
                              child: Container(
                                padding: EdgeInsets.all(10),
                                child: Material(
                                  borderRadius: BorderRadius.circular(10.0),
                                  color: Colors.white,
                                  elevation: 0.0,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 12.0, right: 12.0),
                                    child: TextFormField(
                                      controller: searchTextEditingController,
                                      decoration: InputDecoration(
                                        //  contentPadding: EdgeInsets.all(10),
                                        border: InputBorder.none,
                                        hintText: TranslationConstants
                                            .SearchInFiles.t(context),
                                        hintStyle: TextStyle(
                                            fontFamily: "Roboto", fontSize: 14),
                                        hintMaxLines: 1,
                                        alignLabelWithHint: true,
                                        icon: Icon(Icons.search),
                                      ),
                                      onChanged: (newValue) {
                                        if (newValue != "") {
                                          fileBloc.add(
                                              SearchInFolderAndPageEvent(
                                                  text: newValue));
                                        } else {
                                          fileBloc.add(
                                            GetFolderAndPageEvent(),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : SizedBox(),
                      Padding(
                        padding: EdgeInsets.only(
                            right: MediaQuery.of(context).size.width / 24),
                        child: IconButton(
                          icon: Icon(
                              isSearchFocused ? Icons.clear : Icons.search),
                          onPressed: () {
                            setState(() {
                              isSearchFocused = !isSearchFocused;
                              searchTextEditingController.text = '';
                            });
                          },
                        ),
                      )
                    ],
                  ),
            body: BlocListener<FileBloc, FileState>(
              listener: (context, state) {
                //if (state is FileGetDataFailure)
                //showSnackBarMessage(context, state.message!);
                if (state is FileGetTreeSuccessfully) {
                  if (widget.linkPageId != "" && widget.linkWsId != "") {
                    goToDocumentViewPageFromLink(
                        widget.linkWsId, widget.linkPageId, context);
                  }
                }
              },
              child: BlocBuilder<FileBloc, FileState>(
                builder: (context, state) {
                  if (state is FileGetTreeSuccessfully) {
                    if (state.tree!.folders!.isEmpty &&
                        state.tree!.pages!.isEmpty) {
                      isFolderEmpty = true;
                    } else {
                      isFolderEmpty = false;
                      gTree = state.tree;
                    }
                    return Center(
                      child: FileBodyWidget(
                        tree: state.tree,
                        isExport: widget.isExport,
                        myCallBack: () {
                          setState(() {});
                        },
                      ),
                    );
                  }
                  if (state is FileGetDataFailure) {
                    return PageErrorWidget(
                      onReloading: () {
                        fileBloc.add(GetFolderAndPageEvent());
                      },
                      errorMessage: state.message ?? '',
                    );
                  }
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                },
              ),
            ),
            bottomNavigationBar: widget.isExport
                ? BlocBuilder<ExportDiscussionBloc, ExportDiscussionState>(
                    builder: (context, state) {
                      return Container(
                        color: Color(0xFFF5F7F6),
                        height: 72,
                        padding: EdgeInsets.only(
                            left: 12, top: 12, bottom: 16, right: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          mainAxisSize: MainAxisSize.max,
                          children: <Widget>[
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  exportBloc.add(SelectExportPageEvent(
                                      selectPageId: "", isPageSelected: false));
                                  Navigator.pop(context, "");
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(3)),
                                    color: Colors.white,
                                    border: Border.all(
                                        color: Color(0xFFE8EEEB), width: 1),
                                  ),
                                  child: Center(
                                    child: Text(
                                      TranslationConstants.cancel.t(context),
                                      style: TextStyle(
                                          color: Color(0xFF444444),
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 12,
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  exportBloc.add(SelectExportPageEvent(
                                      selectPageId:
                                          (state is ExportPageSelectedState
                                              ? state.selectedPageId
                                              : ''),
                                      isPageSelected: false));
                                  Navigator.pop(
                                      context,
                                      state is ExportPageSelectedState
                                          ? state.selectedPageId
                                          : '');
                                  // selectedPageId = "";
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(3)),
                                    color: (state is ExportPageSelectedState
                                            ? state.isPageSelected
                                            : false)
                                        ? Color(0xFF39AC75)
                                        : Color(0xFF39AC75).withOpacity(0.5),
                                    border: Border.all(
                                        color: Color(0xFFE8EEEB), width: 1),
                                  ),
                                  child: Center(
                                    child: Text(
                                      TranslationConstants.export.t(context),
                                      style: TextStyle(
                                          color: Color(0xFFffffff),
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : SizedBox(),
          ),
        );
      },
    );
  }
}
