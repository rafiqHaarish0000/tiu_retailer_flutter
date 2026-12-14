import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Reveals the destination in place from the full viewport's bottom-right edge.
class CircularRevealPageRoute<T> extends PageRouteBuilder<T> {
  CircularRevealPageRoute({
    required BuildContext context,
    required WidgetBuilder builder,
    Duration duration = const Duration(milliseconds: 850),
  }) : super(
         allowSnapshotting: false,
         transitionDuration: MediaQuery.disableAnimationsOf(context)
             ? Duration.zero
             : duration,
         reverseTransitionDuration: MediaQuery.disableAnimationsOf(context)
             ? Duration.zero
             : const Duration(milliseconds: 450),
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, animation, _, child) {
           if (MediaQuery.disableAnimationsOf(context)) return child;
           return AnimatedBuilder(
             animation: animation,
             child: child,
             builder: (context, child) {
               final clipper = CircularRevealClipper(
                 progress: const Cubic(
                   .65,
                   0,
                   .25,
                   1,
                 ).transform(animation.value),
               );
               return CustomPaint(
                 foregroundPainter: _CircularRevealEdge(clipper),
                 child: ClipPath(
                   clipBehavior: animation.isCompleted
                       ? Clip.none
                       : Clip.antiAlias,
                   clipper: clipper,
                   child: child,
                 ),
               );
             },
           );
         },
       );

  // Keep the outgoing route stationary while the incoming mask expands.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Simulation? createSimulation({required bool forward}) {
    if (!forward || transitionDuration == Duration.zero) return null;
    return _CircularRevealSimulation(transitionDuration);
  }
}

/// Preserves the sweep when the first layout or a slow frame stalls the clock.
class _CircularRevealSimulation extends Simulation {
  _CircularRevealSimulation(Duration duration)
    : _duration = duration.inMicroseconds / Duration.microsecondsPerSecond;

  final double _duration;
  double _lastTick = 0;
  double _elapsed = 0;

  @override
  double x(double time) {
    if (time > _lastTick) {
      _elapsed += math.min(time - _lastTick, 1 / 30);
      _lastTick = time;
    }
    return math.min(_elapsed / _duration, 1);
  }

  @override
  double dx(double time) => isDone(time) ? 0 : 1 / _duration;

  @override
  bool isDone(double time) => _elapsed >= _duration;
}

class _CircularRevealEdge extends CustomPainter {
  const _CircularRevealEdge(this.clipper);

  final CircularRevealClipper clipper;

  @override
  void paint(Canvas canvas, Size size) {
    if (clipper.progress <= 0 || clipper.progress >= 1) return;
    canvas.drawPath(
      clipper.getClip(size),
      Paint()
        ..color = const Color(0x66C71926)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_CircularRevealEdge oldDelegate) =>
      clipper.progress != oldDelegate.clipper.progress;
}

class CircularRevealClipper extends CustomClipper<Path> {
  const CircularRevealClipper({required this.progress});
  final double progress;

  @override
  Path getClip(Size size) {
    final origin = Alignment.bottomRight.alongSize(size);
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) + 2.0;
    return Path()..addOval(
      Rect.fromCircle(
        center: origin,
        radius: maxRadius * progress.clamp(0.0, 1.0),
      ),
    );
  }

  @override
  bool shouldReclip(CircularRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}

/// Uses the route clock so normal rebuilds never replay component entrances.
class RouteComponentEntrance extends StatelessWidget {
  const RouteComponentEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });
  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final animation = route?.animation;
    if (animation == null || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final routeMs = route!.transitionDuration.inMilliseconds;
    if (routeMs == 0) return child;
    final start = (delay.inMilliseconds / routeMs).clamp(0.0, .99);
    final end = ((delay.inMilliseconds + 350) / routeMs).clamp(
      start + .001,
      1.0,
    );
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final progress = Interval(
          start,
          end,
          curve: const Cubic(.22, 1, .36, 1),
        ).transform(animation.value);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - progress)),
            child: child,
          ),
        );
      },
    );
  }
}

/// A shared, lightweight transition for moving between app screens.
PageRoute<T> smoothAppRoute<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return PageRouteBuilder<T>(
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 520),
    reverseTransitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 380),
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(.035, 0),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: .985, end: 1).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}
