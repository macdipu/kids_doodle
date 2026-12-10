import 'package:material_ui/material_ui.dart';

const _avatars = <String, (IconData, Color)>{
  'fox': (Icons.pets_rounded, Color(0xFFFF8F00)),
  'bear': (Icons.cruelty_free_rounded, Color(0xFF8D6E63)),
  'owl': (Icons.emoji_nature_rounded, Color(0xFF8E24AA)),
  'bird': (Icons.flutter_dash_rounded, Color(0xFF1E88E5)),
};

/// Avatar ids a profile can pick from.
final List<String> avatarIds = _avatars.keys.toList();

/// A child's avatar: a coloured round badge with an animal icon.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({required this.avatar, this.size = 96, super.key});

  final String avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _avatars[avatar] ?? _avatars['fox']!;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.6, color: Colors.white),
    );
  }
}
