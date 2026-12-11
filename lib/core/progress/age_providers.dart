import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/progress/age_rules.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

part 'age_providers.g.dart';

/// The active child's age rules (ADR-029); preK while no child is active.
@riverpod
AgeRules ageRules(Ref ref) =>
    AgeRules.of(ref.watch(activeProfileProvider).value);
