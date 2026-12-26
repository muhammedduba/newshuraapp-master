import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shura_app_v1/app_localization.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/feature/common/constants/languages.dart';
import 'package:shura_app_v1/core/utilities/show_toast_message.dart';
import 'package:shura_app_v1/core/utilities/snack_bar_message.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/presentation/bloc/font_size/font_size_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/languages/languages_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/profile/update_profile_bloc.dart';
import 'package:shura_app_v1/feature/presentation/pages/profile/widgets/font_size_label_widget.dart';
import '../../../../../injection_container.dart';

class ProfileBodyWidget extends StatefulWidget {
  final User? user;
  ProfileBodyWidget(this.user);

  @override
  _ProfileBlocState createState() => _ProfileBlocState();
}

class _ProfileBlocState extends State<ProfileBodyWidget> {
  File? _imageFile;
  TextEditingController? _nameTextFieldController;
  late LanguagesBloc languageBloc;
  late FontSizeBloc fontSizeBloc;

  @override
  void initState() {
    languageBloc = sl<LanguagesBloc>();
    fontSizeBloc = sl<FontSizeBloc>();
    _nameTextFieldController =
        TextEditingController(text: widget.user!.name ?? "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final _updateProfileBloc = BlocProvider.of<UpdateProfileBloc>(context);

    _onUpdateProfileButtonPressed({String? name, String? image}) {
      _updateProfileBloc
          .add(UpdateProfileButtonPressedEvent(name: name, image: image));
    }

    _chooseFileFromPhone() async {
      FilePickerResult? result =
          await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null) {
        setState(() {
          _imageFile = File(result.files.single.path!);
        });
      } else {
        // User canceled the picker
        _imageFile = null;
      }
    }

    Widget _buildSendButton(state) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Container(
          child: ElevatedButton(
            onPressed: () {
              if (state is! UpdateProfileLoading) {
                _onUpdateProfileButtonPressed(
                    name: _nameTextFieldController!.text,
                    image: _imageFile != null ? _imageFile!.path : null);
              }
            },
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
                  if (states.contains(MaterialState.pressed))
                    return AppTheme.smaGreen;
                  return AppTheme.smaGreen; // Use the component's default.
                },
              ),
            ),
            child: Container(
              height: 48,
              child: Center(
                child: state is UpdateProfileLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          backgroundColor: Colors.white,
                        ),
                      )
                    : Text(
                        TranslationConstants.saveSettingsButton.t(context),
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ),
        ),
      );
    }

    Widget _buildProfileImage() {
      return Center(
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            _imageFile == null
                ? Container(
                    width: 144,
                    height: 144,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                      image: DecorationImage(
                          image: NetworkImage(widget.user!.image!),
                          fit: BoxFit.cover),
                    ),
                  )
                : Container(
                    width: 144,
                    height: 144,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                      image: DecorationImage(
                          image: FileImage(_imageFile!), fit: BoxFit.cover),
                    ),
                  ),
            FloatingActionButton(
              onPressed: () async {
                await _chooseFileFromPhone();
              },
              backgroundColor: Color(0xFFF0C65D),
              child: SvgPicture.asset(
                'assets/shura_icons/edit.svg',
                color: Colors.white,
                width: 20,
                height: 20,
              ),
              mini: true,
            )
          ],
        ),
      );
    }

    Widget _buildProfileTextFieldName() {
      return Padding(
        padding: EdgeInsets.only(top: 24),
        child: TextField(
          controller: _nameTextFieldController,
          style: TextStyle(fontSize: 16),
          onChanged: (value) {},
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: TranslationConstants.userName.t(context),
            labelStyle: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    Widget _buildProfileFontSizeSection() {
      return BlocBuilder<FontSizeBloc, FontSizeState>(
          builder: (context, state) {
        if (state is TextSizeChanged) {
          return Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFFE8EEEB), width: 1),
            ),
            child: Flex(
              direction: Axis.horizontal,
              children: <Widget>[
                // AppLocalizations.of(context)!.translate('text_small')
                FontSizeLabelWidget(
                    title: TranslationConstants.textSmall.t(context),
                    textScale: 1.1,
                    btnSelected: state.textSize == 1.1 ? true : false,
                    onTab: () async {
                      fontSizeBloc.add(ChangeFontSizeEvent(textSize: 1.1));
                    }),
                FontSizeLabelWidget(
                  title:TranslationConstants.textMedium.t(context),
                  // AppLocalizations.of(context)!.translate('text_medium'),
                  textScale: 1.2,
                  btnSelected: state.textSize == 1.2 ? true : false,
                  leftBorder: true,
                  rightBorder: true,
                  onTab: () async {
                    fontSizeBloc.add(ChangeFontSizeEvent(textSize: 1.2));
                  },
                ),
                FontSizeLabelWidget(
                    title:TranslationConstants.textLarge.t(context),
                       // AppLocalizations.of(context)!.translate('text_large'),
                    textScale: 1.4,
                    btnSelected: state.textSize == 1.4 ? true : false,
                    onTab: () async {
                      fontSizeBloc.add(ChangeFontSizeEvent(textSize: 1.4));
                    }),
              ],
            ),
          );
        }
        return SizedBox();
      });
    }

    Widget _buildProfileLanguageSection() {
      return BlocBuilder<LanguagesBloc, LanguagesState>(
          builder: (context, state) {
        if (state is LanguagesLoaded) {
          return Container(
            height: 40,
            decoration: BoxDecoration(
                border: Border.all(color: Color(0xFFE8EEEB), width: 1)),
            child: Flex(
              direction: Axis.horizontal,
              children: <Widget>[
                FontSizeLabelWidget(
                  title: 'English',
                  btnSelected:
                      state.locale.languageCode == Languages.languages[0].code
                          ? true
                          : false,
                  onTab: () async {
                    //await _changeLanguage('en');
                    languageBloc.add(ToggleLanguageEvent(
                        locale: Locale(Languages.languages[0].code)));
                  },
                ),
                FontSizeLabelWidget(
                  title: 'عربي',
                  leftBorder: true,
                  rightBorder: true,
                  btnSelected: false,
                  onTab: () {
                    showToastMessage(
                       TranslationConstants.appNotSupportArabic.t(context));
                    // languageBloc.add(ToggleLanguageEvent(
                    //     locale: Locale(Languages.languages[2].code)));
                  },
                ),
                FontSizeLabelWidget(
                  title: '日本語',
                  btnSelected:
                      state.locale.languageCode == Languages.languages[1].code
                          ? true
                          : false,
                  onTab: () async {
                    //await _changeLanguage('ja');
                    languageBloc.add(ToggleLanguageEvent(
                        locale: Locale(Languages.languages[1].code)));
                  },
                ),
              ],
            ),
          );
        }
        return SizedBox();
      });
    }

    return BlocListener<UpdateProfileBloc, UpdateProfileState>(
      listener: (context, state) {
        if (state is UpdateProfileFailure) {
          showSnackBarMessage(context, state.errorMessage);
        }
      },
      child: BlocBuilder<UpdateProfileBloc, UpdateProfileState>(
        builder: (context, state) {
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Container(
              padding: EdgeInsets.all(8),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Color(0xFFE8EEEB), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileImage(),
                        _buildProfileTextFieldName(),
                      Padding(
                          padding: EdgeInsets.only(top: 24, bottom: 4),
                          child: Text(
                            TranslationConstants.textSize.t(context),
                            style: TextStyle(
                                color: Color(0xFF8DB0A0),
                                fontSize: 14,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        _buildProfileFontSizeSection(),
                     Padding(
                          padding: EdgeInsets.only(top: 24, bottom: 4),
                          child: Text(
                           TranslationConstants.appLanguage.t(context),
                            style: TextStyle(
                                color: Color(0xFF8DB0A0),
                                fontSize: 14,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        _buildProfileLanguageSection(),
                      ],
                    ),
                  ),
                  _buildSendButton(state)
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
