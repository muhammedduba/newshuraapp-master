import 'dart:math' as math;

import 'package:email_validator/email_validator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../app/session_cubit.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/press.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/motion/springs.dart';
import '../../core/network/api_failure.dart';
import '../../core/storage/local_store.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/shura_mark.dart';
import '../../core/widgets/states.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passFocus = FocusNode();
  bool _hide = true;
  bool _busy = false;
  String? _error;
  late final _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passFocus.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) {
      _shake.forward(from: 0);
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<SessionCubit>().signIn(_email.text.trim(), _password.text);
    } on ApiFailure catch (f) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.t(f.messageKey);
      });
      _shake.forward(from: 0);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.t('unexpected_error');
      });
      _shake.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    return Scaffold(
      backgroundColor: p.canvas,
      body: Stack(children: [
        const Positioned.fill(child: _PaperGlow()),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _form,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: p.brand,
                          borderRadius: BorderRadius.circular(34),
                          boxShadow: [BoxShadow(color: p.brand.withValues(alpha: .22), blurRadius: 40, spreadRadius: -6, offset: const Offset(0, 16))],
                        ),
                        child: const Center(child: ShuraMarkIntro(size: 46, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 26),
                    RiseIn(
                      delay: const Duration(milliseconds: 220),
                      child: Text(context.t('welcome_title'), textAlign: TextAlign.center, style: t.headlineSmall),
                    ),
                    const SizedBox(height: 6),
                    RiseIn(
                      delay: const Duration(milliseconds: 300),
                      child: Text(context.t('welcome_subtitle'), textAlign: TextAlign.center, style: t.bodyMedium!.copyWith(color: p.inkSoft)),
                    ),
                    const SizedBox(height: 30),
                    RiseIn(
                      delay: const Duration(milliseconds: 380),
                      child: AnimatedBuilder(
                        animation: _shake,
                        builder: (context, child) {
                          final v = _shake.value;
                          final dx = math.sin(v * math.pi * 5) * 10 * (1 - v);
                          return Transform.translate(offset: Offset(dx, 0), child: child);
                        },
                        child: _fields(context),
                      ),
                    ),
                    AnimatedSize(
                      duration: Motion.base,
                      curve: Motion.glide,
                      child: _error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(color: p.roseWash, borderRadius: BorderRadius.circular(14)),
                                child: Row(children: [
                                  Icon(Icons.info_outline_rounded, color: p.rose, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(_error!, style: t.bodySmall!.copyWith(color: p.rose, fontWeight: FontWeight.w600))),
                                ]),
                              ),
                            ),
                    ),
                    const SizedBox(height: 22),
                    RiseIn(
                      delay: const Duration(milliseconds: 460),
                      child: PrimaryButton(label: context.t('sign_in'), busy: _busy, onTap: _submit),
                    ),
                    const SizedBox(height: 22),
                    RiseIn(
                      delay: const Duration(milliseconds: 540),
                      child: Center(
                        child: Pressable(
                          onTap: () => showSheet(context, (_) => const _ServerSheet()),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.dns_outlined, size: 16, color: p.inkFaint),
                              const SizedBox(width: 6),
                              Text(context.t('server_settings'), style: t.labelMedium!.copyWith(color: p.inkFaint)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _fields(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.line, width: .8),
        boxShadow: p.isDark ? null : [BoxShadow(color: p.shadow.withValues(alpha: .05), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Column(children: [
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          onFieldSubmitted: (_) => _passFocus.requestFocus(),
          decoration: InputDecoration(
            hintText: context.t('email'),
            prefixIcon: Icon(Icons.alternate_email_rounded, color: p.inkFaint, size: 20),
          ),
          validator: (v) {
            final s = v?.trim() ?? '';
            if (s.isEmpty) return context.t('email_is_required');
            if (!EmailValidator.validate(s)) return context.t('email_form');
            return null;
          },
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _password,
          focusNode: _passFocus,
          obscureText: _hide,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: context.t('password'),
            prefixIcon: Icon(Icons.lock_outline_rounded, color: p.inkFaint, size: 20),
            suffixIcon: Pressable(
              onTap: () => setState(() => _hide = !_hide),
              child: AnimatedSwitcher(
                duration: Motion.quick,
                child: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    key: ValueKey(_hide), color: p.inkFaint, size: 20),
              ),
            ),
          ),
          validator: (v) {
            final s = v ?? '';
            if (s.isEmpty) return context.t('password_is_required');
            if (s.length < 6) return context.t('password_characters');
            return null;
          },
        ),
      ]),
    );
  }
}

/// Soft green light in the corner of the paper.
class _PaperGlow extends StatelessWidget {
  const _PaperGlow();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-.9, -1.05),
            radius: 1.25,
            colors: [p.brand.withValues(alpha: p.isDark ? .16 : .12), p.canvas.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// Lets the user point the app at another server (for the mock server).
class _ServerSheet extends StatefulWidget {
  const _ServerSheet();

  @override
  State<_ServerSheet> createState() => _ServerSheetState();
}

class _ServerSheetState extends State<_ServerSheet> {
  final store = sl<LocalStore>();
  late final _c = TextEditingController(text: store.read(LocalStore.kServer) ?? AppConfig.defaultServer);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)))),
        const SizedBox(height: 18),
        Text(context.t('server_settings'), style: context.type.titleLarge),
        const SizedBox(height: 6),
        Text(context.t('server_hint'), style: context.type.bodySmall),
        const SizedBox(height: 16),
        TextField(controller: _c, keyboardType: TextInputType.url, style: context.type.bodyMedium),
        const SizedBox(height: 16),
        PrimaryButton(
          label: context.t('save_settings_button'),
          onTap: () async {
            final v = _c.text.trim();
            await store.write(LocalStore.kServer, v.isEmpty || v == AppConfig.defaultServer ? null : v);
            if (context.mounted) Navigator.pop(context);
          },
        ),
        const SizedBox(height: 10),
        Center(
          child: SoftButton(
            label: context.t('use_real_server'),
            onTap: () async {
              await store.write(LocalStore.kServer, AppConfig.realServer);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ]),
    );
  }
}
