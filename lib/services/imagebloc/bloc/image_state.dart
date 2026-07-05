part of 'image_bloc.dart';

@immutable
sealed class ImageState {}

final class ImageInitial extends ImageState {}

/// Emitted while an upload / delete / fetch is in progress.
final class ImageLoading extends ImageState {}

/// Emitted after images are successfully fetched.
final class ImageLoaded extends ImageState {
  ImageLoaded(this.images);

  final List<Map<String, dynamic>> images;
}

/// Emitted after a successful upload. Carries the new image's secure URL.
final class ImageUploaded extends ImageState {
  ImageUploaded(this.imageUrl);

  final String imageUrl;
}

/// Emitted after a successful delete.
final class ImageDeleted extends ImageState {
  ImageDeleted(this.publicId);

  final String publicId;
}

/// Emitted when any operation fails.
final class ImageError extends ImageState {
  ImageError(this.message);

  final String message;
}