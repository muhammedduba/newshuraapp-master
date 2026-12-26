import 'package:flutter/material.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/domain/entities/file/page_data.dart';
import 'package:shura_app_v1/feature/domain/entities/file/page_info.dart';

import 'info_item_widget.dart';

class PageInfoBodyWidget extends StatelessWidget {
  final PageInfo? pageInfo;
  final PageData? pageData;

  PageInfoBodyWidget({this.pageInfo, this.pageData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        centerTitle: false,
        title: Text(
         TranslationConstants.pageInfo.t(context),
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        child: Container(
          color: Colors.grey.withOpacity(0.2),
          padding: EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Container(
              color: Colors.white,
              child: Flex(
                direction: Axis.vertical,
                children: <Widget>[
                  InfoItemWidget(
                      title: TranslationConstants.pageNameTitle.t(context), value: pageData!.name ?? ''),
                  InfoItemWidget(
                      title: TranslationConstants.creationTitle.t(context), value: pageData!.creator ?? ''),
                  InfoItemWidget(
                      title: TranslationConstants.creationDateTitle,
                      value: pageData!.createDate ?? ''),
                  InfoItemWidget(
                      title: TranslationConstants.wordCountTitle.t(context),
                      value: pageInfo!.wordCount.toString()),
                  InfoItemWidget(
                      title:TranslationConstants.editsTitle.t(context), value: pageInfo!.edits.toString()),
                  // InfoItem(title: 'Last Edit', value: pageInfo.lastEdit ?? ''),
                  InfoItemWidget(
                      title: TranslationConstants.discussionsTitle.t(context),
                      value: pageInfo!.discussions.toString()),
                  InfoItemWidget(
                      title: TranslationConstants.attachmentsTitle.t(context),
                      value: pageInfo!.attachments.toString()),
                  InfoItemWidget(
                    title: TranslationConstants.participantsTitle.t(context),
                    value:
                        pageInfo!.participants!.map((x) => x.name).join(' , '),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
