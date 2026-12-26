import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shura_app_v1/app_localization.dart';
import 'package:shura_app_v1/feature/common/constants/app_constants.dart';
import 'package:shura_app_v1/core/utilities/shared_prefrences.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/domain/entities/workspace/workspace.dart';
import 'package:shura_app_v1/feature/presentation/bloc/authentication/auth/authentication_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/quick_access_search/quick_access_search_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/workspace/workspace_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/dash_board/dash_board_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/files/files_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/notifications/notifications_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/quick_access/quick_access_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/profile/profile_page.dart';
import 'package:shura_app_v1/feature/presentation/pages/feedback/feedback_page.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/injection_container.dart';

//TODO: do refactor for this page
class HomePage extends StatefulWidget {
  final User user;
  final Uri? linkUri;
  HomePage({required this.user, this.linkUri});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  int _bottomSelectedIndex = 0;
  late WorkspaceBloc workspaceBloc;
  late QuickAccessSearchBloc searchBloc;

  List<BottomNavigationBarItem> buildBottomNavBarItems() {
    return [
      BottomNavigationBarItem(
          icon: SvgPicture.asset(
            'assets/shura_icons/ic_dashboard.svg',
            height: 28,
            width: 28,
            color: _bottomSelectedIndex == 0
                ? AppTheme.bottomNavigationActiveColor
                : AppTheme.bottomNavigationDisableColor,
          ),
          label: 'Dash Board'),
      BottomNavigationBarItem(
          icon: SvgPicture.asset(
            'assets/shura_icons/files.svg',
            height: 28,
            width: 28,
            color: _bottomSelectedIndex == 1
                ? AppTheme.bottomNavigationActiveColor
                : AppTheme.bottomNavigationDisableColor,
          ),
          label: 'Files'),
      BottomNavigationBarItem(
          icon: SvgPicture.asset(
            'assets/shura_icons/show-notifications.svg',
            height: 28,
            width: 28,
            color: _bottomSelectedIndex == 2
                ? AppTheme.bottomNavigationActiveColor
                : AppTheme.bottomNavigationDisableColor,
          ),
          label: 'Notifications'),
      BottomNavigationBarItem(
          icon: SvgPicture.asset(
            'assets/shura_icons/bookmarks.svg',
            height: 28,
            width: 28,
            color: _bottomSelectedIndex == 3
                ? AppTheme.bottomNavigationActiveColor
                : AppTheme.bottomNavigationDisableColor,
          ),
          label: 'Quick access'),
    ];
  }

  PageController pageController = PageController(
    initialPage: 0,
    keepPage: true,
  );

  void pageChanged(int index) {
    setState(() {
      _bottomSelectedIndex = index;
    });
  }

  void bottomTapped(int index) {
    setState(() {
      _bottomSelectedIndex = index;
      pageController.animateToPage(index,
          duration: Duration(milliseconds: 500), curve: Curves.ease);
    });
  }

