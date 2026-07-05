part of 'image_bloc.dart';

@immutable
sealed class ImageEvent {}

/// Upload a single image file to Cloudinary.
final class UploadImageEvent extends ImageEvent {
  UploadImageEvent(this.imageFile, {this.folder});

  final File imageFile;
  final String? folder;
}

/// Delete an image from Cloudinary by its public_id.
final class DeleteImageEvent extends ImageEvent {
  DeleteImageEvent(this.publicId);

  final String publicId;
}

/// Fetch all images (optionally from a specific folder).
final class FetchImagesEvent extends ImageEvent {
  FetchImagesEvent({this.folder});

  final String? folder;
}