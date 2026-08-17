import 'dart:async';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/islamic_patterns.dart';
import '../../core/ui/layout.dart';
import '../../state/settings_controller.dart';
import 'city_picker_screen.dart';

/// Live qibla compass.
///
/// Heading is derived from the accelerometer and magnetometer directly — the
/// same rotation-matrix maths the platform uses — so no location permission
/// and no third-party compass plugin are involved.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  Timer? _availabilityTimer;

  List<double>? _accel;
  List<double>? _magnet;

  /// Smoothed heading in degrees clockwise from magnetic north.
  double? _heading;

  bool _sensorMissing = false;
  bool _wasAligned = false;

  static const double _alignmentTolerance = 5;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _accelSub =
        accelerometerEventStream(
          samplingPeriod: SensorInterval.uiInterval,
        ).listen(
          (e) => _onSensor(accel: [e.x, e.y, e.z]),
          onError: (_) => _markMissing(),
          cancelOnError: true,
        );

    _magSub = magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen(
          (e) => _onSensor(magnet: [e.x, e.y, e.z]),
          onError: (_) => _markMissing(),
          cancelOnError: true,
        );

    // Some devices simply never emit from a missing magnetometer rather than
    // raising an error, so treat silence as "unsupported" too.
    _availabilityTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _heading == null) _markMissing();
    });
  }

  void _markMissing() {
    if (mounted) setState(() => _sensorMissing = true);
  }

  void _onSensor({List<double>? accel, List<double>? magnet}) {
    if (accel != null) _accel = accel;
    if (magnet != null) _magnet = magnet;

    final a = _accel;
    final m = _magnet;
    if (a == null || m == null) return;

    final azimuth = _azimuthFrom(a, m);
    if (azimuth == null) return;

    setState(() {
      _heading = _smooth(_heading, azimuth);
      _sensorMissing = false;
    });
  }

  /// Android's `getRotationMatrix` reduced to just the azimuth we need.
  static double? _azimuthFrom(List<double> a, List<double> m) {
    final hx = m[1] * a[2] - m[2] * a[1];
    final hy = m[2] * a[0] - m[0] * a[2];
    final hz = m[0] * a[1] - m[1] * a[0];

    final normH = math.sqrt(hx * hx + hy * hy + hz * hz);
    // Device is aligned with the field lines — the heading is undefined.
    if (normH < 0.1) return null;

    final normA = math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]);
    if (normA == 0) return null;

    final hX = hx / normH, hY = hy / normH, hZ = hz / normH;
    final aX = a[0] / normA, aZ = a[2] / normA;

    // Only the y component of the M row is needed for the azimuth.
    final mY = aZ * hX - aX * hZ;

    final degrees = math.atan2(hY, mY) * 180 / math.pi;
    return (degrees + 360) % 360;
  }

  /// Low-pass filter applied to the unit vector, so the needle does not jump
  /// when the heading wraps past 360°.
  static double _smooth(double? previous, double next) {
    if (previous == null) return next;
    const factor = 0.15;
    final pr = previous * math.pi / 180;
    final nr = next * math.pi / 180;
    final x = math.cos(pr) + (math.cos(nr) - math.cos(pr)) * factor;
    final y = math.sin(pr) + (math.sin(nr) - math.sin(pr)) * factor;
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  @override
  void dispose() {
    _availabilityTimer?.cancel();
    _accelSub?.cancel();
    _magSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final city = context.watch<SettingsController>().city;
    final qiblaBearing = Qibla(city.coordinates).direction;
    final distance = _distanceToMakkah(city.latitude, city.longitude);

    final heading = _heading;
    // How far the qibla sits from where the phone is pointing.
    final relative = heading == null
        ? null
        : (qiblaBearing - heading + 360) % 360;
    final offBy = relative == null
        ? null
        : (relative > 180 ? 360 - relative : relative);
    final aligned = offBy != null && offBy <= _alignmentTolerance;

    if (aligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = aligned;

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          _Header(city: city.label),
          Expanded(
            child: _sensorMissing && heading == null
                ? EmptyState(
                    icon: Icons.explore_off_rounded,
                    title: 'لا يوجد مستشعر بوصلة',
                    message:
                        'جهازك لا يحتوي على حساس مغناطيسي، لذا لا يمكن '
                        'تحديد الاتجاه.\nزاوية القبلة من ${city.name} هي '
                        '${qiblaBearing.toStringAsFixed(1)}° من الشمال.',
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.lg,
                      Gap.xl,
                      Gap.lg,
                      Gap.xxl,
                    ),
                    child: Column(
                      children: [
                        _Status(
                          aligned: aligned,
                          offBy: offBy,
                          relative: relative,
                        ),
                        Gap.h24,
                        AspectRatio(
                          aspectRatio: 1,
                          child: heading == null
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: c.primary,
                                  ),
                                )
                              : _Compass(
                                  heading: heading,
                                  qiblaBearing: qiblaBearing,
                                  aligned: aligned,
                                ),
                        ),
                        Gap.h24,
                        AppCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: _Fact(
                                  label: 'زاوية القبلة',
                                  value: '${qiblaBearing.toStringAsFixed(1)}°',
                                  icon: Icons.navigation_rounded,
                                ),
                              ),
                              Container(width: 1, height: 40, color: c.outline),
                              Expanded(
                                child: _Fact(
                                  label: 'المسافة إلى مكة',
                                  value: '${distance.round()} كم',
                                  icon: Icons.route_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Gap.h16,
                        Text(
                          'ضع الجهاز مستويًا وابتعد عن المعادن والأجهزة '
                          'الإلكترونية لدقة أعلى.',
                          textAlign: TextAlign.center,
                          style: AppFonts.ui(
                            size: 12,
                            color: c.inkFaint,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static double _distanceToMakkah(double lat, double lng) {
    const earthRadiusKm = 6371.0;
    final makkah = Qibla.MAKKAH;
    double rad(double d) => d * math.pi / 180;

    final dLat = rad(makkah.latitude - lat);
    final dLng = rad(makkah.longitude - lng);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rad(lat)) *
            math.cos(rad(makkah.latitude)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HeroSurface(
      gradient: c.heroGradient,
      borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.sm, Gap.sm, Gap.lg),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: Colors.white,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'اتجاه القبلة',
                      style: AppFonts.ui(
                        size: 17,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      city,
                      style: AppFonts.ui(
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تغيير المدينة',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CityPickerScreen()),
                ),
                icon: const Icon(Icons.place_outlined),
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({
    required this.aligned,
    required this.offBy,
    required this.relative,
  });

  final bool aligned;
  final double? offBy;
  final double? relative;

  @override
  Widget build(BuildContext context) {
    final c = context.c;

    if (offBy == null || relative == null) {
      return Text(
        'جارٍ معايرة البوصلة…',
        style: AppFonts.ui(size: 14, color: c.inkMuted),
      );
    }

    if (aligned) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.xl,
          vertical: Gap.md,
        ),
        decoration: BoxDecoration(
          color: c.primary,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded, color: c.onPrimary, size: 20),
            Gap.w8,
            Text(
              'أنت متجه نحو القبلة',
              style: AppFonts.ui(
                size: 15,
                weight: FontWeight.w800,
                color: c.onPrimary,
              ),
            ),
          ],
        ),
      );
    }

    // A relative bearing under 180° means the qibla is clockwise from here,
    // which for the person holding the phone is to their right.
    final turnRight = relative! <= 180;
    return Column(
      children: [
        Text(
          '${offBy!.round()}°',
          style: AppFonts.ui(size: 30, weight: FontWeight.w800, color: c.ink),
        ),
        Text(
          turnRight ? 'استدر قليلًا إلى اليمين' : 'استدر قليلًا إلى اليسار',
          style: AppFonts.ui(size: 14, color: c.inkMuted),
        ),
      ],
    );
  }
}

class _Compass extends StatelessWidget {
  const _Compass({
    required this.heading,
    required this.qiblaBearing,
    required this.aligned,
  });

  final double heading;
  final double qiblaBearing;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Stack(
      alignment: Alignment.center,
      children: [
        // The dial counter-rotates so north stays pinned to the world.
        AnimatedRotation(
          turns: -heading / 360,
          duration: const Duration(milliseconds: 180),
          child: CustomPaint(
            size: Size.infinite,
            painter: _DialPainter(
              ring: c.outline,
              tick: c.inkFaint,
              north: c.gold,
              label: c.inkMuted,
            ),
          ),
        ),
        AnimatedRotation(
          turns: (qiblaBearing - heading) / 360,
          duration: const Duration(milliseconds: 180),
          child: _QiblaNeedle(active: aligned),
        ),
        Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            color: c.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: aligned ? c.primary : c.outline,
              width: 2,
            ),
          ),
          child: Icon(
            Icons.mosque_rounded,
            color: aligned ? c.primary : c.inkFaint,
            size: 30,
          ),
        ),
      ],
    );
  }
}

