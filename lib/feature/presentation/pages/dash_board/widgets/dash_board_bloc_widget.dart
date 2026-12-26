import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/widget/not_found_item_widget.dart';
import 'discussions_list_widget.dart';
import 'mentions_list_widget.dart';

class DashBoardBlocWidget extends StatefulWidget {
  final bool isMentions;
  final String? filter;

  DashBoardBlocWidget({this.isMentions = false, required this.filter});

  @override
  _DashBoardBlocWidgetState createState() => _DashBoardBlocWidgetState();
}

class _DashBoardBlocWidgetState extends State<DashBoardBlocWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.dashBoardBackgroundColor,
      body: BlocBuilder<FileBloc, FileState>(
        builder: (context, state) {
          if (state is GetDashBoardDiscussionsSuccessFully) {
            return widget.isMentions
                ? MentionDashBoardListWidget(discussionList: state.discussions)
                : DiscussionDashBoardListWidget(
                    discussionList: state.discussions,
                    filter: widget.filter,
                  );
          }
          if (state is FileGetDataFailure)
            return Center(
              child: NotFoundItemWidget(message: TranslationConstants.someThingWentWrong.t(context))
            );
          return Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}
