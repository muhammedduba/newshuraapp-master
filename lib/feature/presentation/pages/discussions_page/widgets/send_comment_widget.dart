import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';


class SendCommentsWidget extends StatefulWidget {
  final String? token;
  final String? wsId;
  final String? pageId;
  final List<Discussion>? discussions;

  SendCommentsWidget(
      {this.token, this.wsId, this.pageId, required this.discussions});

  @override
  _SendCommentsWidgetState createState() => _SendCommentsWidgetState();
}

class _SendCommentsWidgetState extends State<SendCommentsWidget> {
  TextEditingController _sendTextFieldController = TextEditingController();
  late File _imageFile;

  void sendComment(FileBloc _fileBloc) {
    String text = _sendTextFieldController.text;

    print("**${_sendTextFieldController.text}**");
    _fileBloc.add(AddDiscussionToPageEvent(
        pageId: widget.pageId, text: text, discussions: widget.discussions));

    _sendTextFieldController.clear();
  }

  Future chooseFileFromPhone(FileBloc _fileBloc) async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null) {
      setState(() {
        _imageFile = File(result.files.single.path!);
        print("##" + _imageFile.path);
      });

      _fileBloc.add(UploadAttachmentToDiscussionEvent(
          pageId: widget.pageId,
          discussionId: TranslationConstants.discussionID.t(context),
          replayId: '',
          file: _imageFile.path,
          discussions: widget.discussions));
    } else {
      // User canceled the picker
    }
  }

  @override
  Widget build(BuildContext context) {
    final _fileBloc = BlocProvider.of<FileBloc>(context);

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
                await chooseFileFromPhone(_fileBloc);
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
                    hintText: TranslationConstants.typeAComment.t(context),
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
                sendComment(_fileBloc);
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
