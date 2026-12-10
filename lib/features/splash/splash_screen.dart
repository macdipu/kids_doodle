import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
            onPressed: () {},
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ),
      ),
    );
  }
}
