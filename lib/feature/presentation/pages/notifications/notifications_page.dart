import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/notifications/widgets/notifications_bloc_widget.dart';
import '../../../../injection_container.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

class NotificationsPage extends StatefulWidget {
  final String folderId;
  final Function onTab;

  NotificationsPage({required this.folderId, required this.onTab});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late FileBloc fileBloc;

  @override
  void initState() {
    fileBloc = sl<FileBloc>();
    super.initState();
  }

  @override
  void dispose() {
    fileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        widget.onTab();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(TranslationConstants.Notifications.t(context)),
          leading: GestureDetector(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            child: Icon(Icons.menu),
          ),
        ),
        body: BlocProvider(
          create: (context) => fileBloc
            ..add(GetNotificationsEvent(folderId: widget.folderId, skip: 0)),
          child: NotificationsBlocWidget(
            fileBloc: fileBloc,
            folderId: widget.folderId,
          ),
        ),
      ),
    );
  }
}
