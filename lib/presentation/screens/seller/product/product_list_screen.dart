import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/user_entity.dart';
import '../../../providers/product_provider.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../widgets/common/app_error_widget.dart';
import '../../../widgets/product/product_card_widget.dart';
import '../../../../routes/app_router.dart';

class ProductListScreen extends StatefulWidget {
  final UserEntity currentUser;

  const ProductListScreen({super.key, required this.currentUser});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    await context.read<ProductProvider>().loadSellerProducts(widget.currentUser.id);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    Widget body;

    if (productProvider.status == ProductStatus.loading) {
      body = const LoadingWidget(message: 'Loading products...');
    } else if (productProvider.status == ProductStatus.error) {
      body = AppErrorWidget(
        message: productProvider.errorMessage ?? 'Unknown error.',
        onRetry: _loadProducts,
      );
    } else if (productProvider.products.isEmpty) {
      body = EmptyStateWidget(
        message: 'No products yet.\nAdd your first product!',
        icon: Icons.inventory_2_outlined,
        actionLabel: 'Add Product',
        onAction: () => Navigator.pushNamed(
          context,
          AppRouter.productForm,
          arguments: {'user': widget.currentUser},
        ).then((_) => _loadProducts()),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _loadProducts,
        child: ListView.builder(
          itemCount: productProvider.products.length,
          itemBuilder: (context, index) {
            final product = productProvider.products[index];
            return ProductCardWidget(
              product: product,
              onEdit: () => Navigator.pushNamed(
                context,
                AppRouter.productForm,
                arguments: {'user': widget.currentUser, 'product': product},
              ).then((_) => _loadProducts()),
              onDelete: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Product'),
                    content:
                    Text('Delete "${product.title}"? This cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await context.read<ProductProvider>().deleteProduct(
                    product.id,
                    widget.currentUser.id,
                  );
                }
              },
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRouter.productForm,
          arguments: {'user': widget.currentUser},
        ).then((_) => _loadProducts()),
        child: const Icon(Icons.add),
      ),
      body: body,
    );
  }
}