import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/feedback/widgets/feedback_bloc_widget.dart';
import '../../../../injection_container.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
class FeedBackPage extends StatefulWidget {
  final User? user;

  FeedBackPage({this.user});

  @override
  State<FeedBackPage> createState() => _FeedBackPageState();
}

class _FeedBackPageState extends State<FeedBackPage> {
  late FeedbackBloc feedbackBloc;

  @override
  void initState() {
    feedbackBloc = sl<FeedbackBloc>();
    super.initState();
  }

  @override
  void dispose() {
    feedbackBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
       TranslationConstants.feedBack.t(context),
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: BlocProvider(
        create: (context) => feedbackBloc,
        child: FeedbackBlocWidget(user: widget.user),
      ),
    );
  }
}
