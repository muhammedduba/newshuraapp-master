import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/bloc/dash_board/dash_board_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/dash_board/widgets/dash_board_bloc_widget.dart';
import '../../../../injection_container.dart';

class DashBoardPage extends StatefulWidget {
  DashBoardPage();

  @override
  State<DashBoardPage> createState() => _DashBoardPageState();
}

class _DashBoardPageState extends State<DashBoardPage> {
  late FileBloc fileBloc;
  late DashBoardBloc dashBoardBloc;
   //TODO:problem in add language for (items and dropdownvalue)
  final items = ['New Discussions', 'Open Discussions', 'Mentions'];
  String? dropDownValue = "New Discussions";

  @override
  void initState() {
    super.initState();
    fileBloc = sl<FileBloc>();
    dashBoardBloc = sl<DashBoardBloc>();
    fileBloc.add(GetDashBoardDiscussionsEvent(skip: 0, filter: dropDownValue));
  }

  @override
  void dispose() {
    super.dispose();
    fileBloc.close();
    dashBoardBloc.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text(TranslationConstants.dashBoard.t(context)),
        leading: GestureDetector(
          onTap: () {
            Scaffold.of(context).openDrawer();
          },
          child: Icon(
            Icons.menu,
          ),
        ),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton(
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
              icon: Icon(
                Icons.keyboard_arrow_down_sharp,
                color: Colors.white,
              ),
              onChanged: (dynamic newValue) {
                if (newValue != dropDownValue) {
                  setState(() {
                    dropDownValue = newValue;
                  });
                  fileBloc.add(GetDashBoardDiscussionsEvent(
                      skip: 0, filter: dropDownValue));
                }
              },
            ),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => fileBloc,
          ),
          BlocProvider(
            create: (context) => dashBoardBloc,
          ),
        ],
        child: DashBoardBlocWidget(
          filter: dropDownValue,
          isMentions: dropDownValue == 'Mentions' ? true : false,
        ),
      ),
    );
  }
}
