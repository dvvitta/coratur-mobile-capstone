import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/cerita_model.dart';
import '../services/story_props.dart';

/// Benda-benda dari teks adegan: muncul satu per satu, bergoyang pelan, dan
/// melompat berputar saat diketuk.
class StoryPropLayer extends StatelessWidget {
  const StoryPropLayer({
    super.key,
    required this.props,
    required this.sceneTheme,
    required this.idle,
    this.onTap,
  });

  final List<StoryProp> props;
  final StorySceneTheme sceneTheme;

  /// Animasi berulang untuk goyangan pelan.
  final Animation<double> idle;
  final VoidCallback? onTap;

  // Titik tengah (x, y) relatif terhadap panggung; y tanah adalah alasnya.
  static const _ground = [
    Offset(0.13, 0.95),
    Offset(0.87, 0.95),
    Offset(0.7, 0.97),
  ];
  static const _float = [
    Offset(0.13, 0.52),
    Offset(0.87, 0.5),
    Offset(0.7, 0.82),
  ];
  static const _air = [
    Offset(0.72, 0.34),
    Offset(0.3, 0.29),
    Offset(0.5, 0.15),
  ];

  @override
  Widget build(BuildContext context) {
    // Di laut, langit, dan luar angkasa tidak ada tanah untuk berpijak.
    final weightless = switch (sceneTheme) {
      StorySceneTheme.ocean ||
      StorySceneTheme.sky ||
      StorySceneTheme.space => true,
      _ => false,
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final stage = constraints.biggest;
        var low = 0;
        var high = 0;
        return Stack(
          children: [
            for (final (index, prop) in props.indexed)
              () {
                final inAir = prop.place == StoryPropPlace.air;
                final slot = inAir ? high++ : low++;
                final standing = !inAir && !weightless;
                final spot = (inAir
                    ? _air
                    : standing
                    ? _ground
                    : _float)[slot % 3];
                final size =
                    stage.height *
                    switch (prop.place) {
                      StoryPropPlace.big => 0.32,
                      StoryPropPlace.ground => 0.26,
                      StoryPropPlace.air => 0.19,
                    };
                return Positioned(
                  left: spot.dx * stage.width - size / 2,
                  top: spot.dy * stage.height - (standing ? size : size / 2),
                  width: size,
                  height: size,
                  child: _PropView(
                    key: ValueKey(prop.emoji),
                    prop: prop,
                    index: index,
                    standing: standing,
                    idle: idle,
                    onTap: onTap,
                  ),
                );
              }(),
          ],
        );
      },
    );
  }
}

class _PropView extends StatefulWidget {
  const _PropView({
    super.key,
    required this.prop,
    required this.index,
    required this.standing,
    required this.idle,
    this.onTap,
  });

  final StoryProp prop;
  final int index;
  final bool standing;
  final Animation<double> idle;
  final VoidCallback? onTap;

  @override
  State<_PropView> createState() => _PropViewState();
}

class _PropViewState extends State<_PropView> with TickerProviderStateMixin {
  static const _appearMs = 900;

  late final _delayMs = 500 + widget.index * 450;
  late final _enter = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delayMs + _appearMs),
  )..forward();
  late final _appear = CurvedAnimation(
    parent: _enter,
    curve: Interval(
      _delayMs / (_delayMs + _appearMs),
      1,
      curve: Curves.elasticOut,
    ),
  );
  late final _tap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void dispose() {
    _appear.dispose();
    _enter.dispose();
    _tap.dispose();
    super.dispose();
  }

  void _onTap() {
    _tap.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('story_prop_${widget.prop.emoji}'),
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.idle, _enter, _tap]),
        child: FittedBox(
          child: Text(
            widget.prop.emoji,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 40, height: 1.15),
          ),
        ),
        builder: (context, child) {
          final phase = widget.idle.value * 2 * math.pi;
          final sway = math.sin(phase * 3 + widget.index * 2);
          final jump = math.sin(_tap.value * math.pi);
          final spin = Curves.easeInOut.transform(_tap.value) * 2 * math.pi;
          return FractionalTranslation(
            translation: Offset(
              0,
              -jump * 0.7 + (widget.standing ? 0 : sway * 0.12),
            ),
            child: Transform.rotate(
              angle: spin,
              child: Transform.rotate(
                angle: sway * 0.07,
                // Benda di tanah bergoyang dari alasnya.
                alignment: widget.standing
                    ? Alignment.bottomCenter
                    : Alignment.center,
                child: Transform.scale(
                  scale: _appear.value * (1 + jump * 0.25),
                  alignment: widget.standing
                      ? Alignment.bottomCenter
                      : Alignment.center,
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
