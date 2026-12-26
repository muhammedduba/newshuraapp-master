import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/feature/common/constants/app_constants.dart';
import 'package:shura_app_v1/core/utilities/shared_prefrences.dart';
import 'package:shura_app_v1/feature/common/constants/languages.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/domain/usecases/authentication/get_current_user.dart';
import 'package:shura_app_v1/feature/domain/usecases/authentication/log_out.dart';
import 'package:shura_app_v1/feature/domain/usecases/authentication/persist_user.dart';
import 'package:shura_app_v1/feature/presentation/bloc/font_size/font_size_bloc.dart';
import 'package:shura_app_v1/feature/presentation/bloc/languages/languages_bloc.dart';

import '../../../../../main.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

const String PERSIST_USER_FAILURE_MESSAGE = 'Can Not Save User In Memory';
const String GET_USER_INFO_FAILURE_MESSAGE = 'Can Not Get User Info';
const String DELETE_USER_FAILURE_MESSAGE = 'Can Not Delete User Form Memory';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final GetCurrentUser _getCurrentUser;
  final PersistUser _persistUser;
  final LogOut _loggedOut;
  final LanguagesBloc _languagesBloc;
  final FontSizeBloc _fontSizeBloc;
  AuthenticationBloc(GetCurrentUser getCurrentUser, PersistUser persistUser,
      LogOut loggedOut, LanguagesBloc languagesBloc, FontSizeBloc fontSizeBloc)
      : _getCurrentUser = getCurrentUser,
        _persistUser = persistUser,
        _loggedOut = loggedOut,
        _languagesBloc = languagesBloc,
        _fontSizeBloc = fontSizeBloc,
        super(AuthenticationInitial()) {
    on<AppStarted>(_onAppStart);
    on<LoggedIn>(_onLoggedIn);
    on<LoggedOut>(_onLogOut);
  }

  Future<void> _onAppStart(
      AppStarted event, Emitter<AuthenticationState> emit) async {
    emit(AuthenticationLoading());
    // print('***(Bloc) App Start');
    logger.i('***(Bloc) App Start');
    final user = _getCurrentUser.getCurrentUser();
    await user.fold((failure) {
      String error = _mapFailureToMessage(failure);
      emit(AuthenticationError(errorMessage: error));
    }, (user) async {
      if (user == null) {
        //print('***(Bloc) Unauthenticated');
        logger.i('***(Bloc) Unauthenticated');
        emit(AuthenticationUnAuthenticated());
      } else {
        await getCurrentAppLanguage();
        await getCurrentAppFontSize();
        final currentUser = await setDefaultWorkspaceForUser(user);
        emit(AuthenticationAuthenticated(user: currentUser));
        //print('***(Bloc) Authenticated');
        logger.i('***(Bloc) Authenticated');
      }
    });
  }

  Future<User> setDefaultWorkspaceForUser(User user) async {
    User currentUser = user;
    final ws = await spGetValue(AppConstants.WORK_SPACE_ID);
    if (ws != null) currentUser.wsId = ws;
    return currentUser;
  }

  Future<void> getCurrentAppLanguage() async {
    final appLanguage = await spGetValue(AppConstants.LANGUAGE);
    if (appLanguage == Languages.languages[0].code) {
      _languagesBloc.add(
          ToggleLanguageEvent(locale: Locale(Languages.languages[0].code)));
    } else if (appLanguage == Languages.languages[1].code) {
      _languagesBloc.add(
          ToggleLanguageEvent(locale: Locale(Languages.languages[1].code)));
    }
  }

  Future<void> getCurrentAppFontSize() async {
    final appFontSize = await spGetValue(AppConstants.FONT_SIZE);
    if (appFontSize == '1.1') {
      _fontSizeBloc.add(ChangeFontSizeEvent(textSize: 1.1));
    } else if (appFontSize == '1.2') {
      _fontSizeBloc.add(ChangeFontSizeEvent(textSize: 1.2));
    } else if (appFontSize == '1.4') {
      _fontSizeBloc.add(ChangeFontSizeEvent(textSize: 1.4));
    }
  }

  void _onLoggedIn(LoggedIn event, Emitter<AuthenticationState> emit) async {
    emit(AuthenticationLoading());
    final savedUser = _persistUser.save(event.user);
    await savedUser.fold((failure) {
      String error = _mapFailureToMessage(failure);
      // print('***(Bloc) Login Failure');
      logger.e('***(Bloc) Login Failure');
      emit(AuthenticationError(errorMessage: error));
    }, (isUserSaved) async {
      //print('***(Bloc) Login ');
      logger.i('***(Bloc) Login');
      await spSetValue(AppConstants.USER_ID, event.user.userId);
      emit(AuthenticationAuthenticated(user: event.user));
    });
  }

  void _onLogOut(LoggedOut event, Emitter<AuthenticationState> emit) async {
    emit(AuthenticationLoading());
    final deleteUser = await _loggedOut.deleteUser();
    deleteUser.fold((failure) {
      String error = _mapFailureToMessage(failure);
      // print('***(Bloc) Logout Failure');
      logger.e('***(Bloc) Logout Failure');
      emit(AuthenticationError(errorMessage: error));
    }, (userDeleted) {
      //print('***(Bloc) Logout');
      logger.i('***(Bloc) Logout');
      emit(AuthenticationUnAuthenticated());
    });
  }

  String _mapFailureToMessage(AuthenticationFailure failure) {
    switch (failure.runtimeType) {
      case PersistUserFailure:
        return PERSIST_USER_FAILURE_MESSAGE;
      case DeleteUserFailure:
        return DELETE_USER_FAILURE_MESSAGE;
      case GetUserInfoFailure:
        return GET_USER_INFO_FAILURE_MESSAGE;
      default:
        return 'Unexpected Error';
    }
  }
}
