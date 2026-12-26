import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/convert_string_to_date_time.dart';
import 'package:shura_app_v1/core/utilities/set_file_icon.dart';
import 'package:shura_app_v1/feature/domain/entities/history.dart';
import 'package:shura_app_v1/feature/presentation/bloc/quick_access_search/quick_access_search_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/document_viewer/document_viewer_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/files_page.dart';

class RecentFileItemWidget extends StatefulWidget {
  final History recentItem;
  final History previousItem;
  final int index;

  RecentFileItemWidget(
      {required this.recentItem,
      required this.previousItem,
      required this.index});

  @override
  State<RecentFileItemWidget> createState() => _RecentFileItemWidgetState();
}

class _RecentFileItemWidgetState extends State<RecentFileItemWidget> {
  String? date = '';

  bool viewDate = true;

  void convertFormatDate(String? oldDate, BuildContext context) {
    oldDate != null ? date = convertStringToYearMonthDay(oldDate) : date = " ";
  }

  void isDateView() {
    if (widget.index != 0 &&
        convertStringToDay(widget.previousItem.date) ==
            convertStringToDay(widget.recentItem.date)) {
      viewDate = false;
    } else
      viewDate = true;
  }

  @override
  Widget build(BuildContext context) {
    convertFormatDate(widget.recentItem.date, context);
    isDateView();
    return BlocBuilder<QuickAccessSearchBloc, QuickAccessSearchState>(
        builder: (context, state) {
      return (state is QuickAccessSearchDone ? state.isSearchFocus : false)
          ? widget.recentItem.name!
                  .toLowerCase()
                  .contains(state.text.toLowerCase())
              ? ListView(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: <Widget>[
                    viewDate
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              date!,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF8DB0A0)),
                            ),
                          )
                        : SizedBox(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Material(
                        child: GestureDetector(
                          onTap: () {
                            if (widget.recentItem.type == "") {
                              Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (context) {
                                return Scaffold(
                                  appBar: AppBar(
                                    title: Text(
                                        widget.recentItem.name! + TranslationConstants.Folders.t(context)),
                                  ),
                                  body: FilesPage(
                                    folderId: widget.recentItem.sId,
                                    isExport: false,
                                  ),
                                );
                              }));
                            } else {
                              Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (context) {
                                return DocumentViewerPage(
                                  pageId: widget.recentItem.sId,
                                );
                              }));
                            }
                          },
                          child: Container(
                            constraints: BoxConstraints(minHeight: 48),
                            padding: EdgeInsets.only(top: 0, bottom: 0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                  color: Color(0xFFE8EEEB), width: 1),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(2)),
                            ),
                            child: Flex(
                              direction: Axis.horizontal,
                              children: <Widget>[
                                Flexible(
                                  flex: 1,
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: SvgPicture.asset(
                                      widget.recentItem.type == "f"
                                          ? 'assets/shura_icons/shura-folder.svg'
                                          : setFileIcon(
                                              widget.recentItem.type!),
                                      color: AppTheme.smaGreen,
                                      height: 20,
                                      width: 20,
                                    ),
                                  ),
                                ),
                                Flexible(
                                  flex: 5,
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      widget.recentItem.name!,
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xFF444444)),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                )
              : SizedBox()
          : ListView(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              children: <Widget>[
                viewDate
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          date!,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8DB0A0)),
                        ),
                      )
                    : SizedBox(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Material(
                    child: GestureDetector(
                      onTap: () {
                        if (widget.recentItem.type == "") {
                          Navigator.of(context)
                              .push(MaterialPageRoute(builder: (context) {
                            return Scaffold(
                              appBar: AppBar(
                                title:
                                    Text(widget.recentItem.name! + TranslationConstants.Folders.t(context)),
                              ),
                              body: FilesPage(
                                folderId: widget.recentItem.sId,
                                isExport: false,
                              ),
                            );
                          }));
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return DocumentViewerPage(
                                  pageId: widget.recentItem.sId,
                                );
                              },
                            ),
                          );
                        }
                      },
                      child: Container(
                        constraints: BoxConstraints(minHeight: 48),
                        padding: EdgeInsets.only(top: 0, bottom: 0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border:
                              Border.all(color: Color(0xFFE8EEEB), width: 1),
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                        child: Flex(
                          direction: Axis.horizontal,
                          children: <Widget>[
                            Flexible(
                              flex: 1,
                              child: Container(
                                alignment: Alignment.center,
                                child: SvgPicture.asset(
                                  widget.recentItem.type == "f"
                                      ? 'assets/shura_icons/shura-folder.svg'
                                      : setFileIcon(widget.recentItem.type!),
                                  color: AppTheme.smaGreen,
                                  height: 20,
                                  width: 20,
                                ),
                              ),
                            ),
                            Flexible(
                              flex: 5,
                              child: Container(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  widget.recentItem.name!,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF444444)),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              ],
            );
    });
  }
}
