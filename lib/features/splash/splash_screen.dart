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
              // First run: no child yet, so a grown-up sets one up (FR-ONB-04).
              final hasChild =
                  (await ref.read(profileRepositoryProvider).all()).isNotEmpty;
              if (context.mounted) {
                context.go(hasChild ? '/profiles' : '/gate?next=%2Fparent');
              }
            },
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ),
      ),
    );
  }
}
