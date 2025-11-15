import 'package:dio/dio.dart';
import 'package:demo4/app/data/models/product_model.dart';
import 'package:flutter/foundation.dart';

class ProductDioService {
  static const String endpoint =
      'https://68fe3e347c700772bb133f00.mockapi.io/api/v1/products';
  static final Dio _dio = Dio()
    ..interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );

  static Future<List<Product>> fetchProducts() async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _dio.get(endpoint);
      stopwatch.stop();
      print('DIO: elapsed ${stopwatch.elapsedMilliseconds} ms');

      final List data = response.data as List;
      return data
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      stopwatch.stop();
      print(
        'DIO: error after ${stopwatch.elapsedMilliseconds} ms -> ${e.message}',
      );
      rethrow;
    } catch (e) {
      stopwatch.stop();
      print(
        'DIO: unknown error after ${stopwatch.elapsedMilliseconds} ms -> $e',
      );
      rethrow;
    }
  }
}
