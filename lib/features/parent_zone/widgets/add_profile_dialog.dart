import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';

class NewProfile {
  const NewProfile(this.nickname, this.avatar, this.ageBand);

  final String nickname;
  final String avatar;
  final AgeBand ageBand;
}

/// Parent-facing form for a new child. Nickname only, never a full name.
class AddProfileDialog extends StatefulWidget {
  const AddProfileDialog({super.key});

  @override
  State<AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends State<AddProfileDialog> {
  final _name = TextEditingController();
  String _avatar = avatarIds.first;
  AgeBand _band = AgeBand.preK;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = _name.text.trim().isNotEmpty;
    return AlertDialog(
      title: const Text('Add a child'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('nickname_field'),
              controller: _name,
              maxLength: 20,
              decoration: const InputDecoration(labelText: 'Nickname'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                for (final id in avatarIds)
                  InkResponse(
                    key: Key('avatar_$id'),
                    onTap: () => setState(() => _avatar = id),
                    child: Opacity(
                      opacity: id == _avatar ? 1 : 0.4,
                      child: AvatarBadge(avatar: id, size: 64),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SegmentedButton<AgeBand>(
              segments: const [
                ButtonSegment(value: AgeBand.toddler, label: Text('2-3')),
                ButtonSegment(value: AgeBand.preK, label: Text('3-4')),
                ButtonSegment(value: AgeBand.kinder, label: Text('4-6')),
              ],
              selected: {_band},
              onSelectionChanged: (s) => setState(() => _band = s.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_profile'),
          onPressed: valid
              ? () => Navigator.pop(
                  context,
                  NewProfile(_name.text.trim(), _avatar, _band),
                )
              : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
