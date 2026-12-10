import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/core/bn_format.dart';
import 'package:alokpath/core/insets.dart';
import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/features/qibla/domain/compass_feed.dart';
import 'package:alokpath/features/qibla/domain/heading_smoother.dart';
import 'package:alokpath/features/qibla/domain/qibla_calculator.dart';
import 'package:alokpath/features/settings/domain/settings_controller.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/qibla_strings.dart';

enum _CompassState { idle, checking, unavailable, live }

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key, this.active = true});

  /// ট্যাবটি এখন খোলা আছে কি না। বন্ধ থাকলে সেন্সর বন্ধ থাকে (ব্যাটারি বাঁচে)।
  final bool active;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  late final CompassFeed _feed;
  StreamSubscription<CompassSample>? _sub;
  _CompassState _state = _CompassState.idle;
  CompassSample? _sample;
  double? _smoothed;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _feed = AppScope.of(context).compassFeed;
    if (widget.active) {
      unawaited(_start());
    }
  }

  @override
  void didUpdateWidget(QiblaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      if (widget.active) {
        unawaited(_start());
      } else {
        _stop();
      }
    }
  }

  Future<void> _start() async {
    final int id = ++_run;
    setState(() => _state = _CompassState.checking);

    final bool ok = await _feed.isAvailable();
    if (!mounted || id != _run) return;
    if (!ok) {
      setState(() => _state = _CompassState.unavailable);
      return;
    }

    await _sub?.cancel();
    if (!mounted || id != _run) return;
    _sub = _feed.samples().listen(
      (CompassSample s) {
        if (!mounted || id != _run) return;
        // কাঁপুনি কমাতে আগের পাঠের সাথে মিলিয়ে নরম করা।
        final double h = smoothHeading(_smoothed, s.heading);
        _smoothed = h;
        setState(() {
          _sample = CompassSample(
            heading: h,
            accuracyDegrees: s.accuracyDegrees,
            needsCalibration: s.needsCalibration,
          );
        });
      },
      onError: (Object _) {
        if (!mounted || id != _run) return;
        _smoothed = null;
        setState(() {
          _state = _CompassState.unavailable;
          _sample = null;
        });
      },
    );
    setState(() => _state = _CompassState.live);
  }

  void _stop() {
    _run++;
    _sub?.cancel();
    _sub = null;
    _smoothed = null;
    setState(() {
      _state = _CompassState.idle;
      _sample = null;
    });
  }

  @override
  void dispose() {
    _run++;
    _sub?.cancel();
    super.dispose();
  }

  /// কিবলা ফোনের সামনের দিক থেকে কত ডিগ্রি ডানে (+) বা বাঁয়ে (-)।
  double _delta(double bearing, double heading) {
    double d = (bearing - heading) % 360;
    if (d > 180) d -= 360;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = AppScope.of(context).settings;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.qiblaTitle)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, Widget? _) {
          final District district = settings.district;
          final double bearing = qiblaBearing(district);
          final String degrees = toBnDigits(bearing.toStringAsFixed(1));
          final String direction = compassDirectionBn(bearing);
          final CompassSample? s = _sample;

          return ListView(
            padding: screenPadding(context),
            children: <Widget>[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text(QiblaStrings.area),
                  subtitle: Text(district.nameBn),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Semantics(
                  label: '${QiblaStrings.directionTitle}: $degrees ডিগ্রি, $direction',
                  child: SizedBox(
                    width: 260,
                    height: 292,
                    child: Column(
                      children: <Widget>[
                        // ফোনের সামনের দিকের চিহ্ন।
                        Icon(
                          Icons.arrow_drop_down,
                          size: 32,
                          color: theme.colorScheme.onSurface,
                        ),
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: Transform.rotate(
                            // কম্পাস থাকলে চিত্র ঘোরে, যাতে "উ" সত্যিকারের উত্তরে থাকে।
                            angle: s == null ? 0 : -s.heading * math.pi / 180,
                            child: CustomPaint(
                              painter: _DialPainter(
                                bearing: bearing,
                                ring: theme.colorScheme.outline,
                                arrow: theme.colorScheme.primary,
                                label: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _statusLine(theme, bearing),
              if (s != null && s.needsCalibration) ...<Widget>[
                const SizedBox(height: 8),
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      QiblaStrings.calibrate,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Center(
                child: Text(
                  QiblaStrings.directionTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Center(
                child: Text(
                  '$degrees° • $direction',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              Center(
                child: Text(
                  QiblaStrings.fromNorth,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 16),
              Text(QiblaStrings.howTo, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(QiblaStrings.accuracyNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Text(QiblaStrings.verifyTip, style: theme.textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }

  /// কম্পাসের অবস্থা ও "কোন দিকে ঘুরুন" নির্দেশ।
  Widget _statusLine(ThemeData theme, double bearing) {
    final CompassSample? s = _sample;
    String text;
    TextStyle? style = theme.textTheme.titleMedium;

    switch (_state) {
      case _CompassState.idle:
      case _CompassState.checking:
        text = QiblaStrings.checking;
      case _CompassState.unavailable:
        text = QiblaStrings.unavailable;
        style = theme.textTheme.bodyMedium;
      case _CompassState.live:
        if (s == null) {
          text = QiblaStrings.waiting;
        } else {
          final double delta = _delta(bearing, s.heading);
          if (delta.abs() <= 5) {
            text = QiblaStrings.facing;
            style = theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            );
          } else {
            final String turn =
                delta > 0 ? QiblaStrings.turnRight : QiblaStrings.turnLeft;
            text = '${toBnDigits(delta.abs().round().toString())}° $turn';
          }
          if (s.accuracyDegrees >= 0) {
            text = '$text • ${QiblaStrings.accuracy(toBnDigits(s.accuracyDegrees.round().toString()))}';
          }
        }
    }

    return Center(child: Text(text, style: style, textAlign: TextAlign.center));
  }
}

/// দিকচিত্র: বৃত্ত, চার দিকের অক্ষর, আর কিবলার দিকে সবুজ তীর (উপরে = উত্তর)।
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.bearing,
    required this.ring,
    required this.arrow,
    required this.label,
  });

  final double bearing;
  final Color ring;
  final Color arrow;
  final Color label;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2 - 8;

    final Paint ringPaint = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, r, ringPaint);

    // ৮ দিকের দাগ।
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4;
      final double inner = r - (i.isEven ? 14 : 8);
      canvas.drawLine(
        c + Offset(math.sin(a) * inner, -math.cos(a) * inner),
        c + Offset(math.sin(a) * r, -math.cos(a) * r),
        ringPaint,
      );
    }

    // চার দিকের অক্ষর।
    _drawLabel(canvas, c, r - 32, 0, QiblaStrings.north);
    _drawLabel(canvas, c, r - 32, math.pi / 2, QiblaStrings.east);
    _drawLabel(canvas, c, r - 32, math.pi, QiblaStrings.south);
    _drawLabel(canvas, c, r - 32, 3 * math.pi / 2, QiblaStrings.west);

    // কিবলার তীর।
    final double a = bearing * math.pi / 180;
    final Offset tip = c + Offset(math.sin(a) * (r - 6), -math.cos(a) * (r - 6));
    final Paint arrowPaint = Paint()
      ..color = arrow
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c, tip, arrowPaint);
    canvas.drawCircle(tip, 10, Paint()..color = arrow);
    canvas.drawCircle(c, 6, Paint()..color = arrow);
  }

  void _drawLabel(Canvas canvas, Offset c, double radius, double angle, String text) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: label, fontSize: 16, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final Offset center =
        c + Offset(math.sin(angle) * radius, -math.cos(angle) * radius);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DialPainter old) {
    return old.bearing != bearing ||
        old.ring != ring ||
        old.arrow != arrow ||
        old.label != label;
  }
}