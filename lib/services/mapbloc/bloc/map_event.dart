part of 'map_bloc.dart';

@immutable
sealed class MapEvent {}

class FetchMapLocation extends MapEvent {}

class SaveMapLocation extends MapEvent {
  final double latitude;
  final double longitude;

  SaveMapLocation({required this.latitude, required this.longitude});
}

class ClearMapLocation extends MapEvent {}
