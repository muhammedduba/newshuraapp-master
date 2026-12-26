import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/download_file.dart';
import 'package:shura_app_v1/core/utilities/launch_url.dart';
import 'package:shura_app_v1/feature/domain/entities/file/page_data.dart';
import 'package:shura_app_v1/feature/presentation/bloc/file/file_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/discussions_page/DiscussionsPage.dart';
import 'package:shura_app_v1/feature/presentation/pages/document_info/document_info.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
class DocumentViewBodyWidget extends StatefulWidget {
  final PageData? pageData;
  final String? wsId;
  final String? token;

  DocumentViewBodyWidget(
      {required this.pageData, required this.wsId, required this.token});

  @override
  _DocumentViewBodyWidgetState createState() => _DocumentViewBodyWidgetState();
}

class _DocumentViewBodyWidgetState extends State<DocumentViewBodyWidget> {
  var html;
  bool refreshWebView = true;
  bool isBookMarked = false;
  bool activeProgressIndicator = false;

  @override
  void initState() {
    html = {"text": '${widget.pageData!.text}'};
    refreshWebView = true;
    isBookMarked = widget.pageData!.isBookmark == TranslationConstants.isBookmarked.t(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _fileBloc = BlocProvider.of<FileBloc>(context);

    _navigateToDocumentInfoPage() {
      setState(() {
        refreshWebView = false;
      });
      Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        return DocumentInfoPage(
          token: widget.token,
          wsId: widget.wsId,
          pageData: widget.pageData,
        );
      })).then((value) {
        if (value == null)
          setState(() {
            refreshWebView = true;
          });
      });
    }

    _goToDiscussionsPage() {
      setState(() {
        refreshWebView = false;
      });
      Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        return DiscussionsPage(
          pageId: widget.pageData!.sId,
          token: widget.token,
          wsId: widget.wsId,
        );
      })).then((x) {
        if (x == null) {
          setState(() {
            refreshWebView = true;
          });
        }
      });
    }

    Widget buildDownloadIcon() {
      String type = widget.pageData!.type!;
      if (type.toLowerCase() == TranslationConstants.textType.t(context)) {
        return IconButton(
          icon: SvgPicture.asset(
            'assets/shura_icons/ms-word.svg',
            color: Colors.white,
            width: 24,
            height: 24,
          ),
          onPressed: () async {
            String url = 'https://shurasystem.com/v8/server/web/index.php/'
                'shura_api/convert_to_word?pageId=${widget.pageData!.sId}';
            await launchUrl(url);
            await closeWebView();
          },
        );
      } else {
        return IconButton(
          icon: SvgPicture.asset(
            'assets/shura_icons/download.svg',
            color: Colors.white,
            width: 18,
            height: 18,
          ),
          onPressed: () async {
            String url = widget.pageData!.downloadUrl!;
            await launchUrl(url);
            await closeWebView();
          },
        );
      }
    }

    PreferredSizeWidget buildAppBar() {
      return AppBar(
        title: Text(
          widget.pageData!.name!,
          maxLines: 1,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: <Widget>[
          IconButton(
            icon: Icon(
              Icons.info,
              color: Colors.white,
            ),
            onPressed: () async {
              _navigateToDocumentInfoPage();
            },
          ),
          IconButton(
            icon: SvgPicture.asset(
              'assets/shura_icons/share.svg',
              color: Colors.white,
              width: 24,
              height: 24,
            ),
            onPressed: () async {
              Share.share(
                  '${widget.pageData!.name}'
                  '\nhttps://shurasystem.com/v8/client/editPage?pageId='
                  '${widget.pageData!.sId}&wsId=${widget.wsId}',
                  subject: TranslationConstants.sharePage.t(context));
            },
          ),
          IconButton(
            icon: SvgPicture.asset(
              'assets/shura_icons/bookmark.svg',
              color: isBookMarked ? Color(0xFFE7AE25) : Colors.white,
              width: 24,
              height: 24,
            ),
            onPressed: () async {
              if (!isBookMarked) {
                _fileBloc.add(AddPageToBookMarkEvent(
                    type: "p", pageId: widget.pageData!.sId));
                setState(() {
                  isBookMarked = true;
                });
              } else {
                _fileBloc.add(RemovePageFromBookMarkEvent(
                    type: "p", pageId: widget.pageData!.sId));
                setState(() {
                  isBookMarked = false;
                });
              }
            },
          ),
          buildDownloadIcon(),
        ],
      );
    }

    Widget buildShuraPageType() {
      if (widget.pageData!.type == 'jpg') {
        OpenFile.open(
            'https://az659834.vo.msecnd.net/eventsairwesteuprod/production-nikal-public/eea7a61d92584e98ac589f616c137d01');
      }

      return refreshWebView
          ? Padding(
              padding: const EdgeInsets.all(12.0),
              child: InAppWebView(
                  initialUrlRequest: URLRequest(
                      url: Uri.dataFromString(
                          widget.pageData!.type == 'googleDrive'
                              ? '<body dir="auto">'
                                  '<iframe class="google-drive-page" style="width:100%; height:100%; border:none" src="${jsonDecode(jsonEncode(html))['text']}">'
                                  '</iframe>'
                                  '</body>'
                              : '<body dir="auto">'
                                  '${jsonDecode(jsonEncode(html))['text']}'
                                  '</body>',
                          mimeType: 'text/html',
                          parameters: {'charset': 'utf-8'}))),
            )
          : Container();
    }

    Widget buildOtherPageType(PageData? page) {
      openOtherTypeFile(page) async {
        setState(() {
          activeProgressIndicator = true;
        });
        await downloadFile(page.downloadUrl, page.name).then((value) {
          setState(() {
            activeProgressIndicator = false;
          });
        });
      }

      return Container(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 80,
              backgroundColor: Colors.grey.shade300,
              child: SvgPicture.asset(
                'assets/shura_icons/file.svg', // 2 white
                height: 80,
                width: 80,
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Text(
             TranslationConstants.noPreviewAvailable.t(context),
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            SizedBox(
              height: 10,
            ),
            Container(
                width: 130,
                child: ElevatedButton(
                  onPressed: () {
                    openOtherTypeFile(page);
                  },
                  child: Text(TranslationConstants.open.t(context)),
                  style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                          AppTheme.homeFloatingButtonAddChatColor)),
                ))
          ],
        ),
      );
    }

    Widget buildPageFooter() {
      return GestureDetector(
        onTap: () {
          _goToDiscussionsPage();
        },
        child: Container(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Container(
                height: 56,
                width: double.infinity,
                decoration: BoxDecoration(
                    border: Border(
                        top: BorderSide(width: 1, color: Color(0xFFE8EEEB))),
                    color: Color(0xFFF5F7F6)),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      direction: Axis.horizontal,
                      children: <Widget>[
                        SvgPicture.asset(
                          'assets/shura_icons/show-discussions.svg',
                          width: 24,
                          height: 24,
                          color: Color(0xFF81AF99),
                        ),
                        Text(
                          TranslationConstants.PageDiscussions.t(context),
                          style: TextStyle(
                            color: Color(0xFF81AF99),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      right: 16,
                      child: Icon(
                        Icons.keyboard_arrow_up,
                        color: Color(0xFF81AF99),
                        size: 36,
                      ),
                    )
                  ],
                ),
              ),
              SizedBox()
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: buildAppBar(),
      body: LoadingOverlay(
        opacity: 0.1,
        progressIndicator: CircularProgressIndicator(),
        color: AppTheme.smaGreen,
        isLoading: activeProgressIndicator,
        child: widget.pageData!.type == TranslationConstants.textType.t(context)
            ? buildShuraPageType()
            : buildOtherPageType(widget.pageData),
      ),
      bottomNavigationBar: buildPageFooter(),
    );
  }
}
