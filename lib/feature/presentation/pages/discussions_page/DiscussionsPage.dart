import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/widgets/discussions_bloc_widget.dart';
import '../../../../injection_container.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

//TODO: refactor widgets of this page
class DiscussionsPage extends StatefulWidget {
  final String? pageId;
  final String? token;
  final String? wsId;

  DiscussionsPage(
      {required this.pageId, required this.token, required this.wsId});

  @override
  State<DiscussionsPage> createState() => _DiscussionsPageState();
}

class _DiscussionsPageState extends State<DiscussionsPage> {
  late FileBloc fileBloc;

  @override
  void initState() {
    fileBloc = sl<FileBloc>();
    super.initState();
  }

  @override
  void dispose() {
    fileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
         TranslationConstants.discussionsPage.t(context),
        ),
      ),
      body: BlocProvider(
        create: (context) => fileBloc
          ..add(GetPageDiscussionsEvent(pageId: widget.pageId, filter: TranslationConstants.allFilter.t(context))),
        child: DiscussionsBlocWidget(
          token: widget.token,
          wsId: widget.wsId,
          pageId: widget.pageId,
        ),
      ),
    );
  }
}
