import 'package:get/get.dart';
import 'package:demo4/app/data/services/product_http_service.dart';
import '../controllers/product_http_controller.dart';

class ProductsHttpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductsHttpController>(
      () => ProductsHttpController(productService: ProductHttpService()),
    );
  }
}
