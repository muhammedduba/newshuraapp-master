import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.url, this.size = 40, this.ring});

  final String? name;
  final String? url;
  final double size;
  final Color? ring;

  String get _initials {
    final parts = (name ?? '?').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    String first(String s) => String.fromCharCode(s.runes.first).toUpperCase();
    final arabic = RegExp(r'[\u0600-\u06FF]').hasMatch(parts[0]);
    return parts.length == 1 || arabic ? first(parts[0]) : first(parts[0]) + first(parts[1]);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final tint = p.tintFor(name ?? '?');
    final fallback = Container(
      alignment: Alignment.center,
      color: tint,
      child: Text(
        _initials,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w700,
          fontSize: size * .36,
          height: 1,
          color: p.inkOn(tint),
        ),
      ),
    );
    final hasUrl = url != null && url!.startsWith('http');
    return Container(
      width: size,
      height: size,
      padding: ring == null ? null : const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
      child: ClipOval(
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 260),
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              )
            : fallback,
      ),
    );
  }
}

/// Overlapping faces of the people who replied.
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.people, this.size = 24, this.max = 4});
  final List<({String? name, String? url})> people;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = people.take(max).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    final step = size * .68;
    return SizedBox(
      width: step * (shown.length - 1) + size + 4,
      height: size + 4,
      child: Stack(children: [
        for (var i = 0; i < shown.length; i++)
          PositionedDirectional(
            start: i * step,
            child: Avatar(name: shown[i].name, url: shown[i].url, size: size + 4, ring: context.pal.surface),
          ),
      ]),
    );
  }
}
