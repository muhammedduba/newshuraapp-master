import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/bloc/backdropped/back_dropped_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/export_page/export_discussion_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import '../../../../injection_container.dart';
import 'widget/file_bloc_widget.dart';

//TODO : test isHome when open file from outside the app

class FilesPage extends StatefulWidget {
  final bool isExport;
  final String? folderId;
  final Uri? linkUri;

  FilesPage({required this.isExport, this.linkUri, this.folderId});

  @override
  _FilesPageState createState() => _FilesPageState();
}

class _FilesPageState extends State<FilesPage> {
  String? linkFolderId = "";
  String? linkWsId = "";
  String? linkPageId = "";
  late FileBloc fileBloc;
  late ExportDiscussionBloc exportDiscussionBloc;
  late BackDroppedBloc backDroppedBloc;

  getFolderIdFromExternalLink() {
    if (widget.folderId == null) {
      if (widget.linkUri != null) {
        if (widget.linkUri!.pathSegments[2] == TranslationConstants.pathSegments.t(context)) {
          linkFolderId = widget.linkUri!.queryParameters['currentFolderId'];
        } else if ((widget.linkUri!.pathSegments[2] == "editPage")) {
          linkWsId = widget.linkUri!.queryParameters['wsId'];
          linkPageId = widget.linkUri!.queryParameters['pageId'];
        }
      }
    } else
      linkFolderId = widget.folderId;
  }

  @override
  void initState() {
    fileBloc = sl<FileBloc>();
    exportDiscussionBloc = sl<ExportDiscussionBloc>();
    backDroppedBloc = sl<BackDroppedBloc>();
    getFolderIdFromExternalLink();
    super.initState();
  }

  @override
  void dispose() {
    fileBloc.close();
    exportDiscussionBloc.close();
    backDroppedBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => fileBloc
            ..add(
              GetFolderAndPageEvent(folderId: linkFolderId ?? ""),
            ),
        ),
        BlocProvider(create: (context) => exportDiscussionBloc),
        BlocProvider(create: (context) => backDroppedBloc),
      ],
      child: FileBlocWidget(
        isExport: widget.isExport,
        linkPageId: linkPageId,
        linkWsId: linkWsId,
      ),
    );
  }
}
