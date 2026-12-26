import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session_cubit.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/press.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/motion/springs.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/page_glyph.dart';
import '../feedback/feedback_page.dart';
import '../profile/profile_page.dart';

/// The person button in every tab header.
class MeButton extends StatelessWidget {
  const MeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((SessionCubit c) => c.state.user);
    return Pressable(
      onTap: () => showSheet(context, (_) => BlocProvider.value(value: context.read<SessionCubit>(), child: const MeSheet())),
      scale: .9,
      semanticLabel: context.t('profile_setting'),
      child: Avatar(name: user?.name, url: user?.image, size: 36, ring: context.pal.line),
    );
  }
}

/// Who you are, which workspace you're in, and the few account actions.
class MeSheet extends StatelessWidget {
  const MeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    final s = context.watch<SessionCubit>().state;
    final user = s.user;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)))),
          const SizedBox(height: 20),
          Row(children: [
            Avatar(name: user?.name, url: user?.image, size: 58),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? '', style: t.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(user?.email ?? '', style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
          const SizedBox(height: 22),
          Text(context.t('workspaces').toUpperCase(), style: t.labelSmall),
          const SizedBox(height: 8),
          if (s.workspaces.isEmpty)
            Text(context.t('loading_workspaces'), style: t.bodySmall)
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .34),
              child: Container(
                decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(20)),
                child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(4), children: [
                  for (var i = 0; i < s.workspaces.length; i++)
                    RiseIn.index(
                      i,
                      distance: 10,
                      child: _WorkspaceRow(
                        name: s.workspaces[i].name ?? '',
                        place: s.workspaces[i].placeName,
                        image: s.workspaces[i].image,
                        mentions: s.workspaces[i].newMention ?? 0,
                        selected: s.workspaces[i].workspaceId == s.workspaceId,
                        onTap: () async {
                          final id = s.workspaces[i].workspaceId;
                          if (id == null) return;
                          Navigator.pop(context);
                          await context.read<SessionCubit>().switchWorkspace(id);
                        },
                      ),
                    ),
                ]),
              ),
            ),
          const SizedBox(height: 18),
          _ActionRow(
            icon: 'my-profile',
            label: context.t('profile_setting'),
            onTap: () {
              Navigator.pop(context);
              pushPage(context, const ProfilePage());
            },
          ),
          _ActionRow(
            icon: 'comment',
            label: context.t('feedback'),
            onTap: () {
              Navigator.pop(context);
              pushPage(context, const FeedbackPage());
            },
          ),
          _ActionRow(
            icon: 'logout',
            label: context.t('sign_out'),
            color: p.rose,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: Text(context.t('sign_out_title')),
                  content: Text(context.t('sign_out_body')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: Text(context.t('cancel'))),
                    TextButton(
                      onPressed: () => Navigator.pop(d, true),
                      child: Text(context.t('sign_out'), style: TextStyle(color: p.rose)),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                Navigator.pop(context);
                await context.read<SessionCubit>().signOut();
              }
            },
          ),
        ]),
      ),
    );
  }
}

class _WorkspaceRow extends StatelessWidget {
  const _WorkspaceRow({required this.name, this.place, this.image, required this.selected, required this.onTap, this.mentions = 0});
  final String name;
  final String? place;
  final String? image;
  final bool selected;
  final int mentions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      scale: .98,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.glide,
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: selected ? p.surface : Colors.transparent, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Avatar(name: name, url: image, size: 38)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.titleSmall),
              if (place != null && place!.isNotEmpty) Text(place!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodySmall),
            ]),
          ),
          if (mentions > 0)
            Container(
              margin: const EdgeInsetsDirectional.only(end: 8),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: p.roseWash, borderRadius: BorderRadius.circular(99)),
              child: Text('@$mentions', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: p.rose)),
            ),
          AnimatedScale(
            scale: selected ? 1 : 0,
            duration: Motion.base,
            curve: Motion.pop,
            child: Icon(Icons.check_circle_rounded, color: p.brand, size: 22),
          ),
        ]),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.label, required this.onTap, this.color});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = color ?? p.ink;
    return Pressable(
      onTap: onTap,
      scale: .98,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(children: [
          ShuraIcon(icon, size: 22, color: color ?? p.inkSoft),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: context.type.titleSmall!.copyWith(color: c))),
          if (color == null)
            Icon(context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: p.inkFaint),
        ]),
      ),
    );
  }
}
