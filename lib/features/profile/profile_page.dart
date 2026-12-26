import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../app/session_cubit.dart';
import '../../app/settings_cubit.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/press.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/springs.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/segmented.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/toast.dart';
import '../../data/repositories/auth_repository.dart';
import '../common/item_tile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final _name = TextEditingController(text: context.read<SessionCubit>().state.user?.name ?? '');
  String? _photo;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final r = await FilePicker.pickFiles(type: FileType.image);
    final path = r.isEmpty ? null : r.first.path;
    if (path != null) setState(() => _photo = path);
  }

  Future<void> _save() async {
    final session = context.read<SessionCubit>();
    final user = session.state.user;
    final name = _name.text.trim();
    if (user == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      final updated = await sl<AuthRepository>().updateProfile(user, name: name, imagePath: _photo);
      await session.updateUser(updated);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _photo = null;
      });
      Toast.show(context, context.t('profile_updated'), tone: ToastTone.success);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      Toast.show(context, context.t('can_not_update_user_info'), tone: ToastTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    final user = context.watch<SessionCubit>().state.user;
    final settings = context.watch<SettingsCubit>();
    final current = settings.state.locale?.languageCode ?? Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: p.canvas,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          LargeTitleBar(title: context.t('profile_setting'), showBack: true),
          SliverToBoxAdapter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 8),
              Center(
                child: Pressable(
                  onTap: _pickPhoto,
                  child: Stack(clipBehavior: Clip.none, children: [
                    SizedBox(
                      child: _photo == null
                          ? Avatar(name: user?.name, url: user?.image, size: 104, ring: p.surface)
                          : Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: p.sunk),
                              alignment: Alignment.center,
                              child: Icon(Icons.check_rounded, color: p.brand, size: 40),
                            ),
                    ),
                    PositionedDirectional(
                      end: -2,
                      bottom: 2,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(color: p.brand, shape: BoxShape.circle, border: Border.all(color: p.canvas, width: 3)),
                        child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 10),
              Text(user?.email ?? '', textAlign: TextAlign.center, style: t.bodySmall),
              if (_photo != null) Text(context.t('new_photo_ready'), textAlign: TextAlign.center, style: t.labelMedium!.copyWith(color: p.brand)),
              SectionLabel(context.t('user_name')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(controller: _name, style: t.bodyLarge, textInputAction: TextInputAction.done),
              ),
              SectionLabel(context.t('app_language')),
              RiseIn(
                child: TileGroup(children: [
                  for (final l in Strings.supported)
                    Pressable(
                      scale: .98,
                      onTap: () => settings.setLocale(l),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        child: Row(children: [
                          Expanded(child: Text(Strings.names[l.languageCode]!, style: t.titleSmall)),
                          AnimatedScale(
                            scale: current == l.languageCode ? 1 : 0,
                            duration: Motion.base,
                            curve: Motion.pop,
                            child: Icon(Icons.check_rounded, color: p.brand),
                          ),
                        ]),
                      ),
                    ),
                ]),
              ),
              SectionLabel(context.t('text_size')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Segmented(
                  labels: [context.t('text_small'), context.t('text_medium'), context.t('text_large')],
                  index: settings.state.textSize.index,
                  onChanged: (i) => settings.setTextSize(TextSize.values[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                child: AnimatedDefaultTextStyle(
                  duration: Motion.base,
                  curve: Motion.glide,
                  style: t.bodyMedium!.copyWith(color: p.inkSoft),
                  child: Text(context.t('text_size_preview')),
                ),
              ),
              SectionLabel(context.t('appearance')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Segmented(
                  labels: [context.t('theme_system'), context.t('theme_light'), context.t('theme_dark')],
                  index: settings.state.themeMode.index,
                  onChanged: (i) => settings.setThemeMode(ThemeMode.values[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                child: PrimaryButton(label: context.t('save_settings_button'), busy: _busy, onTap: _save),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 32),
            ]),
          ),
        ],
      ),
    );
  }
}
