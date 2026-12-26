import 'dart:core';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/presentation/bloc/quick_access_search/quick_access_search_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/quick_access/widget/bookmark/bookmark_widget.dart';
import 'package:shura_app_v1/feature/presentation/pages/quick_access/widget/recent_files/recent_widget.dart';
import '../../../../app_localization.dart';
import '../../../../injection_container.dart';

class QuickAccessPage extends StatefulWidget {
  final Function onTab;

  QuickAccessPage({required this.onTab});

  @override
  _QuickAccessPageState createState() => _QuickAccessPageState();
}

class _QuickAccessPageState extends State<QuickAccessPage> {
  TextEditingController searchTextEditingController = TextEditingController();
  late QuickAccessSearchBloc searchBloc;
  @override
  void initState() {
    searchBloc = sl<QuickAccessSearchBloc>();
    super.initState();
  }

  @override
  void dispose() {
    searchBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        widget.onTab();
        return false;
      },
      child: BlocBuilder<QuickAccessSearchBloc, QuickAccessSearchState>(
          bloc: searchBloc,
          builder: (context, state) {
            return Scaffold(
              appBar: AppBar(
                title: Text(TranslationConstants.quickAccess.t(context)),
                leading: GestureDetector(
                  onTap: () {
                    Scaffold.of(context).openDrawer();
                  },
                  child: Icon(
                    Icons.menu,
                  ),
                ),
                bottom: TabBar(
                  indicatorColor: Colors.white,
                  tabs: [
                    Tab(
                        text:
                        // AppLocalizations.of(context)!.translate('book_marks')
                            TranslationConstants.bookMarks.t(context)),
                    Tab(
                        text:
                           // AppLocalizations.of(context)!.translate('recent')
                           TranslationConstants.Recent.t(context) ),
                  ],
                ),
                actions: [
                  (state is QuickAccessSearchDone ? state.isSearchFocus : false)
                      ? Flexible(
                          flex: 1,
                          child: Container(
                            padding: EdgeInsets.all(10),
                            child: Material(
                              borderRadius: BorderRadius.circular(10.0),
                              color: Colors.white,
                              elevation: 0.0,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: 12.0, right: 12.0),
                                child: TextFormField(
                                  //controller: searchTextEditingController,
                                  decoration: InputDecoration(
                                    //  contentPadding: EdgeInsets.all(10),
                                    border: InputBorder.none,
                                    hintText:TranslationConstants.searchField.t(context),
                                    hintStyle: TextStyle(
                                        fontFamily: "Roboto", fontSize: 14),
                                    hintMaxLines: 1,
                                    alignLabelWithHint: true,
                                    icon: Icon(Icons.search),
                                  ),
                                  onChanged: (newValue) {
                                    searchBloc.add(
                                      SearchBoxClicked(
                                          text: newValue, isSearchFocus: true),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        )
                      : SizedBox(),
                  Padding(
                    padding: EdgeInsets.only(
                        right: MediaQuery.of(context).size.width / 24),
                    child: IconButton(
                      onPressed: () {
                        searchBloc.add(
                          SearchBoxClicked(
                              text: '',
                              isSearchFocus: (state is QuickAccessSearchDone
                                  ? !state.isSearchFocus
                                  : true)),
                        );
                      },
                      icon: Icon((state is QuickAccessSearchDone
                              ? state.isSearchFocus
                              : false)
                          ? Icons.clear
                          : Icons.search),
                    ),
                  )
                ],
              ),
              body: TabBarView(
                children: [
                  BookmarkWidget(),
                  RecentWidget(),
                ],
              ),
            );
          }),
    );
  }
}
