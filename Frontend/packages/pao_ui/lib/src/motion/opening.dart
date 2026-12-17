import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pao_ui/src/motion/opening_logo.dart';
import 'package:pao_ui/src/tokens/motion.dart';

/// The cold-start opening (P27) from [splash]: the letters settle while
/// [ready] loads, then the logo rises and fades as [child] fades in, about
/// 560 ms when loading is quick. A slow load shows a slim progress line and
/// the letters pop again after each [PaoMotion.openingRest], so the wait
/// reads as alive. [child] is built once [ready] is done, so routing starts
/// with the session loaded; without [ready] it shows at once.
class PaoOpening extends StatefulWidget {
  /// Opens on [child] once [ready] completes, from [splash].
  const PaoOpening({
    required this.child,
    this.ready,
    this.splash = PaoSplash.customer,
    super.key,
  });

  /// The app's native splash, which the opening starts from.
  final PaoSplash splash;

  /// What has to load before the first screen; errors count as done.
  final Future<void>? ready;

  /// The app.
  final Widget child;

  @override
  State<PaoOpening> createState() => _PaoOpeningState();
}

class _PaoOpeningState extends State<PaoOpening> with TickerProviderStateMixin {
  late final _settle = AnimationController(
    vsync: this,
    duration: openingSettle,
  );
  late final _leave = AnimationController(
    vsync: this,
    duration: PaoMotion.base,
  );
  late bool _loaded = widget.ready == null;
  late bool _gone = widget.ready == null;
  bool _settled = false;
  bool _still = false;
  Timer? _again;

  @override
  void initState() {
    super.initState();
    if (_gone) return;
    _settle.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      if (!_settled) setState(() => _settled = true);
      _maybeLeave();
      _popAgain();
    });
    _leave.addStatusListener((s) {
      if (s.isCompleted && mounted) setState(() => _gone = true);
    });
    widget.ready!.whenComplete(() {
      if (!mounted) return;
      _again?.cancel();
      setState(() => _loaded = true);
      _maybeLeave();
    }).ignore();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_gone || _settle.isAnimating || _settle.isCompleted) return;
    // The light set skips the settle and only cross-fades.
    if (context.lightMotion) {
      _still = true;
      _settle.value = 1;
      _leave.duration = context.motion(PaoMotion.base);
    } else {
      _settle.forward();
    }
  }

  void _popAgain() {
    if (_loaded || _still) return;
    _again = Timer(PaoMotion.openingRest, () {
      if (mounted && !_loaded) _settle.forward(from: 0);
    });
  }

  void _maybeLeave() {
    if (_loaded && _settle.isCompleted && !_leave.isAnimating) _leave.forward();
  }

  @override
  void dispose() {
    _again?.cancel();
    _settle.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) return widget.child;
    final leave = CurvedAnimation(parent: _leave, curve: PaoMotion.enter);
    final still = context.lightMotion;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_loaded)
          FadeTransition(
            opacity: leave,
            child: SlideTransition(
              position: Tween(
                begin: Offset(0, still ? 0 : PaoMotion.rise / 800),
                end: Offset.zero,
              ).animate(leave),
              child: widget.child,
            ),
          ),
        IgnorePointer(
          ignoring: _loaded,
          child: FadeTransition(
            opacity: ReverseAnimation(leave),
            child: ColoredBox(
              color: widget.splash.background,
              child: _Logo(
                splash: widget.splash,
                settle: _settle,
                leave: leave,
                waiting: !_loaded && _settled,
                still: still,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({
    required this.splash,
    required this.settle,
    required this.leave,
    required this.waiting,
    required this.still,
  });

  final PaoSplash splash;
  final AnimationController settle;
  final Animation<double> leave;
  final bool waiting;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final up = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(0, still ? 0 : -PaoMotion.slide / PaoSplash.tile),
    ).animate(leave);
    return Center(
      child: RepaintBoundary(
        child: SlideTransition(
          position: up,
          child: OverflowBox(
            maxHeight: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Keeps the tile on the screen's centre line, as on the splash.
                const SizedBox(height: _line + _gap),
                OpeningLogo(progress: settle, splash: splash),
                const SizedBox(height: _gap),
                SizedBox(
                  width: PaoSplash.tile * 0.6,
                  height: _line,
                  child: waiting
                      ? LinearProgressIndicator(
                          minHeight: _line,
                          color: splash.ink,
                          backgroundColor: splash.ink.withValues(alpha: 0.24),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _line = 2.0;
  static const _gap = 24.0;
}
