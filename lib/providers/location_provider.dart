import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

// Downtown Atlanta — used as a fallback when location permission is denied
// or unavailable (e.g. desktop without GPS), since mock data is Atlanta-area.
const fallbackLocation = LatLng(33.7490, -84.3880);

class LocationNotifier extends StateNotifier<LatLng> {
  LocationNotifier() : super(fallbackLocation);

  Future<bool> requestAndFetch() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      final position = await Geolocator.getCurrentPosition();
      state = LatLng(position.latitude, position.longitude);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LatLng>(
  (ref) => LocationNotifier(),
);
