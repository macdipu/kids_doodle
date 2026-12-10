import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

part 'audio_providers.g.dart';

@Riverpod(keepAlive: true)
AudioService audioService(Ref ref) {
  final service = TtsAudioService();
  ref.onDispose(service.stop);
  // The parent can turn the voice off per child (FR-PAR-03); read it at each
  // call so the change applies at once.
  return VoiceGate(
    service,
    () => ref.read(activeProfileProvider).value?.settings.voiceOn ?? true,
  );
}
