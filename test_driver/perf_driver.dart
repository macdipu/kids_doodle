// Host side of integration_test/perf_test.dart and transition_test.dart:
// writes the frame timing and transition summaries the tests report to
// build/perf/ (perf_summary.json, transition_summary.json; NFR-01, NFR-03).
//
//   flutter drive --profile --driver=test_driver/perf_driver.dart \
//     --target=integration_test/perf_test.dart -d <device>

import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) return;
    final dir = Directory('build/perf')..createSync(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    final summary = <String, Object?>{};
    for (final entry in data.entries) {
      if (entry.key.endsWith('_timeline')) {
        // Raw timelines are large: keep the summary, write the trace for
        // chrome://tracing / Perfetto next to it.
        final timeline = Timeline.fromJson(entry.value as Map<String, dynamic>);
        final s = TimelineSummary.summarize(timeline);
        await s.writeTimelineToFile(
          entry.key,
          destinationDirectory: dir.path,
          pretty: false,
          includeSummary: false,
        );
        // The engine does not always put its frame events in the VM
        // timeline (none on the Android emulator with Impeller); the
        // *_frames entries (FrameTiming) still hold the frame times.
        final events = timeline.events ?? const <TimelineEvent>[];
        summary[entry.key] = events.any((e) => e.name == 'Frame')
            ? s.summaryJson
            : {'note': 'no engine frame events', 'events': events.length};
      } else {
        summary[entry.key] = entry.value;
      }
    }
    final name = data.containsKey('transitions')
        ? 'transition_summary.json'
        : 'perf_summary.json';
    final out = File('${dir.path}/$name');
    await out.writeAsString(encoder.convert(summary));
    stdout.writeln('Wrote ${out.path}');
  },
);
