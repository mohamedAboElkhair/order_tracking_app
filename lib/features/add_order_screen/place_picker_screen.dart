import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:place_picker_google/place_picker_google.dart';

class PlacePickerScreen extends StatefulWidget {
  const PlacePickerScreen({super.key});

  @override
  State<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends State<PlacePickerScreen> {
  LatLng? _initialLatLng;

  @override
  void initState() {
    super.initState();
    //  _resolveCurrentLocation();
  }

  // Future<void> _resolveCurrentLocation() async {
  //   try {
  //     LocationPermission permission = await Geolocator.checkPermission();
  //     if (permission == LocationPermission.denied) {
  //       permission = await Geolocator.requestPermission();
  //     }
  //     if (permission == LocationPermission.deniedForever) {
  //       // Fall back to default Kuwait coords
  //       setState(() {
  //         _initialLatLng = const LatLng(29.378586, 47.990341);
  //       });
  //       return;
  //     }
  //     final position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high,
  //     );
  //     setState(() {
  //       _initialLatLng = LatLng(position.latitude, position.longitude);
  //     });
  //   } catch (e) {
  //     // Fallback if location fails
  //     setState(() {
  //       _initialLatLng = const LatLng(29.378586, 47.990341);
  //     });
  //   }
  // }
  // AIzaSyDy0wEkHJQ8pp97mstutyMOXPadON5FWTE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Place Picker')),
      body: PlacePicker(
        apiKey: "AIzaSyCf1jnbvXD_7MtEwlpJ3AdZp_Ro4PG4rdo",
        onPlacePicked: (LocationResult result) {
          debugPrint("Place picked: ${result.formattedAddress}");
        },
        initialLocation: const LatLng(29.378586, 47.990341),
        searchInputConfig: const SearchInputConfig(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          autofocus: false,
          textDirection: TextDirection.ltr,
        ),
        searchInputDecorationConfig: const SearchInputDecorationConfig(
          hintText: "Search for a building, street or ...",
        ),
      ),
    );
  }
}
