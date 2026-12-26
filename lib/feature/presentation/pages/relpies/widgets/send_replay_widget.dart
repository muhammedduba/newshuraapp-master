import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/scroll_list_down.dart';
import 'package:shura_app_v1/feature/domain/entities/file/reply.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';

class SendReplyWidget extends StatefulWidget {
  final String? discussionId;
  final String? pageId;
  final List<Reply>? replies;
  final ScrollController? scrollController;

  SendReplyWidget({
    this.discussionId,
    this.pageId,
    this.replies,
    this.scrollController,
  });

  @override
  _SendReplyWidgetState createState() => _SendReplyWidgetState();
}

class _SendReplyWidgetState extends State<SendReplyWidget> {
  TextEditingController _sendTextFieldController = TextEditingController();
  File? _imageFile;

  Future chooseFileFromPhone(FileBloc _replyBloc) async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null) {
      setState(() {
        _imageFile = File(result.files.single.path!);
        print("####" + _imageFile!.path);
      });
      scrollListDown(widget.scrollController, 400);
      //TODO:Remove userId
      _replyBloc.add(UploadAttachmentToReplayEvent(
          pageId: widget.pageId,
          discussionId: widget.discussionId,
          replayId: TranslationConstants.newReplay.t(context),
          file: _imageFile!.path,
          replayList: widget.replies));
    } else {
      // User canceled the picker
      _imageFile = null;
    }
  }

  void sendReplay(FileBloc _fileBloc) async {
    String text = _sendTextFieldController.text;

    print("**${_sendTextFieldController.text}**");

    _fileBloc.add(
      AddDiscussionReplyEvent(
          discussionId: widget.discussionId,
          text: text,
          replies: widget.replies),
    );
    _sendTextFieldController.clear();
    scrollListDown(widget.scrollController, 100);
  }

  @override
  Widget build(BuildContext context) {
    final _replyBloc = BlocProvider.of<FileBloc>(context);

    return Container(
      width: double.infinity,
      height: 55,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () async {
                await chooseFileFromPhone(_replyBloc);
              },
              child: SvgPicture.asset(
                'assets/shura_icons/attachment.svg',
                color: AppTheme.conversationInsertEmotionColor,
                width: 24,
                height: 24,
              ),
            ),
            Container(
              alignment: Alignment.center,
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                color: Color(0xFFCCCCCC),
                width: 1,
                height: 30,
              ),
            ),
            Expanded(
              child: Container(
                alignment: Alignment.center,
                child: TextField(
                  controller: _sendTextFieldController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(0.0),
                    hintText:TranslationConstants.replyField.t(context),
                    hintStyle:
                        TextStyle(fontSize: 14.0, color: Color(0xFFCCCCCCC)),
                    counterText: '',
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: 6,
                  minLines: 1,
                  onChanged: (data) {},
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                sendReplay(_replyBloc);
              },
              child: SvgPicture.asset(
                'assets/shura_icons/send.svg',
                color: AppTheme.smaGreen,
                width: 24,
                height: 24,
              ),
            )
          ],
        ),
      ),
    );
  }
}
