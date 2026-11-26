import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'dart:math';
import 'dart:async';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(home: MapPage()));
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Location _locationController = Location();
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  bool _isSimulationMode = false;
  int _currentSimulationIndex = 0;

  static final List<CrimeZone> _crimeZones = [
    CrimeZone(
      name: 'Kandivali Station',
      location: LatLng(19.204243, 72.851792),
      radius: 150,
      riskLevel: RiskLevel.high,
      description:
          'High crime area with frequent pickpocketing and harassment incidents.',
      recentIncidents: 14,
    ),
    CrimeZone(
      name: 'National Park',
      location: LatLng(19.2318375, 72.8632972),
      radius: 120,
      riskLevel: RiskLevel.medium,
      description: 'Moderate risk zone with occasional theft and vandalism.',
      recentIncidents: 7,
    ),
    CrimeZone(
      name: 'Sai kripa hospital',
      location: LatLng(19.195042,72.867131),
      radius: 100,
      riskLevel: RiskLevel.low,
      description: 'Generally safe area with minimal reported incidents.',
      recentIncidents: 3,
    ),
    CrimeZone(
      name: 'Borivali Station',
      location: LatLng(19.195042, 72.867131),
      radius: 200,
      riskLevel: RiskLevel.high,
      description: 'Crowded area prone to chain snatching and vehicle theft.',
      recentIncidents: 16,
    ),
    CrimeZone(
      name: 'BMC Ground',
      location: LatLng(19.213210, 72.876692),
      radius: 150,
      riskLevel: RiskLevel.medium,
      description: 'Moderate risk zone with occasional burglaries reported.',
      recentIncidents: 6,
    ),
    CrimeZone(
      name: 'Magathane Depot',
      location: LatLng(19.220303, 72.865992),
      radius: 120,
      riskLevel: RiskLevel.low,
      description: 'Safe area with rare incidents of petty crimes.',
      recentIncidents: 2,
    ),
    CrimeZone(
      name: 'Samta Nagar Depot',
      location: LatLng(19.205988, 72.865933),
      radius: 180,
      riskLevel: RiskLevel.medium,
      description: 'Area with moderate risk due to occasional vehicle thefts.',
      recentIncidents: 5,
    ),
    // CrimeZone(
    //   name: 'Pune University Campus',
    //   location: LatLng(18.5522, 73.8245),
    //   radius: 250,
    //   riskLevel: RiskLevel.low,
    //   description: 'Generally safe area with minimal reported incidents.',
    //   recentIncidents: 1,
    // ),
    // CrimeZone(
    //   name: 'Aundh Gaon',
    //   location: LatLng(18.5613, 73.8077),
    //   radius: 200,
    //   riskLevel: RiskLevel.medium,
    //   description:
    //       'Moderate risk zone with occasional incidents of harassment and theft.',
    //   recentIncidents: 8,
    // ),
    // CrimeZone(
    //   name: 'Baner Road',
    //   location: LatLng(18.5646, 73.7898),
    //   radius: 150,
    //   riskLevel: RiskLevel.high,
    //   description:
    //       'High crime area known for frequent vehicle thefts and chain snatching.',
    //   recentIncidents: 12,
    // ),
  ];

  late final Set<Polygon> _polygons;

  @override
  void initState() {
    super.initState();
    _polygons = _createCrimePolygons();
    _getCurrentLocation();
    _initLocationTracking();
  }

  Future<void> _getCurrentLocation() async {
    try {
      PermissionStatus permissionStatus =
          await _locationController.hasPermission();
      if (permissionStatus == PermissionStatus.denied) {
        permissionStatus = await _locationController.requestPermission();
      }

      if (permissionStatus == PermissionStatus.granted) {
        LocationData locationData = await _locationController.getLocation();
        setState(() {
          _currentPosition = LatLng(
            locationData.latitude!,
            locationData.longitude!,
          );

          if (_mapController != null) {
            _mapController!.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(target: _currentPosition!, zoom: 14),
              ),
            );
          }
        });
      }
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _initLocationTracking() {
    _locationController.onLocationChanged.listen((LocationData locationData) {
      final newPosition = LatLng(
        locationData.latitude!,
        locationData.longitude!,
      );

      if (_isSimulationMode) return;

      setState(() => _currentPosition = newPosition);
      _checkZoneEntry(newPosition);
    });
  }

  void _toggleSimulation() {
    setState(() {
      _isSimulationMode = !_isSimulationMode;
      if (_isSimulationMode) _startSimulation();
    });
  }

  void _startSimulation() {
    Timer.periodic(Duration(seconds: 5), (timer) {
      if (!_isSimulationMode) timer.cancel();

      setState(() {
        _currentPosition = _crimeZones[_currentSimulationIndex].location;
        _currentSimulationIndex =
            (_currentSimulationIndex + 1) % _crimeZones.length;
      });

      _checkZoneEntry(_currentPosition!);
    });
  }

  void _checkZoneEntry(LatLng position) {
    for (final zone in _crimeZones) {
      final distance = _calculateDistance(position, zone.location);

      if (distance <= zone.radius) {
        if (zone.riskLevel == RiskLevel.high) {
          _showHighRiskAlert(zone);
        }
        break;
      }
    }
  }

  void _showHighRiskAlert(CrimeZone zone) {
    if (zone.riskLevel == RiskLevel.high) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('⚠ High-Risk Zone Alert'),
              content: Text(
                'You have entered ${zone.name}.\n${zone.description}',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            ),
      );
    }
  }

  double _calculateDistance(LatLng a, LatLng b) {
    const R = 6371e3;
    final lat1 = a.latitude * pi / 180;
    final lat2 = b.latitude * pi / 180;
    final deltaLat = (b.latitude - a.latitude) * pi / 180;
    final deltaLon = (b.longitude - a.longitude) * pi / 180;

    final calc =
        sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2);
    return 2 * R * atan2(sqrt(calc), sqrt(1 - calc));
  }

  Set<Polygon> _createCrimePolygons() {
    return _crimeZones.map((zone) {
      return Polygon(
        polygonId: PolygonId(zone.name),
        points: _generateAccurateCircle(zone.location, zone.radius),
        strokeColor: _getColorByRiskLevel(zone.riskLevel).withOpacity(0.7),
        fillColor: _getColorByRiskLevel(zone.riskLevel).withOpacity(0.3),
        strokeWidth: 2,
        consumeTapEvents: true,
        onTap: () => _showZoneDetails(zone),
      );
    }).toSet();
  }

  void _showZoneDetails(CrimeZone zone) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                zone.name,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _getColorByRiskLevel(zone.riskLevel),
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Risk Level: ${zone.riskLevel.toString().split('.').last.toUpperCase()}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 10),
              Text(
                'Description: ${zone.description}',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 10),
              Text(
                'Recent Incidents: ${zone.recentIncidents}',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getColorByRiskLevel(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.high:
        return Colors.red;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.low:
        return Colors.green;
    }
  }

  List<LatLng> _generateAccurateCircle(LatLng center, double radiusMeters) {
    const int numPoints = 100;
    final List<LatLng> points = [];

    for (int i = 0; i < numPoints; i++) {
      double angle = i * (360 / numPoints);
      points.add(_calculateDestinationPoint(center, radiusMeters, angle));
    }

    return points;
  }

  LatLng _calculateDestinationPoint(
    LatLng start,
    double distanceMeters,
    double bearingDegrees,
  ) {
    const double earthRadius = 6371000;

    double lat1 = start.latitude * (pi / 180);
    double lon1 = start.longitude * (pi / 180);
    double bearing = bearingDegrees * (pi / 180);
    double angularDistance = distanceMeters / earthRadius;

    double lat2 = asin(
      sin(lat1) * cos(angularDistance) +
          cos(lat1) * sin(angularDistance) * cos(bearing),
    );

    double lon2 =
        lon1 +
        atan2(
          sin(bearing) * sin(angularDistance) * cos(lat1),
          cos(angularDistance) - sin(lat1) * sin(lat2),
        );

    return LatLng(lat2 * (180 / pi), lon2 * (180 / pi));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crime Incident Zones'),
        actions: [
          IconButton(
            icon: Icon(_isSimulationMode ? Icons.stop : Icons.play_arrow),
            onPressed: _toggleSimulation,
            tooltip: 'Toggle Location Simulation',
          ),
        ],
      ),
      body:
          _currentPosition == null
              ? Center(child: CircularProgressIndicator())
              : GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _currentPosition!,
                  zoom: 12,
                ),
                polygons: _polygons,
                markers:
                    _crimeZones
                        .map(
                          (zone) => Marker(
                            markerId: MarkerId(zone.name),
                            position: zone.location,
                            infoWindow: InfoWindow(
                              title: zone.name,
                              snippet:
                                  'Risk: ${zone.riskLevel.toString().split('.').last}',
                            ),
                          ),
                        )
                        .toSet(),
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                onMapCreated: (controller) {
                  _mapController = controller;
                  if (_currentPosition != null) {
                    controller.animateCamera(
                      CameraUpdate.newCameraPosition(
                        CameraPosition(target: _currentPosition!, zoom: 14),
                      ),
                    );
                  }
                },
              ),
    );
  }
}

enum RiskLevel { low, medium, high }

class CrimeZone {
  final String name;
  final LatLng location;
  final double radius;
  final RiskLevel riskLevel;
  final String description;
  final int recentIncidents;

  const CrimeZone({
    required this.name,
    required this.location,
    required this.radius,
    required this.riskLevel,
    required this.description,
    required this.recentIncidents,
  });
}
