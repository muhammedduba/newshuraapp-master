import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/bloc/profile/update_profile_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/profile_info/profile_info_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/profile/widgets/profile_bloc_widget.dart';
import '../../../../injection_container.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ProfileInfoBloc profileInfoBloc;
  late UpdateProfileBloc updateProfileBloc;

  @override
  void initState() {
    profileInfoBloc = sl<ProfileInfoBloc>();
    updateProfileBloc = sl<UpdateProfileBloc>();
    super.initState();
  }

  @override
  void dispose() {
    profileInfoBloc.close();
    updateProfileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEF1F0),
      appBar: AppBar(
        title: Text(
          TranslationConstants.profileSettings.t(context),

          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: InkWell(
            onTap: () {
              //Phoenix.rebirth(context);
              Navigator.of(context).pop();
            },
            child: Icon(Icons.arrow_back)),
      ),
      body: MultiBlocProvider(providers: [
        BlocProvider(
          create: (context) => updateProfileBloc,
        ),
        BlocProvider(
          create: (context) => profileInfoBloc..add(GetProfileInfoEvent()),
        ),
      ], child: ProfileBlocWidget()),
    );
  }
}
