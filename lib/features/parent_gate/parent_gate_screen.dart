import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';

/// Only Parent Zone paths are valid targets (no open redirects).
String safeNext(String? next) =>
    next != null && next.startsWith('/parent') ? next : '/parent';

/// The child's way out of the gate: back to the home map.
const gateHomeKey = Key('gate_home');

class ParentGateScreen extends ConsumerStatefulWidget {
  const ParentGateScreen({this.next, super.key});

  final String? next;

  @override
  ConsumerState<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends ConsumerState<ParentGateScreen> {
  String _entry = '';
  String? _message;
  Timer? _ticker;

  ParentGateService get _gate => ref.read(parentGateServiceProvider);

  @override
  void initState() {
    super.initState();
    if (_gate.isLockedOut) _startTicker();
    // A lockout saved before the app was closed still applies.
    unawaited(
      _gate.restore().then((_) {
        if (mounted && _gate.isLockedOut) setState(_startTicker);
      }),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (!_gate.isLockedOut) {
          _ticker?.cancel();
          _message = null;
        }
      });
    });
  }

  void _digit(String d) {
    if (_gate.isLockedOut || _entry.length >= 3) return;
    setState(() => _entry += d);
  }

  void _back() {
    if (_entry.isEmpty) return;
    setState(() => _entry = _entry.substring(0, _entry.length - 1));
  }

  void _submit() {
    final result = _gate.verify(_entry);
    switch (result.status) {
      case GateStatus.passed:
        context.go(safeNext(widget.next));
      case GateStatus.wrong:
        setState(() {
          _entry = '';
          _message = 'Not quite. ${result.attemptsLeft} tries left.';
        });
      case GateStatus.lockedOut:
        setState(() {
          _entry = '';
          _message = null;
        });
        _startTicker();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = _gate.isLockedOut;
    final prompt = _gate.challenge.prompt;
    final question = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          locked
              ? 'Locked. Try again in '
                    '${_gate.lockoutRemaining.inSeconds + 1} s.'
              : prompt,
          key: const Key('gate_prompt'),
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          _entry.isEmpty ? ' ' : _entry,
          key: const Key('gate_entry'),
          style: Theme.of(context).textTheme.displaySmall,
        ),
        if (_message != null) Text(_message!),
      ],
    );
    final pad = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 312),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
            _PadButton(
              key: Key('pad_$d'),
              label: d,
              onPressed: locked ? null : () => _digit(d),
            ),
          _PadButton(
            key: const Key('pad_back'),
            icon: Icons.backspace_rounded,
            onPressed: locked ? null : _back,
          ),
          _PadButton(
            key: const Key('pad_0'),
            label: '0',
            onPressed: locked ? null : () => _digit('0'),
          ),
          _PadButton(
            key: const Key('pad_ok'),
            icon: Icons.check_rounded,
            onPressed: locked || _entry.isEmpty ? null : _submit,
          ),
        ],
      ),
    );
    // A child who opened the gate by mistake needs a way back to play: a
    // home button in the child's corner (top-left), and the system back
    // goes home too instead of closing the app (FR-HOME-05, FR-PAR-01).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('For grown-ups'),
          toolbarHeight: 80,
          leadingWidth: 88,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: IconButton(
              key: gateHomeKey,
              tooltip: 'Back to play',
              iconSize: 40,
              constraints: const BoxConstraints(minWidth: 72, minHeight: 72),
              icon: const Icon(Icons.home_rounded),
              onPressed: () => context.go('/home'),
            ),
          ),
        ),
        // A phone in landscape has no room for the question above the pad
        // (the last two rows were cut off): put them side by side, and
        // scroll if even that does not fit (FR-PAR-01).
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth > box.maxHeight;
              final padV = wide ? 4.0 : 16.0;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: padV),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.maxHeight - 2 * padV,
                  ),
                  child: Center(
                    child: wide
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 360,
                                  ),
                                  child: question,
                                ),
                              ),
                              const SizedBox(width: 32),
                              pad,
                            ],
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                question,
                                const SizedBox(height: 16),
                                pad,
                              ],
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PadButton extends StatelessWidget {
  const _PadButton({this.label, this.icon, this.onPressed, super.key});

  final String? label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 72,
      child: FilledButton.tonal(
        onPressed: onPressed,
        child: icon != null
            ? Icon(icon, size: 32)
            : Text(label!, style: const TextStyle(fontSize: 30)),
      ),
    );
  }
}
