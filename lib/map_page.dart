import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:mod14_103082430002/custom_location.dart';

class MapPage extends StatefulWidget {
  List<CustomLocation> savedLocations = [];

  MapPage({super.key, required this.savedLocations});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController mapController = MapController();
  LatLng center = LatLng(-7.311916, 112.728072);
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Halaman Map")),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: 16,
              onTap: onMapTap
            ),
            mapController: mapController,
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.mod14_103082430002',
              ),

              MarkerLayer(markers: [Marker(point: center, width: 40, height: 40, child: Icon(Icons.location_on, color: Colors.yellow, size: 40))]),

              MarkerLayer(
                markers: widget.savedLocations.map((loc) {
                  return Marker(
                      point: LatLng(loc.lat, loc.lng),
                      width: 40,
                      height: 40,
                      child: Icon(Icons.location_on, color: Colors.red, size: 40)
                  );
                }).toList(),
              )
            ]
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(16))
              ),
              padding: EdgeInsets.all(16.0),
              child: Text(_isLoading ? "Mengambil alamat..." : "Tap di map untuk menambah lokasi")
            )
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        onPressed: _moveToCurrentLocation,
        child: Icon(Icons.location_on)
      ),
    );
  }

  Future<void> _moveToCurrentLocation() async {
    try{
      final LatLng myloc = await getMyLocation();
      setState(() {
        center = myloc;
      });
      mapController.move(center, 16);
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gk bisa shareloc : ${e}"))
      );
    }
  }

  Future<LatLng> getMyLocation() async {
    bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isLocationEnabled) throw Exception('Gps is not enabled');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) throw Exception("Lokasi di tolak");
    }
    if (permission == LocationPermission.deniedForever) throw Exception("Lokasi di tolak selamanya");

    Position pos = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high
      )
    );

    return LatLng(pos.latitude, pos.longitude);
  }

  Future<void> onMapTap(TapPosition tapPosition, LatLng point) async {
    setState(() {
      center = point;
    });

    String alamat = 'tidak ditemukan';
    try {
      List<Placemark> placemarks = await Geocoding().placemarkFromCoordinates(point.latitude, point.longitude);

      if(placemarks.isNotEmpty) {
        final place = placemarks.first;
        alamat = "${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
        CustomLocation loc = CustomLocation(alamat: alamat, lat: point.latitude, lng: point.longitude);
        debugPrint(loc.alamat);
        if (!mounted) return;
        Navigator.pop(context, loc);
      }
    } catch(e) {
      debugPrint(e.toString());
      throw Exception('apani');
    }

    mapController.move(center, 18);
  }
}
