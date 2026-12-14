import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.hotelStream});

  final Stream<List<Map<String, dynamic>>>? hotelStream;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  // Initial map location: Bintulu, Sarawak
  static const LatLng _fcsitLocation = LatLng(3.201049, 113.0468177);

  LatLng? _currentLocation;
  bool _isLocating = false;
  String? _locationMessage;

  Future<void> _locateMe() async {
    setState(() {
      _isLocating = true;
      _locationMessage = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage('Please enable your location service.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage(
          'Location permission denied. Please allow location access.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission is permanently denied. '
          'Please enable it in your browser settings.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      final userLocation = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentLocation = userLocation;
      });

      _mapController.move(userLocation, 15);

      await _findNearestHotel(position.latitude, position.longitude);
    } catch (e) {
      _showMessage('Unable to get your location. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<void> _findNearestHotel(
    double userLatitude,
    double userLongitude,
  ) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('hotels')
          .get();

      if (snapshot.docs.isEmpty) {
        _showMessage('No hotels are available in the database.');
        return;
      }

      String? nearestHotel;
      double shortestDistance = double.infinity;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final latitude = data['latitude'];
        final longitude = data['longitude'];

        if (latitude is! num || longitude is! num) {
          continue;
        }

        final distance = Geolocator.distanceBetween(
          userLatitude,
          userLongitude,
          latitude.toDouble(),
          longitude.toDouble(),
        );

        if (distance < shortestDistance) {
          shortestDistance = distance;
          nearestHotel = data['hotelName']?.toString() ?? 'Unnamed hotel';
        }
      }

      if (nearestHotel == null) {
        _showMessage('No hotels with valid coordinates were found.');
        return;
      }

      final distanceInKm = shortestDistance / 1000;

      _showMessage(
        'Nearest hotel: $nearestHotel '
        '(${distanceInKm.toStringAsFixed(2)} km away)',
      );
    } catch (e) {
      _showMessage('Unable to find the nearest hotel.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    setState(() {
      _locationMessage = message;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Map')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream:
            widget.hotelStream ??
            FirebaseFirestore.instance
                .collection('hotels')
                .snapshots()
                .map(
                  (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
                ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load hotel locations.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final hotelMarkers = <Marker>[];

          for (final data in snapshot.data!) {
            final latitude = data['latitude'];
            final longitude = data['longitude'];

            if (latitude is! num || longitude is! num) {
              continue;
            }

            final hotelName = data['hotelName']?.toString() ?? 'Hotel';

            hotelMarkers.add(
              Marker(
                point: LatLng(latitude.toDouble(), longitude.toDouble()),
                width: 180,
                height: 100,
                child: GestureDetector(
                  onTap: () {
                    _showMessage(
                      '$hotelName\n'
                      'Latitude: ${latitude.toDouble()}\n'
                      'Longitude: ${longitude.toDouble()}',
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 38,
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 3),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              hotelName,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              'Lat: ${latitude.toDouble()}',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              'Long: ${longitude.toDouble()}',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          if (_currentLocation != null) {
            hotelMarkers.add(
              Marker(
                point: _currentLocation!,
                width: 45,
                height: 45,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  size: 35,
                ),
              ),
            );
          }

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _fcsitLocation,
                  initialZoom: 14,
                  minZoom: 3,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(markers: hotelMarkers),
                ],
              ),

              if (snapshot.data!.isEmpty)
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No hotels available at the moment.'),
                        ),
                      ),
                    ),
                  ),
                ),

              Positioned(
                right: 15,
                top: 15,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoomIn',
                      tooltip: 'Zoom in',
                      onPressed: () {
                        final zoom = _mapController.camera.zoom;
                        _mapController.move(
                          _mapController.camera.center,
                          zoom + 1,
                        );
                      },
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton.small(
                      heroTag: 'zoomOut',
                      tooltip: 'Zoom out',
                      onPressed: () {
                        final zoom = _mapController.camera.zoom;
                        _mapController.move(
                          _mapController.camera.center,
                          zoom - 1,
                        );
                      },
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton(
                      heroTag: 'locateMe',
                      tooltip: 'Locate me',
                      onPressed: _isLocating ? null : _locateMe,
                      child: _isLocating
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.my_location),
                    ),
                  ],
                ),
              ),

              if (_locationMessage != null)
                Positioned(
                  left: 12,
                  right: 75,
                  bottom: 25,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(_locationMessage!),
                    ),
                  ),
                ),

              const Positioned(
                left: 8,
                bottom: 5,
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10, backgroundColor: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
