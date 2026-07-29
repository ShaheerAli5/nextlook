import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

class MediaService {
  MediaService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<Uint8List> downloadBytes(String url) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Could not download the generated image.');
    }
    return Uint8List.fromList(data);
  }

  Future<void> saveUrlToGallery({
    required String url,
    required String fileName,
  }) async {
    final bytes = await downloadBytes(url);
    await Gal.putImageBytes(bytes, name: fileName, album: 'Before & After AI');
  }

  Future<void> shareUrl({required String url, required String fileName}) async {
    final bytes = await downloadBytes(url);
    await Share.shareXFiles([
      XFile.fromData(bytes, name: fileName, mimeType: 'image/png'),
    ]);
  }
}
