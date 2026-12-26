import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../app/session_cubit.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/rise_in.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/shura_mark.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/toast.dart';
import '../../data/repositories/auth_repository.dart';
import '../common/item_tile.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_subject.text.trim().isEmpty || _message.text.trim().isEmpty) {
      Toast.show(context, context.t('feedback_snack_bar_message'), tone: ToastTone.error);
      return;
    }
    final user = context.read<SessionCubit>().state.user;
    setState(() => _busy = true);
    try {
      await sl<AuthRepository>().sendFeedback(
        name: user?.name ?? '',
        email: user?.email ?? '',
        message: '${_subject.text.trim()}\t${_message.text.trim()}',
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _sent = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      Toast.show(context, context.t('error_happened_while_sending_feedback'), tone: ToastTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    return Scaffold(
      backgroundColor: p.canvas,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          LargeTitleBar(title: context.t('feedback'), subtitle: context.t('feedback_subtitle'), showBack: true),
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 520),
              switchInCurve: const Cubic(.16, 1, .3, 1),
              child: _sent
                  ? Padding(
                      key: const ValueKey('sent'),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
                      child: Column(children: [
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(color: p.brandWash, shape: BoxShape.circle),
                          child: Center(child: ShuraMarkIntro(size: 40, color: p.brand, breathe: false)),
                        ),
                        const SizedBox(height: 20),
                        Text(context.t('feedback_thanks_title'), textAlign: TextAlign.center, style: t.titleLarge),
                        const SizedBox(height: 6),
                        Text(context.t('feedback_sent_successfully'), textAlign: TextAlign.center, style: t.bodySmall),
                        const SizedBox(height: 22),
                        SoftButton(label: context.t('done'), onTap: () => Navigator.pop(context)),
                      ]),
                    )
                  : Column(key: const ValueKey('form'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SectionLabel(context.t('subject')),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: RiseIn(child: TextField(controller: _subject, style: t.bodyLarge, textInputAction: TextInputAction.next)),
                      ),
                      SectionLabel(context.t('message')),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: RiseIn(
                          delay: const Duration(milliseconds: 60),
                          child: TextField(controller: _message, minLines: 6, maxLines: 12, style: t.bodyLarge),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                        child: PrimaryButton(label: context.t('send'), icon: Icons.send_rounded, busy: _busy, onTap: _send),
                      ),
                    ]),
            ),
          ),
        ],
      ),
    );
  }
}
