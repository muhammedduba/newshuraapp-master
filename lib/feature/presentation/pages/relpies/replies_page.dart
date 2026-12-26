import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/relpies/widgets/replay_bloc_widget.dart';
import '../../../../injection_container.dart';

//TODO: refactor widgets of this page
class RepliesPage extends StatefulWidget {
  final Discussion? discussion;
  final String? token;
  final bool? isArchive;
  final bool? likedByMe;
  final int? likesCount;

  RepliesPage(
      {this.discussion,
      this.token,
      this.isArchive,
      this.likedByMe,
      this.likesCount});
  @override
  State<RepliesPage> createState() => _RepliesPageState();
}

class _RepliesPageState extends State<RepliesPage> {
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
      backgroundColor: AppTheme.dashBoardBackgroundColor,
      appBar: AppBar(
        title: Text(TranslationConstants.repliesPage.t(context)),
      ),
      body: BlocProvider(
        create: (context) => fileBloc
          ..add(
            GetDiscussionReplyEvent(discussionId: widget.discussion!.sId),
          ),
        child: ReplyBlocWidget(
          discussion: widget.discussion,
          isArchive: widget.isArchive,
          likedByMe: widget.likedByMe,
          likesCount: widget.likesCount,
        ),
      ),
    );
  }
}
