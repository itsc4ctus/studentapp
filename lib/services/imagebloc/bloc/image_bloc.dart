import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:studentapp/services/cloudinary/cloudinary.dart';



part 'image_event.dart';
part 'image_state.dart';

class ImageBloc extends Bloc<ImageEvent, ImageState> {
  ImageBloc({CloudinaryService? cloudinaryService})
      : _cloudinaryService = cloudinaryService ?? CloudinaryService.instance,
        super(ImageInitial()) {
    on<UploadImageEvent>(_onUploadImage);
    on<DeleteImageEvent>(_onDeleteImage);
    on<FetchImagesEvent>(_onFetchImages);
  }

  final CloudinaryService _cloudinaryService;

  Future<void> _onUploadImage(
    UploadImageEvent event,
    Emitter<ImageState> emit,
  ) async {
    emit(ImageLoading());
    try {
      final url = await _cloudinaryService.uploadImage(
        event.imageFile.path,
        folder: event.folder ?? 'samples/schools',
      );

      if (url != null) {
        emit(ImageUploaded(url));
      } else {
        emit(ImageError('Upload failed. Please try again.'));
      }
    } catch (e) {
      emit(ImageError('Upload error: $e'));
    }
  }

  Future<void> _onDeleteImage(
    DeleteImageEvent event,
    Emitter<ImageState> emit,
  ) async {
    emit(ImageLoading());
    try {
      final success = await _cloudinaryService.deleteImage(event.publicId);

      if (success) {
        emit(ImageDeleted(event.publicId));
      } else {
        emit(ImageError('Delete failed. Please try again.'));
      }
    } catch (e) {
      emit(ImageError('Delete error: $e'));
    }
  }

  Future<void> _onFetchImages(
    FetchImagesEvent event,
    Emitter<ImageState> emit,
  ) async {
    emit(ImageLoading());
    try {
      final images = await _cloudinaryService.fetchAllImages(
        folder: event.folder ?? 'samples/schools',
      );
      emit(ImageLoaded(images));
    } catch (e) {
      emit(ImageError('Fetch error: $e'));
    }
  }
}