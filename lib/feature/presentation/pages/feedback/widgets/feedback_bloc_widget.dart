import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/show_toast_message.dart';
import 'package:shura_app_v1/core/utilities/snack_bar_message.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/presentation/bloc/feedback/feedback_bloc.dart';

class FeedbackBlocWidget extends StatefulWidget {
  final User? user;
  FeedbackBlocWidget({this.user});

  @override
  _FeedbackBlocWidgetState createState() => _FeedbackBlocWidgetState();
}

class _FeedbackBlocWidgetState extends State<FeedbackBlocWidget> {
  TextEditingController? _subjectController;

  TextEditingController? _descriptionController;

  @override
  void initState() {
    _subjectController = new TextEditingController(text: "");
    _descriptionController = new TextEditingController(text: "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _feedbackBloc = BlocProvider.of<FeedbackBloc>(context);

    _onSendFeedbackButtonPressed() {
      if (_subjectController!.text != "" &&
          _descriptionController!.text != "") {
        String message =
            _subjectController!.text + "\t" + _descriptionController!.text;
        _feedbackBloc.add(FeedbackButtonPressed(widget.user!.token,
            widget.user!.email, widget.user!.name, message));
      } else {
        showSnackBarMessage(
            context, TranslationConstants.feedbackSnackBarMessage.t(context));
      }
    }

    Widget _buildFeedBackForm() {
      return Container(
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              width: 1,
              color: Color(0xFFE8EEEB),
            )),
        padding: EdgeInsets.only(top: 8, right: 24, left: 24, bottom: 24),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          children: <Widget>[
            TextField(
                controller: _subjectController,
                style: TextStyle(fontSize: 16, color: Color(0xFF444444)),
                onChanged: (value) {},
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  labelText: TranslationConstants.subject.t(context),
                  labelStyle: TextStyle(color: Colors.grey, fontSize: 16),
                )),
            Padding(
              padding: EdgeInsets.only(top: 24),
              child: TextField(
                controller: _descriptionController,
                style: TextStyle(fontSize: 16, color: Color(0xFF444444)),
                onChanged: (value) {},
                keyboardType: TextInputType.multiline,
                minLines: 1,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: TranslationConstants.message.t(context),
                  labelStyle: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget _buildSendButton(state) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Container(
          child: ElevatedButton(
            onPressed: () {
              if (state is! FeedbackSendLoading) {
                _onSendFeedbackButtonPressed();
              }
            },
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
                  if (states.contains(MaterialState.pressed))
                    return AppTheme.smaGreen;
                  return AppTheme.smaGreen; // Use the component's default.
                },
              ),
            ),
            child: Container(
              height: 48,
              child: state is FeedbackSendLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        backgroundColor: Colors.white,
                      ),
                    )
                  : Center(
                      child: Text(
                       TranslationConstants.send.t(context),
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
            ),
          ),
        ),
      );
    }

    return BlocListener<FeedbackBloc, FeedbackState>(
      listener: (context, state) {
        if (state is FeedbackSendFailure) {
          showSnackBarMessage(context, state.errorMessage!);
        }
        if (state is FeedbackSendSuccessfully) {
          _subjectController!.clear();
          _descriptionController!.clear();
          showToastMessage(TranslationConstants.feedBackSentSuccessfully.t(context));
        }
      },
      child: BlocBuilder<FeedbackBloc, FeedbackState>(
        builder: (context, state) {
          return Container(
            color: Color(0xFFEEF1F0),
            padding: EdgeInsets.all(8),
            alignment: Alignment.topCenter,
            child: ListView(
              shrinkWrap: true,
              children: <Widget>[_buildFeedBackForm(), _buildSendButton(state)],
            ),
          );
        },
      ),
    );
  }
}
