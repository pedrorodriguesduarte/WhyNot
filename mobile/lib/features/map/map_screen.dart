import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/geo.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/shared/widgets/common.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.mission});

  final MissionModel mission;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  double? _latitude;
  double? _longitude;
  String? _message;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() {
          _loading = false;
          _message = AppLocalizations.of(context).mapGpsOff;
        });
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() {
          _loading = false;
          _message = AppLocalizations.of(context).mapDenied;
        });
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 12)),
      );
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = AppLocalizations.of(context).mapFail;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;
    final distance = mission.hasTarget && _latitude != null
        ? distanceMeters(_latitude!, _longitude!, mission.latitude!, mission.longitude!)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(mission.label, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(mission.locationLabel ?? 'Perto de você', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: _MockMapPainter(hasUser: _latitude != null, hasTarget: mission.hasTarget),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 16),
          if (_loading) const LinearProgressIndicator(color: AppColors.accent, backgroundColor: AppColors.surface),
          if (distance != null)
            Text(formatDistance(distance), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.accent)),
          if (_message != null) Text(_message!, style: const TextStyle(color: AppColors.muted, height: 1.4)),
          const SizedBox(height: 12),
          const Text(
            'Mapa de desenvolvimento. A linha liga você ao ponto quando a missão tem um destino. Uma API de mapas entra no lugar deste mock.',
            style: TextStyle(color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          WhyNotButton(label: 'Atualizar posição', secondary: true, onPressed: _locate),
        ],
      ),
    );
  }
}

class _MockMapPainter extends CustomPainter {
  _MockMapPainter({required this.hasUser, required this.hasTarget});

  final bool hasUser;
  final bool hasTarget;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(28)),
      Paint()..color = AppColors.surface,
    );
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (var step = 1; step < 4; step++) {
      final x = size.width * step / 4;
      final y = size.height * step / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final user = Offset(size.width * 0.38, size.height * 0.62);
    final target = Offset(size.width * 0.68, size.height * 0.34);
    if (hasUser && hasTarget) {
      canvas.drawLine(user, target, Paint()..color = AppColors.accent..strokeWidth = 2);
    }
    if (hasUser) canvas.drawCircle(user, 8, Paint()..color = AppColors.white);
    if (hasTarget) canvas.drawCircle(target, 10, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(covariant _MockMapPainter oldDelegate) {
    return oldDelegate.hasUser != hasUser || oldDelegate.hasTarget != hasTarget;
  }
}
