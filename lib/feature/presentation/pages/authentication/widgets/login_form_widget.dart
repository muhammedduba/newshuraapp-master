import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shura_app_v1/feature/common/constants/translation_constant.dart';
import 'package:shura_app_v1/feature/presentation/theme/app_theme.dart';
import 'package:shura_app_v1/core/utilities/snack_bar_message.dart';
import 'package:shura_app_v1/feature/presentation/bloc/authentication/login/login_bloc.dart';
import 'package:shura_app_v1/feature/common/extentions/string_extention.dart';
class LoginFormWidget extends StatefulWidget {
  const LoginFormWidget();

  @override
  _LoginFormWidgetState createState() => _LoginFormWidgetState();
}

class _LoginFormWidgetState extends State<LoginFormWidget> {
  final GlobalKey<FormState> _key = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  bool _autoValidate = false;
  bool _isObscure = true;

  @override
  Widget build(BuildContext context) {
    final _loginBloc = BlocProvider.of<LoginBloc>(context);
    double _width = MediaQuery.of(context).size.width;
    double _height = MediaQuery.of(context).size.height;

    void _onLoginButtonPressed() {
      if (_key.currentState!.validate()) {
        _loginBloc.add(LoginButtonPressed(
            email: _emailController.text, password: _passwordController.text));
      } else {
        setState(() {
          _autoValidate = true;
        });
      }
    }

    Widget _buildShuraLogo() {
      return Padding(
        padding: EdgeInsets.fromLTRB(
            _width / 4, _height / 16, _width / 4, _height / 20),
        child: Container(
          width: _width,
          height: _height / 3,
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage('assets/Shura_Logo_notext.png'))),
        ),
      );
    }

    Widget _buildEmailTextField() {
      return Padding(
        padding: const EdgeInsets.only(left: 24, right: 24),
        child: TextFormField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: TranslationConstants.email.t(context),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFdddddd))),
            labelStyle: TextStyle(color: Colors.grey, fontSize: 16),
            isDense: true,
          ),
          style: TextStyle(fontSize: 16),
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          validator: (value) {
            if (value == null) {
              return TranslationConstants.emailIsRequired.t(context);
            } else if (!EmailValidator.validate(value)) {
              return TranslationConstants.EmailForm.t(context);
            }
            return null;
          },
          onEditingComplete: () => FocusScope.of(context).nextFocus(),
          textInputAction: TextInputAction.next,
        ),
      );
    }

    Widget _buildPasswordTextField() {
      return Padding(
        padding:
            const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 32),
        child: TextFormField(
          decoration: InputDecoration(
              labelText: TranslationConstants.password.t(context),
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFdddddd))),
              labelStyle: TextStyle(color: Colors.grey, fontSize: 16),
              isDense: true,
              suffixIcon: GestureDetector(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _isObscure = !_isObscure;
                    });
                  })),
          obscureText: _isObscure ? true : false,
          controller: _passwordController,
          validator: (value) {
            if (value == null) {
              return TranslationConstants.passwordIsRequired.t(context);
            } else if (value.length < 6) {
              return TranslationConstants.PasswordCharacters.t(context);
            }
            return null;
          },
        ),
      );
    }

    Widget _buildLoginButton(state) {
      return Container(
        width: _width - 48,
        height: 56,
        child: ElevatedButton(
          onPressed: state is! LoginLoading ? _onLoginButtonPressed : null,
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.resolveWith<Color>(
              (Set<MaterialState> states) {
                if (states.contains(MaterialState.pressed))
                  return AppTheme.smaGreen;
                return AppTheme.smaGreen; // Use the component's default.
              },
            ),
          ),
          child: state is LoginLoading
              ? Center(
                  child: CircularProgressIndicator(
                  backgroundColor: Colors.white,
                ))
              : Text(
                   TranslationConstants.login.t(context),
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
        ),
      );
    }

    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginFailure) {
          showSnackBarMessage(context, state.error);
        }
      },
      child: BlocBuilder<LoginBloc, LoginState>(
        builder: (context, state) {
          return Form(
            key: _key,
            autovalidateMode: _autoValidate
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: SingleChildScrollView(
              child: Container(
                color: AppTheme.loginBackgroundColor,
                child: Column(
                  children: <Widget>[
                    _buildShuraLogo(),
                    _buildEmailTextField(),
                    const SizedBox(
                      height: 12,
                    ),
                    _buildPasswordTextField(),
                    const SizedBox(
                      height: 16,
                    ),
                    _buildLoginButton(state)
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
