import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'data/datasources/local/hive_boxes.dart';
import 'data/datasources/local/local_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/seller_repository_impl.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/usecases/auth/login_usecase.dart';
import 'domain/usecases/auth/register_admin_usecase.dart';
import 'domain/usecases/auth/logout_usecase.dart';
import 'domain/usecases/seller/create_seller_usecase.dart';
import 'domain/usecases/seller/get_all_sellers_usecase.dart';
import 'domain/usecases/seller/deactivate_seller_usecase.dart';
import 'domain/usecases/product/create_product_usecase.dart';
import 'domain/usecases/product/update_product_usecase.dart';
import 'domain/usecases/product/delete_product_usecase.dart';
import 'domain/usecases/product/get_seller_products_usecase.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/seller_provider.dart';
import 'presentation/providers/product_provider.dart';
import 'routes/app_router.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await HiveBoxes.openBoxes();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localDataSource = LocalDataSource();

    final authRepository = AuthRepositoryImpl(localDataSource);
    final sellerRepository = SellerRepositoryImpl(localDataSource);
    final productRepository = ProductRepositoryImpl(localDataSource);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            loginUsecase: LoginUsecase(authRepository),
            registerAdminUsecase: RegisterAdminUsecase(authRepository),
            logoutUsecase: LogoutUsecase(authRepository),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SellerProvider(
            createSellerUsecase: CreateSellerUsecase(sellerRepository),
            getAllSellersUsecase: GetAllSellersUsecase(sellerRepository),
            deactivateSellerUsecase: DeactivateSellerUsecase(sellerRepository),
            sellerRepository: sellerRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(
            createProductUsecase: CreateProductUsecase(productRepository),
            updateProductUsecase: UpdateProductUsecase(productRepository),
            deleteProductUsecase: DeleteProductUsecase(productRepository),
            getSellerProductsUsecase: GetSellerProductsUsecase(productRepository),
            productRepository: productRepository,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Admin Seller Dashboard',
        debugShowCheckedModeBanner: false,
        onGenerateRoute: AppRouter.generateRoute,
        home: const _SplashRouter(),
      ),
    );
  }
}

class _SplashRouter extends StatefulWidget {
  const _SplashRouter();

  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    final localDataSource = LocalDataSource();
    final authRepository = AuthRepositoryImpl(localDataSource);
    final currentUser = await authRepository.getCurrentUser();

    if (!mounted) return;

    if (currentUser != null) {
      authProvider.setCurrentUser(currentUser);
      AppRouter.navigateBasedOnRole(context, currentUser);
    } else {
      Navigator.pushReplacementNamed(context, AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store, size: 80, color: Colors.blue),
            SizedBox(height: 16),
            Text(
              'Admin & Seller',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}