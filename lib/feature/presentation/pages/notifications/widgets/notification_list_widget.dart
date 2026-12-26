import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shura_app_v1/feature/domain/entities/notification/notify.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/notifications/widgets/notification_item_widget.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import '../../../../../injection_container.dart';

class NotificationsListWidget extends StatefulWidget {
  final List<Notify> notifies;
  final String folderId;

  NotificationsListWidget({required this.notifies, required this.folderId});

  @override
  _NotificationsListWidgetState createState() =>
      _NotificationsListWidgetState();
}

class _NotificationsListWidgetState extends State<NotificationsListWidget> {
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  int skip = 20;

  void _onRefresh() async {
    final FileBloc fileBloc = sl<FileBloc>();
    fileBloc.add(RefreshNotificationsEvent(
        folderId: widget.folderId,
        notifyList: widget.notifies,
        controller: _refreshController));
  }

  @override
  Widget build(BuildContext context) {
    void _onLoading() async {
      print('pull');
      print('$skip');
      final FileBloc fileBloc = BlocProvider.of<FileBloc>(context);

      fileBloc.add(GetNewNotificationsEvent(
          folderId: widget.folderId,
          notifyList: widget.notifies,
          controller: _refreshController,
          skip: skip));

      if (mounted)
        setState(() {
          skip += 20;
        });
    }

    return SmartRefresher(
      enablePullDown: true,
      enablePullUp: true,
      header: WaterDropHeader(),
      footer: CustomFooter(
        builder: (BuildContext context, LoadStatus? mode) {
          Widget? body;
          final testStyle =
              TextStyle(fontWeight: FontWeight.bold, color: Colors.grey);
          if (mode == LoadStatus.idle) {
            body = Text(
              TranslationConstants.pullUpToLoadMessages.t(context),
              style: testStyle,
            );
          } else if (mode == LoadStatus.loading) {
            body = CupertinoActivityIndicator();
          } else if (mode == LoadStatus.failed) {
            body = Text(TranslationConstants.loadFailedClickRetry.t(context),
                style: testStyle);
          } else if (mode == LoadStatus.canLoading) {
            body = Text(TranslationConstants.releaseToLoadMore.t(context),
                style: testStyle);
          } else if (mode == LoadStatus.noMore) {
            //TODO:translate this sentance
            body = Text("No more Notifications", style: testStyle);
          }
          return Container(
            height: 55.0,
            child: Center(child: body),
          );
        },
      ),
      controller: _refreshController,
      reverse: false,
      onLoading: _onLoading,
      onRefresh: _onRefresh,
      child: ListView.builder(
        itemCount: widget.notifies.length,
        itemBuilder: (context, index) {
          Notify notify = widget.notifies[index];
          return NotificationItemWidget(
            notify: notify,
          );
        },
      ),
    );
  }
}
