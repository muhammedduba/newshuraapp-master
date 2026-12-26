import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';

class UploadingFileItemWidget extends StatelessWidget {
  final String? writer;
  final String? fileName;
  final String? size;

  UploadingFileItemWidget({this.writer, this.fileName, this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Color(0xFFE8EEEB), width: 1),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      child: Column(
        children: [
          Container(
            color: Colors.transparent,
            height: 30,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.only(left: 8),
                      child: Text(
                        TranslationConstants.upLoading.t(context),
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFBBBBBB),
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                  SpinKitWave(
                    color: AppTheme.smaGreen,
                    size: 50.0,
                  ),
                  SizedBox(
                    width: 10,
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
