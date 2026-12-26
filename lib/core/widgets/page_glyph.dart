import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../utils/file_kind.dart';

/// Soft square with the file-type icon, tinted by kind.
class PageGlyph extends StatelessWidget {
  const PageGlyph({super.key, required this.kind, this.size = 44});
  final FileKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (tint, wash) = kind.colors(context.pal);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: wash, borderRadius: BorderRadius.circular(size * .32)),
      child: SvgPicture.asset(
        kind.asset,
        width: size * .5,
        height: size * .5,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      ),
    );
  }
}

/// Any icon from assets/shura_icons, tinted.
class ShuraIcon extends StatelessWidget {
  const ShuraIcon(this.name, {super.key, this.size = 22, this.color});
  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? context.pal.ink;
    return SvgPicture.asset('assets/shura_icons/$name.svg',
        width: size, height: size, colorFilter: ColorFilter.mode(c, BlendMode.srcIn));
  }
}