  @override
  void initState() {
    workspaceBloc = sl<WorkspaceBloc>();
    searchBloc = sl<QuickAccessSearchBloc>();
    WidgetsBinding.instance!.addPostFrameCallback((timeStamp) {
      setState(() {
        if (widget.linkUri != null) {
          _bottomSelectedIndex = 1;
          pageController.animateToPage(1,
              duration: Duration(milliseconds: 500), curve: Curves.ease);
        }
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _authBloc = BlocProvider.of<AuthenticationBloc>(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => workspaceBloc
            ..add(
              GetWorkspacesEvent(),
            ),
        ),
        BlocProvider(create: (context) => searchBloc),
      ],
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          //appBar: _buildAppBar(),
          bottomNavigationBar: _buildBottomNavigation(),
          drawer: _buildDrawer(_authBloc, widget.user.wsId),
          body: _buildPageView(),
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView(
      controller: pageController,
      onPageChanged: (index) {
        pageChanged(index);
      },
      children: <Widget>[
        DashBoardPage(),
        FilesPage(
          isExport: false,
          linkUri: widget.linkUri,
        ),
        NotificationsPage(
          onTab: () {
            bottomTapped(0);
          },
          //TODO: replace this with folder id
          folderId: "5a5b58ffae7e8e3e103edd03",
        ),
        QuickAccessPage(
          onTab: () {
            bottomTapped(0);
          },
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _bottomSelectedIndex,
      onTap: (index) {
        bottomTapped(index);
      },
      items: buildBottomNavBarItems(),
      selectedItemColor: AppTheme.smaGreen,
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      showSelectedLabels: false,
      showUnselectedLabels: false,
    );
  }

  Widget _buildDrawer(_authBloc, wsId) {
    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildDrawerHeader(),
          _buildDrawerBody(_authBloc),
          Spacer(),
          _buildDrawerFooter(wsId, _authBloc),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      height: 220,
      color: AppTheme.smaGreen,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Color(0xFFE8EEEB), width: 1),
              image: DecorationImage(
                  image: NetworkImage(widget.user.image!), fit: BoxFit.cover),
            ),
          ),
          SizedBox(
            height: 4,
          ),
          Text(
            widget.user.name!,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerBody(_authBloc) {
    return Column(
      children: [
        ListTile(
          title: Text(
            //AppLocalizations.of(context)!.translate('profile_setting')!,
            TranslationConstants.profileSettings.t(context),
          ),
          leading: SvgPicture.asset(
            'assets/shura_icons/settings.svg',
            width: 24,
            height: 24,
            color: Color(0xFFBACFC5),
          ),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.of(context).push(MaterialPageRoute(
                builder: (BuildContext context) => ProfilePage()));
          },
        ),
        ListTile(
          title: Text(
            //AppLocalizations.of(context)!.translate('feedback')!,
            TranslationConstants.feedBack.t(context),
          ),
          leading: Icon(
            Icons.feedback,
            color: Color(0xFFBACFC5),
          ),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.of(context).push(MaterialPageRoute(
                builder: (BuildContext context) =>
                    FeedBackPage(user: widget.user)));
          },
        ),
        ListTile(
          title: Text(
         //   AppLocalizations.of(context)!.translate('exit')!,
         TranslationConstants.Exit.t(context),
          ),
          leading: SvgPicture.asset(
            'assets/shura_icons/leave.svg',
            width: 24,
            height: 24,
            color: Color(0xFFBACFC5),
          ),
          onTap: () {
            Navigator.of(context).pop();
            _authBloc.add(LoggedOut());
          },
        ),
      ],
    );
  }

  Widget _buildDrawerFooter(wsId, authBloc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Text(
            //AppLocalizations.of(context)!.translate('workspaces')!,
            TranslationConstants.workSpaces.t(context),
            textAlign: TextAlign.left,
            maxLines: 1,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF8DB0A0)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Color(0xFFFAFCFB),
            border: Border(
              top: BorderSide(color: Color(0xFFE8EEEB), width: 1),
            ),
          ),
          child: BlocBuilder<WorkspaceBloc, WorkspaceState>(
            builder: (context, state) {
              if (state is WorkspaceSuccessfully) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var ws in state.workspaceAndContact!.workspaces!)
                        _buildWorkSpaceItem(ws, wsId, authBloc),
                    ],
                  ),
                );
              }
              if (state is WorkspaceLoading) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWorkSpaceItem(Workspace ws, selectedWsId, authBloc) {
    _switchBetweenWorkspaces(String wsId) {
      spSetValue(AppConstants.WORK_SPACE_ID, wsId);
      print('${AppConstants.MY_TAG} current wsId $wsId');
      Phoenix.rebirth(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            _switchBetweenWorkspaces(ws.workspaceId!);
          },
          child: Container(
            width: 86,
            padding: EdgeInsets.all(4),
            alignment: Alignment.center,
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: NeverScrollableScrollPhysics(),
              children: <Widget>[
                Container(
                  alignment: Alignment.center,
                  child: CachedNetworkImage(
                    imageUrl: ws.image!,
                    imageBuilder: (context, imageProvider) => Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                        image: DecorationImage(
                            image: imageProvider,
                            colorFilter: selectedWsId != ws.workspaceId
                                ? ColorFilter.mode(
                                    Colors.black.withOpacity(0.5),
                                    BlendMode.dstATop)
                                : null,
                            fit: BoxFit.cover),
                      ),
                    ),
                    placeholder: (context, url) => Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/shura_icons/workspace-icon.svg',
                          width: 24,
                          height: 24,
                          color: Color(0xFF81AF99),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Center(
                  child: AutoSizeText(
                    '${ws.name}',
                    maxLines: 1,
                    // textScaleFactor:
                    // DataHelper.fontSize,
                    style: TextStyle(
                        fontSize: 12,
                        height: 1,
                        fontWeight: selectedWsId == ws.workspaceId
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: selectedWsId == ws.workspaceId
                            ? Color(0xFF444444)
                            : Color(0xFF777777)),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    minFontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        )
      ],
    );
  }
}
