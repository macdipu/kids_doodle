import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

/// Nickname of the profile made when a child starts playing before a
/// grown-up has set one up. A parent can rename it in Parent Zone.
const defaultNickname = 'Buddy';

/// Avatar of the default profile.
const defaultAvatar = 'fox';

/// Starts a play session from the play button and returns where to go.
///
/// Profiles are optional (ADR-021): with none, a default child is created
/// and made active; with exactly one, that child is made active; both go
/// straight to the home map. Only with two or more children does the child
/// pick their avatar first.
Future<String> startPlay(WidgetRef ref) async {
  final repo = ref.read(profileRepositoryProvider);
  final kids = await repo.all();
  if (kids.length > 1) return '/profiles';
  final child = kids.isEmpty
      ? await repo.create(
          nickname: defaultNickname,
          avatar: defaultAvatar,
          ageBand: AgeBand.preK,
        )
      : kids.single;
  await ref.read(activeProfileProvider.notifier).select(child);
  return '/home';
}
