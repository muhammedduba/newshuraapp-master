import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/bloc/dash_board/dash_board_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

class SendReplayWidget extends StatefulWidget {
  final Discussion discussion;

  SendReplayWidget({required this.discussion});

  @override
  State<SendReplayWidget> createState() => _SendReplayWidgetState();
}

class _SendReplayWidgetState extends State<SendReplayWidget> {
  TextEditingController _sendTextFieldController = TextEditingController();
  File? _imageFile;

  Future chooseFileFromPhone(DashBoardBloc _replyBloc) async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null) {
      setState(() {
        _imageFile = File(result.files.single.path!);
      });
      _replyBloc.add(UploadDashBoardAttachmentToReplayEvent(
        pageId: widget.discussion.pageId,
        discussionId: widget.discussion.sId,
        replayCount: widget.discussion.repliesCount,
        replayId: TranslationConstants.newReplay.t(context),
        file: _imageFile!.path,
      ));
    } else {
      // User canceled the picker
      _imageFile = null;
    }
  }

  Future sendReplay(DashBoardBloc _replayBloc) async {
    String text = _sendTextFieldController.text;
    _replayBloc.add(
      AddDashBoardDiscussionReplyEvent(
          discussionId: widget.discussion.sId,
          replayCount: widget.discussion.repliesCount,
          text: text),
    );
    _sendTextFieldController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final _replyBloc = BlocProvider.of<DashBoardBloc>(context);

    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: AppTheme.borderDashBoardItemColor,
          ),
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4))),
      width: MediaQuery.of(context).size.width,
      height: ScreenUtil().setWidth(44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          children: [
            InkWell(
              onTap: () async {
                await chooseFileFromPhone(_replyBloc);
              },
              child: SvgPicture.asset(
                'assets/shura_icons/attachment.svg',
                color: AppTheme.conversationInsertEmotionColor,
                width: ScreenUtil().setSp(20),
                height: ScreenUtil().setSp(20),
              ),
            ),
            Container(
              height: 25,
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                color: Color(0xFFCCCCCC),
                width: 1,
                height: ScreenUtil().setSp(25),
              ),
            ),
            Expanded(
              child: Container(
                height: MediaQuery.of(context).size.height,
                child: TextField(
                  controller: _sendTextFieldController,
                  textAlign: TextAlign.start,
                  textAlignVertical: TextAlignVertical.top,
                  style: TextStyle(
                    color: AppTheme.greyDashBoardTitleColor,
                    fontSize: ScreenUtil().setSp(14),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: TranslationConstants.replyField.t(context),
                    contentPadding: EdgeInsets.only(bottom: 10),
                    hintStyle: TextStyle(
                      fontSize: ScreenUtil().setSp(12),
                      color: AppTheme.greyDashBoardSmallTextColor,
                    ),
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: 10,
                  minLines: 1,
                  onChanged: (data) {},
                ),
              ),
            ),
            GestureDetector(
              onTap: () async {
                await sendReplay(_replyBloc);
              },
              child: SvgPicture.asset(
                'assets/shura_icons/send.svg',
                color: AppTheme.smaGreen,
                width: ScreenUtil().setSp(20),
                height: ScreenUtil().setSp(20),
              ),
            )
          ],
        ),
      ),
    );
  }
}
