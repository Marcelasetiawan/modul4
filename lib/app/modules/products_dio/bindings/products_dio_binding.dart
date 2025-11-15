import 'package:get/get.dart';
import 'package:demo4/app/data/services/product_dio_service.dart';
import '../controllers/product_dio_controller.dart';

class ProductsDioBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductsDioController>(
      () => ProductsDioController(productService: ProductDioService()),
    );
  }
}
