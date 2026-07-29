import 'dart:io';

import 'package:dio/dio.dart';

class ApiService {
  ApiService({Dio? dio, this.useMockResponse = true}) : _dio = dio ?? Dio();

  final Dio _dio;
  final bool useMockResponse;

  Future<String> generateImage({
    required File image,
    required String category,
    required String style,
  }) async {
    if (useMockResponse) {
      await Future.delayed(const Duration(seconds: 2));
      final seed = Uri.encodeComponent(
        '$category-$style-${DateTime.now().millisecondsSinceEpoch}',
      );
      return 'https://picsum.photos/seed/$seed/1200/1600';
    }

    try {
      final fileName = image.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(image.path, filename: fileName),
        'category': category,
        'style': style,
      });

      final response = await _dio.post<Map<String, dynamic>>(
        'https://api.yourapp.com/generate',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 45),
        ),
      );

      final data = response.data;
      final resultUrl = data?['resultUrl'] ?? data?['imageUrl'] ?? data?['url'];
      if (resultUrl is String && resultUrl.isNotEmpty) {
        return resultUrl;
      }
      throw const FormatException(
        'The server response did not include a generated image URL.',
      );
    } on DioException catch (error) {
      throw Exception(_friendlyErrorMessage(error));
    } catch (_) {
      throw Exception('Something went wrong while generating the image.');
    }
  }

  String _friendlyErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection was detected.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null && statusCode >= 500) {
          return 'The server is having trouble right now. Please try again soon.';
        }
        return 'The request could not be completed. Please check the photo, category, and style.';
      default:
        return 'Could not generate the image. Please try again.';
    }
  }
}
