import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'privacy_policy_screen.g.dart';

/// The policy is bundled straight from `docs/PRIVACY_POLICY.md`, so the app
/// and the published text cannot drift apart (NFR-07, ADR-067).
const privacyPolicyAsset = 'docs/PRIVACY_POLICY.md';

@riverpod
Future<String> privacyPolicyText(Ref ref) =>
    rootBundle.loadString(privacyPolicyAsset);

/// Parent Zone → Privacy policy (NFR-07). Shows the bundled policy offline;
/// no link leaves the app. Renders the small Markdown subset the policy uses:
/// `#`/`##` headings, `- ` bullets and paragraphs.
class PrivacyPolicyScreen extends ConsumerWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(privacyPolicyTextProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy policy'),
        leading: IconButton(
          key: const Key('privacy_back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/parent'),
        ),
      ),
      body: switch (text) {
        AsyncData(:final value) => _PolicyBody(markdown: value),
        AsyncError(:final error) => _failed(error),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _failed(Object error) {
    debugPrint('Loading the privacy policy failed: $error');
    return const Center(
      key: Key('privacy_failed'),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('The privacy policy could not be shown.'),
      ),
    );
  }
}

class _PolicyBody extends StatelessWidget {
  const _PolicyBody({required this.markdown});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final children = <Widget>[];
    for (final raw in markdown.split('\n')) {
      final line = raw.trimRight();
      if (line.isEmpty) continue;
      if (line.startsWith('# ')) {
        children.add(_gap(Text(line.substring(2), style: theme.headlineSmall)));
      } else if (line.startsWith('## ')) {
        children.add(
          _gap(Text(line.substring(3), style: theme.titleLarge), top: 20),
        );
      } else if (line.startsWith('- ')) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: theme.bodyLarge),
                Expanded(
                  child: Text(line.substring(2), style: theme.bodyLarge),
                ),
              ],
            ),
          ),
        );
      } else {
        children.add(_gap(Text(line, style: theme.bodyLarge)));
      }
    }
    return ListView(
      key: const Key('privacy_policy'),
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }

  Widget _gap(Widget child, {double top = 0}) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 10),
    child: child,
  );
}
