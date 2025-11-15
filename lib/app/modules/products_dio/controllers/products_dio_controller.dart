import 'package:get/get.dart';
import 'package:demo4/app/data/models/product_model.dart';
import 'package:demo4/app/data/services/product_dio_service.dart';
import 'package:flutter/material.dart';

class ProductsDioController extends GetxController {
  final ProductDioService productService;

  ProductsDioController({required this.productService});

  var products = <Product>[].obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var filteredProducts = <Product>[].obs;
  var selectedCategory = 'Semua'.obs;
  var searchQuery = ''.obs;

  // Untuk chained request
  var isProcessingChainedRequest = false.obs;
  var chainedRequestMessage = ''.obs;
  var processedProducts = <Product>[].obs;

  // List kategori unik
  List<String> get categories {
    var allCategories = products.map((p) => p.category).toSet().toList();
    allCategories.insert(0, 'Semua');
    return allCategories;
  }

  @override
  void onInit() {
    fetchProducts();
    super.onInit();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading(true);
      errorMessage('');
      final fetchedProducts = await ProductDioService.fetchProducts();
      products.assignAll(fetchedProducts);
      filteredProducts.assignAll(fetchedProducts);
    } catch (e) {
      errorMessage('Gagal memuat produk: $e');
      products.clear();
      filteredProducts.clear();
    } finally {
      isLoading(false);
    }
  }

  // CHAINED REQUEST METHODS DENGAN Future.wait()

  /// Contoh 1: Parallel processing dengan Future.wait()
  Future<void> performParallelOperations() async {
    try {
      isProcessingChainedRequest(true);
      chainedRequestMessage('Memulai parallel processing...');

      // Step 1: Fetch data (sequential karena dependency)
      chainedRequestMessage('Step 1: Memuat ulang data produk...');
      await fetchProducts();

      // Step 2: Multiple parallel operations menggunakan Future.wait()
      chainedRequestMessage('Step 2: Memproses data secara paralel...');

      final results = await Future.wait([
        _processPremiumProducts(),
        _processBudgetProducts(),
        _calculateCategoryStats(),
        _simulateExternalApiCall(),
      ], eagerError: true);

      // results[0] = premiumProducts
      // results[1] = budgetProducts
      // results[2] = categoryStats
      // results[3] = externalData

      final premiumProducts = results[0] as List<Product>;
      final categoryStats = results[2] as Map<String, int>;

      // Step 3: Gabungkan hasil
      processedProducts.assignAll(premiumProducts);

      chainedRequestMessage(
        'Parallel processing selesai! ${premiumProducts.length} produk premium. '
        'Statistik: ${categoryStats.entries.map((e) => '${e.key}: ${e.value}').join(', ')}',
      );

      Get.snackbar(
        'Berhasil!',
        'Parallel processing selesai dengan ${premiumProducts.length} produk',
        backgroundColor: Colors.green[100],
      );
    } catch (e) {
      chainedRequestMessage('Error dalam parallel processing: $e');
      Get.snackbar(
        'Error',
        'Gagal melakukan parallel processing: $e',
        backgroundColor: Colors.red[100],
      );
    } finally {
      isProcessingChainedRequest(false);
    }
  }

  /// Helper methods untuk parallel processing
  Future<List<Product>> _processPremiumProducts() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate work
    return products
        .where((p) => p.price > 20000)
        .map(
          (p) => p.copyWith(
            price: (p.price * 0.9).round(),
            description: '${p.description} [PREMIUM]',
          ),
        )
        .toList();
  }

  Future<List<Product>> _processBudgetProducts() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return products
        .where((p) => p.price <= 15000)
        .map(
          (p) => p.copyWith(
            price: (p.price * 0.95).round(),
            description: '${p.description} [BUDGET]',
          ),
        )
        .toList();
  }

  Future<Map<String, int>> _calculateCategoryStats() async {
    await Future.delayed(const Duration(milliseconds: 600));
    var stats = <String, int>{};
    for (var product in products) {
      stats[product.category] = (stats[product.category] ?? 0) + 1;
    }
    return stats;
  }

  Future<String> _simulateExternalApiCall() async {
    await Future.delayed(const Duration(seconds: 2));
    return 'External API Response: OK';
  }

  /// Contoh 2: Sequential vs Parallel comparison
  Future<void> compareSequentialVsParallel() async {
    try {
      isProcessingChainedRequest(true);

      // SEQUENTIAL (lambat)
      chainedRequestMessage('Memulai sequential processing...');
      var sequentialStart = DateTime.now();

      var result1 = await _mockOperation('A', 2000);
      var result2 = await _mockOperation('B', 1500);
      var result3 = await _mockOperation('C', 1000);

      var sequentialTime =
          DateTime.now().difference(sequentialStart).inMilliseconds;

      // PARALLEL (cepat)
      chainedRequestMessage('Memulai parallel processing...');
      var parallelStart = DateTime.now();

      var parallelResults = await Future.wait([
        _mockOperation('D', 2000),
        _mockOperation('E', 1500),
        _mockOperation('F', 1000),
      ]);

      var parallelTime =
          DateTime.now().difference(parallelStart).inMilliseconds;

      chainedRequestMessage(
        'Perbandingan selesai!\n'
        'Sequential: $sequentialTime ms\n'
        'Parallel: $parallelTime ms\n'
        'Penghematan: ${sequentialTime - parallelTime} ms',
      );

      Get.snackbar(
        'Benchmark Results',
        'Sequential: ${sequentialTime}ms | Parallel: ${parallelTime}ms',
        backgroundColor: Colors.blue[100],
      );
    } catch (e) {
      chainedRequestMessage('Error dalam benchmark: $e');
    } finally {
      isProcessingChainedRequest(false);
    }
  }

  Future<String> _mockOperation(String name, int delayMs) async {
    await Future.delayed(Duration(milliseconds: delayMs));
    return 'Operation $name completed in ${delayMs}ms';
  }

  /// Contoh 3: Batch processing dengan Future.wait()
  Future<void> processProductsInBatches() async {
    try {
      isProcessingChainedRequest(true);
      chainedRequestMessage('Memulai batch processing...');

      // Bagi produk menjadi batch
      var batchSize = 5;
      var batches = <List<Product>>[];

      for (var i = 0; i < products.length; i += batchSize) {
        var end =
            (i + batchSize < products.length) ? i + batchSize : products.length;
        batches.add(products.sublist(i, end));
      }

      // Process semua batch secara paralel
      chainedRequestMessage(
        'Memproses ${batches.length} batch secara paralel...',
      );

      var processedBatches = await Future.wait(
        batches.map((batch) => _processBatch(batch)),
        eagerError: true,
      );

      // Gabungkan hasil
      var allProcessed = <Product>[];
      for (var batch in processedBatches) {
        allProcessed.addAll(batch);
      }

      processedProducts.assignAll(allProcessed);
      chainedRequestMessage(
        'Batch processing selesai! ${allProcessed.length} produk diproses.',
      );

      Get.snackbar(
        'Batch Processing',
        'Berhasil memproses ${batches.length} batch secara paralel',
        backgroundColor: Colors.purple[100],
      );
    } catch (e) {
      chainedRequestMessage('Error dalam batch processing: $e');
    } finally {
      isProcessingChainedRequest(false);
    }
  }

  Future<List<Product>> _processBatch(List<Product> batch) async {
    // Simulate processing time based on batch size
    await Future.delayed(Duration(milliseconds: batch.length * 200));

    return batch.map((product) {
      return product.copyWith(
        price: product.price + 1000,
        description: '[BATCH] ${product.description}',
      );
    }).toList();
  }

  /// Contoh 4: Future.wait() dengan error handling
  Future<void> performParallelWithErrorHandling() async {
    try {
      isProcessingChainedRequest(true);
      chainedRequestMessage(
        'Memulai parallel processing dengan error handling...',
      );

      var operations = [
        _successfulOperation().catchError((e) => null),
        _sometimesFailingOperation().catchError((e) => null),
        _successfulOperation().catchError((e) => null),
      ];

      var results = await Future.wait(operations, eagerError: false);

      // Filter out null values (yang merupakan hasil dari error)
      var successfulResults = results.whereType<Product>().toList();
      var errorCount = results.where((r) => r == null).length;

      processedProducts.assignAll(successfulResults);

      chainedRequestMessage(
        'Parallel processing dengan error handling selesai!\n'
        'Berhasil: ${successfulResults.length} produk\n'
        'Error: $errorCount operations',
      );

      if (errorCount > 0) {
        Get.snackbar(
          'Warning',
          '${successfulResults.length} berhasil, $errorCount gagal',
          backgroundColor: Colors.orange[100],
        );
      } else {
        Get.snackbar(
          'Success',
          'Semua ${successfulResults.length} operations berhasil',
          backgroundColor: Colors.green[100],
        );
      }
    } catch (e) {
      chainedRequestMessage('Unexpected error: $e');
      Get.snackbar(
        'Error',
        'Unexpected error: $e',
        backgroundColor: Colors.red[100],
      );
    } finally {
      isProcessingChainedRequest(false);
    }
  }

  Future<Product> _successfulOperation() async {
    await Future.delayed(const Duration(seconds: 1));
    return products.first.copyWith(
      description: '[SUCCESS] ${products.first.description}',
    );
  }

  Future<Product> _sometimesFailingOperation() async {
    await Future.delayed(const Duration(seconds: 1));
    if (DateTime.now().millisecond % 2 == 0) {
      throw Exception('Random operation failure');
    }
    return products.length > 1
        ? products[1].copyWith(
            description: '[LUCKY] ${products[1].description}',
          )
        : products.first.copyWith(
            description: '[LUCKY] ${products.first.description}',
          );
  }

  // Existing methods...
  void resetProcessedProducts() {
    processedProducts.clear();
    chainedRequestMessage('');
  }

  void toggleViewProcessedProducts() {
    if (processedProducts.isNotEmpty) {
      filteredProducts.assignAll(processedProducts);
    }
  }

  void showOriginalProducts() {
    filterProducts();
  }

  void filterProducts() {
    if (products.isEmpty) return;

    var filtered = products.where((product) {
      final categoryMatch = selectedCategory.value == 'Semua' ||
          product.category == selectedCategory.value;
      final searchMatch = searchQuery.value.isEmpty ||
          product.name.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ) ||
          product.description.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              );
      return categoryMatch && searchMatch;
    }).toList();

    filteredProducts.assignAll(filtered);
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    filterProducts();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    filterProducts();
  }

  void clearFilters() {
    selectedCategory.value = 'Semua';
    searchQuery.value = '';
    filteredProducts.assignAll(products);
  }

  List<Product> getProductsByCategory(String category) {
    return products.where((p) => p.category == category).toList();
  }

  Future<void> refreshProducts() async {
    await fetchProducts();
  }
}
