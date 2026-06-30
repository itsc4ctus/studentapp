part of 'map_bloc.dart';

@immutable
sealed class MapState {}

final class MapInitial extends MapState {}

final class MapLoading extends MapState {}

final class MapLoaded extends MapState {
  final double latitude;
  final double longitude;

  MapLoaded({required this.latitude, required this.longitude});
}

final class MapError extends MapState {
  final String errorMessage;

  MapError({required this.errorMessage});
}


  