class _QiblaNeedle extends StatelessWidget {
  const _QiblaNeedle({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = active ? c.primary : c.gold;
    return Column(
      children: [
        Icon(Icons.arrow_drop_up_rounded, size: 46, color: color),
        Container(width: 4, height: 96, color: color.withValues(alpha: 0.85)),
        const Spacer(),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.ring,
    required this.tick,
    required this.north,
    required this.label,
  });

  final Color ring;
  final Color tick;
  final Color north;
  final Color label;

  static const List<(double, String)> _cardinals = [
    (0, 'شمال'),
    (90, 'شرق'),
    (180, 'جنوب'),
    (270, 'غرب'),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 6;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ring,
    );

    for (var degrees = 0; degrees < 360; degrees += 5) {
      final major = degrees % 45 == 0;
      final angle = (degrees - 90) * math.pi / 180;
      final outer = radius - 2;
      final inner = radius - (major ? 16 : 8);
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        Paint()
          ..strokeWidth = major ? 2.4 : 1
          ..strokeCap = StrokeCap.round
          ..color = degrees == 0 ? north : tick.withValues(alpha: 0.6),
      );
    }

    for (final (degrees, text) in _cardinals) {
      final angle = (degrees - 90) * math.pi / 180;
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: degrees == 0 ? north : label,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      final position =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (radius - 34) -
          Offset(painter.width / 2, painter.height / 2);
      painter.paint(canvas, position);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.ring != ring || old.north != north || old.label != label;
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Icon(icon, size: 19, color: c.primary),
        Gap.h8,
        Text(label, style: AppFonts.ui(size: 11.5, color: c.inkFaint)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppFonts.ui(size: 16, weight: FontWeight.w800, color: c.ink),
        ),
      ],
    );
  }
}
