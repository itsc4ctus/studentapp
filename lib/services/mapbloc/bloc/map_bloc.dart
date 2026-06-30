import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:studentapp/services/sharedpreferences/mappreferences.dart';

part 'map_event.dart';
part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc() : super(MapInitial()) {

    // ─── FETCH ───────────────────────────────────────────────
    // Reads saved lat/lng from SharedPreferences and emits MapLoaded.
    // If nothing was saved yet, emits MapError.
    on<FetchMapLocation>((event, emit) async {
      emit(MapLoading());
      try {
        final location = await MapPreferences().getMapLocation();
        if (location != null) {
          emit(MapLoaded(
            latitude: location['latitude']!,
            longitude: location['longitude']!,
          ));
        } else {
          emit(MapError(errorMessage: 'No location found'));
        }
      } catch (e) {
        emit(MapError(errorMessage: e.toString()));
      }
    });

    // ─── SAVE ─────────────────────────────────────────────────
    // Writes the lat/lng from the event into SharedPreferences,
    // then emits MapLoaded so the UI updates immediately.
    on<SaveMapLocation>((event, emit) async {
      emit(MapLoading());
      try {
        await MapPreferences().saveMapLocation(event.latitude, event.longitude);
        emit(MapLoaded(latitude: event.latitude, longitude: event.longitude));
      } catch (e) {
        emit(MapError(errorMessage: e.toString()));
      }
    });

    // ─── CLEAR ────────────────────────────────────────────────
    // Removes the saved lat/lng from SharedPreferences,
    // then resets state back to MapInitial (nothing saved).
    on<ClearMapLocation>((event, emit) async {
      emit(MapLoading());
      try {
        await MapPreferences().clearMapLocation();
        emit(MapInitial());
      } catch (e) {
        emit(MapError(errorMessage: e.toString()));
      }
    });
  }
}
