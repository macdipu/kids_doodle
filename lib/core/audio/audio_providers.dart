import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';

part 'audio_providers.g.dart';

@Riverpod(keepAlive: true)
AudioService audioService(Ref ref) {
  final service = TtsAudioService();
  ref.onDispose(service.stop);
  return service;
}
