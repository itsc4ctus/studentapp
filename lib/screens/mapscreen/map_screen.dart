import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:remixicon/remixicon.dart';
import 'package:share_plus/share_plus.dart';
import 'package:studentapp/data/constants.dart';
import 'package:studentapp/services/mapbloc/bloc/map_bloc.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Create MapBloc and immediately fetch any saved location from SharedPreferences
      create: (_) => MapBloc()..add(FetchMapLocation()),
      child: const _MapBody(),
    );
  }
}

// ─── Body is StatefulWidget to hold TextEditingControllers for the dialog ────
class _MapBody extends StatefulWidget {
  const _MapBody();

  @override
  State<_MapBody> createState() => _MapBodyState();
}

class _MapBodyState extends State<_MapBody> {
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  // Shows a dialog with two TextFields to enter lat and lng.
  // On Save → dispatches SaveMapLocation to the Bloc.
  void _showAddLocationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _latController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Latitude',
                hintText: 'e.g. 10.882194',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lngController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Longitude',
                hintText: 'e.g. 76.078156',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _latController.clear();
              _lngController.clear();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final lat = double.tryParse(_latController.text.trim());
              final lng = double.tryParse(_lngController.text.trim());
              if (lat != null && lng != null) {
                // Dispatch SaveMapLocation → Bloc writes to SharedPreferences
                context
                    .read<MapBloc>()
                    .add(SaveMapLocation(latitude: lat, longitude: lng));
                _latController.clear();
                _lngController.clear();
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapBloc, MapState>(
      builder: (context, state) {
        final bool hasLocation = state is MapLoaded;

        return Scaffold(
          appBar: AppBar(
            title: const Text('College Location'),
            centerTitle: true,
            actions: [
              // Show share + clear buttons only when a location is loaded
              if (hasLocation) ...[
                IconButton(
                  onPressed: () {
                    // Build a Google Maps link with the saved coordinates
                    final loaded = state as MapLoaded;
                    final googleMapsUrl =
                        'https://www.google.com/maps?q=${loaded.latitude},${loaded.longitude}';
                    Share.share(
                      'College Location\n$googleMapsUrl',
                      subject: 'College Location',
                    );
                  },
                  icon: const Icon(Remix.share_forward_line),
                  tooltip: 'Share Location',
                ),
                IconButton(
                  onPressed: () {
                    // Dispatch ClearMapLocation → Bloc removes from SharedPreferences → emits MapInitial
                    context.read<MapBloc>().add(ClearMapLocation());
                  },
                  icon: const Icon(AppConstants.deleteIcon),
                  tooltip: 'Clear Location',
                ),
              ],
            ],
          ),

          body: _buildBody(context, state),

          // Show FAB only when no location is saved and not loading
          floatingActionButton: !hasLocation && state is! MapLoading
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddLocationDialog(context),
                  icon: const Icon(Icons.add_location_alt),
                  label: const Text('Add Location'),
                )
              : null,
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MapState state) {

    // ─── LOADING ──────────────────────────────────────────────
    if (state is MapLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // ─── LOADED → show map with marker ────────────────────────
    if (state is MapLoaded) {
      final location = LatLng(state.latitude, state.longitude);
      return FlutterMap(
        options: MapOptions(
          initialCenter: location,
          initialZoom: 16.0,
        ),
        children: [
          // OpenStreetMap tile layer — free, no API key needed
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.studentapp',
          ),
          // Marker at the saved location
          MarkerLayer(
            markers: [
              Marker(
                point: location,
                width: 50,
                height: 50,
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 50,
                ),
              ),
            ],
          ),
        ],
      );
    }

    // ─── INITIAL / ERROR → no location saved ──────────────────
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'No location saved',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Press the button below to add a location.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          // Show error details only for unexpected errors (not "No location found")
          if (state is MapError && state.errorMessage != 'No location found') ...[
            const SizedBox(height: 12),
            Text(
              state.errorMessage,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}
