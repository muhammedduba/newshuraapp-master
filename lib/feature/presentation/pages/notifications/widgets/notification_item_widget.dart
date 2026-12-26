import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/parst_html_text_span.dart';
import 'package:shura_app_v1/feature/domain/entities/notification/notify.dart';
import 'package:shura_app_v1/feature/presentation/pages/document_viewer/document_viewer_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/files_page.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

class NotificationItemWidget extends StatefulWidget {
  final Notify notify;

  NotificationItemWidget({
    required this.notify,
  });

  @override
  _NotificationItemWidgetState createState() => _NotificationItemWidgetState();
}

class _NotificationItemWidgetState extends State<NotificationItemWidget> {
  bool isOpened = false;
  bool isDeleted = false;
  late bool isFolder;

  @override
  void initState() {
    isFolder = widget.notify.type != 'page';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return isDeleted
        ? SizedBox()
        : Container(
            color: Colors.white,
            child: ExpansionTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                    color: Color(0xFFE4EEE9), shape: BoxShape.circle),
                child: Center(
                  child: SvgPicture.asset(
                    isFolder
                        ? 'assets/shura_icons/shura-folder.svg'
                        : 'assets/shura_icons/page.svg',
                    color: Color(0xFF56AB82),
                    width: 20,
                    height: 20,
                  ),
                ),
              ),
              title: GestureDetector(
                  onTap: () {
                    if (isFolder) {
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (context) {
                        return Scaffold(
                          appBar: AppBar(
                            title: Text(
                                '${widget.notify.name} ${TranslationConstants.Folders.t(context)}'),
                          ),
                          body: FilesPage(
                            isExport: false,
                            folderId: widget.notify.sId,
                          ),
                        );
                      }));
                    } else {
                      // BlocProvider.of<PagesBloc>(context)..dispatch(PageLoading(pageId: item.sId));
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (context) {
                        return DocumentViewerPage(
                          pageId: widget.notify.sId,
                          name: widget.notify.name,
                        );
                      }));
                    }
                  },
                  child: Container(
                    height: 72,
                    child: Flex(
                      direction: Axis.vertical,
                      children: <Widget>[
                        Flexible(
                          flex: 1,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${widget.notify.name}',
                              maxLines: 1,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF444444),
                                  fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Flexible(
                          flex: 1,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            child: isOpened
                                ? Row(
                                    children: <Widget>[
                                      GestureDetector(
                                        onTap: () async {
                                          // await ActivitiesApi()
                                          //     .clearAllActivitiesOnElement(
                                          //         eId: widget.item.sId,
                                          //         type: widget.item.type);
                                          // setState(() {
                                          //   isDeleted = true;
                                          // });
                                          // BlocProvider.of<ActivitiesBloc>(context)..dispatch(FetchActivities());
                                        },
                                        child: Container(
                                          height: 24,
                                          child: Text(
                                            TranslationConstants.ClearAll.t(
                                                context),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF39AC75),
                                                fontWeight: FontWeight.w400),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                    ],
                                  )
                                : Row(
                                    children: <Widget>[
                                      Container(
                                        color: Color(0xFFEFE7DC),
                                        height: 24,
                                        alignment: Alignment.center,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 0),
                                          child: Text(
                                            '${widget.notify.data!.length} ${TranslationConstants.Updates.t(context)}',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFFE5A300),
                                                fontWeight: FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      widget.notify.data!
                                                  .where((x) =>
                                                      x.activityType == '-3')
                                                  .toList()
                                                  .length >
                                              0
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 8),
                                              child: Container(
                                                color: Color(0xFFEEE4E4),
                                                height: 24,
                                                alignment: Alignment.center,
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                          .symmetric(
                                                      horizontal: 8,
                                                      vertical: 0),
                                                  child: Text(
                                                    TranslationConstants
                                                        .Mentioned.t(context),
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            Color(0xFFCD4141),
                                                        fontWeight:
                                                            FontWeight.w700),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  )),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SvgPicture.asset(
                    isOpened
                        ? 'assets/shura_icons/unfold-less.svg'
                        : 'assets/shura_icons/unfold-more.svg',
                    color: AppTheme.smaGreen,
                    width: 24,
                    height: 24,
                  ),
                ],
              ),
              onExpansionChanged: (val) {
                setState(() {
                  isOpened = !isOpened;
                });
              },
              children: <Widget>[
                ListView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    NotificationData data = widget.notify.data![index];
                    return Container(
                      decoration: BoxDecoration(
                          border: Border(
                              top: BorderSide(
                                  color: Color(0xFFE8EEEB), width: 1))),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              color: data.activityType == '-3'
                                  ? Color(0xFFCD4141)
                                  : [15, 4].contains(data.activityType)
                                      ? Color(0xFFEEE4E4)
                                      : Color(0xFFEFE7DC),
                              shape: BoxShape.circle),
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/shura_icons/${data.icon!.icon!.replaceAll('icon-', '')}.svg',
                              color: [-3].contains(data.activityType)
                                  ? Colors.white
                                  : [15, 4].contains(data.activityType)
                                      ? Color(0xFFCD4141)
                                      : Color(0xFFDEBC66),
                              width: 18,
                              height: 18,
                            ),
                          ),
                        ),
                        title: Flex(
                          direction: Axis.horizontal,
                          children: <Widget>[
                            Flexible(
                              flex: 20,
                              child: Text(
                                data.memberName!,
                                style: TextStyle(
                                    color:
                                        [-3, 15, 4].contains(data.activityType)
                                            ? Color(0xFFC44848)
                                            : Color(0xFFBDB3A0),
                                    fontSize: 12),
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Flexible(
                              flex: 20,
                              child: Container(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  data.date!,
                                  style: TextStyle(
                                      color: [-3, 15, 4]
                                              .contains(data.activityType)
                                          ? Color(0xFFC3A2A2)
                                          : Colors.grey,
                                      fontSize: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          parseHtmlString(data.icon!.eventText!),
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  },
                  itemCount: widget.notify.data!.length,
                  shrinkWrap: true,
                )
              ],
            ),
          );
  }
}
