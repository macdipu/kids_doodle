import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

/// FR-ONB-01: one large "play" button, icon only (no text for children).
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 160,
          height: 160,
          child: IconButton.filled(
            key: const Key('splash_play'),
            iconSize: 96,
            onPressed: () async {
              // TODO: first run should go through the parent gate (FR-ONB-04);
              // until it exists, make sure one default profile is present.
              await ref.read(profileRepositoryProvider).ensureDefault();
              if (context.mounted) context.go('/profiles');
            },
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ),
      ),
    );
  }
}
