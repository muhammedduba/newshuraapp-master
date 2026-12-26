import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/widgets/send_comment_widget.dart';
import 'discussion_item_widget.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

class DiscussionsBodyWidget extends StatelessWidget {
  final List<Discussion>? discussions;
  final String? pageId;
  final bool? showUploadingWidget;
  final ScrollController _scrollController = new ScrollController();

  DiscussionsBodyWidget(
      {this.discussions, this.pageId, this.showUploadingWidget});

  @override
  Widget build(BuildContext context) {
    Widget buildDiscussionsList() {
      return Column(
        children: [
          Expanded(
            child: discussions!.length > 0
                ? ListView.builder(
                    reverse: true,
                    controller: _scrollController,
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      Discussion discussion =
                          discussions!.reversed.toList()[index];
                      return DiscussionItemWidget(
                        discussion: discussion,
                        showUploadingWidget:
                            (index == 0) ? showUploadingWidget : false,
                      );
                    },
                    itemCount: discussions!.length,
                  )
                : Container(
                    alignment: Alignment.center,
                    child: ListView(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      children: <Widget>[
                        SvgPicture.asset(
                          'assets/shura_icons/no-discussions.svg',
                          height: 120,
                          width: 120,
                          color: Color(0xFFC4CCC8),
                        ),
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                               TranslationConstants.noDiscussionsFound.t(context),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF444444)),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
          ),
          SendCommentsWidget(
            pageId: pageId,
            discussions: discussions,
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.pagesBackgroundColor,
      body: buildDiscussionsList(),
    );
  }
}
