import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';

part 'parent_gate_providers.g.dart';

/// One service for the whole app so the lockout and fresh window survive
/// navigation.
@Riverpod(keepAlive: true)
ParentGateService parentGateService(Ref ref) => ParentGateService();
