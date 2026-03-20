import 'package:flutter/material.dart';
import '../core/enums/user_role.dart';
import '../domain/entities/product_entity.dart';
import '../domain/entities/user_entity.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/admin_register_screen.dart';
import '../presentation/screens/admin/admin_dashboard_screen.dart';
import '../presentation/screens/admin/create_seller_screen.dart';
import '../presentation/screens/admin/seller_list_screen.dart';
import '../presentation/screens/seller/seller_dashboard_screen.dart';
import '../presentation/screens/seller/profile_setup_screen.dart';
import '../presentation/screens/seller/product/product_list_screen.dart';
import '../presentation/screens/seller/product/product_form_screen.dart';


class AppRouter {
  AppRouter._();

  static const String login = '/login';
  static const String adminRegister = '/admin-register';
  static const String adminDashboard = '/admin-dashboard';
  static const String createSeller = '/create-seller';
  static const String sellerList = '/seller-list';
  static const String sellerDashboard = '/seller-dashboard';
  static const String profileSetup = '/profile-setup';
  static const String productList = '/product-list';
  static const String productForm = '/product-form';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case adminRegister:
        return MaterialPageRoute(builder: (_) => const AdminRegisterScreen());

      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());

      case createSeller:
        return MaterialPageRoute(builder: (_) => const CreateSellerScreen());

      case sellerList:
        return MaterialPageRoute(builder: (_) => const SellerListScreen());

      case sellerDashboard:
        final user = settings.arguments as UserEntity;
        return MaterialPageRoute(
          builder: (_) => SellerDashboardScreen(currentUser: user),
        );

      case profileSetup:
        final user = settings.arguments as UserEntity;
        return MaterialPageRoute(
          builder: (_) => ProfileSetupScreen(currentUser: user),
        );

      case productList:
        final user = settings.arguments as UserEntity;
        return MaterialPageRoute(
          builder: (_) => ProductListScreen(currentUser: user),
        );

      case productForm:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ProductFormScreen(
            currentUser: args?['user'] as UserEntity,
            existingProduct: args?['product'] as ProductEntity?,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
    }
  }

  static void navigateBasedOnRole(BuildContext context, UserEntity user) {
    if (user.role == UserRole.admin) {
      Navigator.pushReplacementNamed(context, AppRouter.adminDashboard);
    } else {
      if (user.isFirstLogin) {
        Navigator.pushReplacementNamed(
          context,
          AppRouter.profileSetup,
          arguments: user,
        );
      } else {
        Navigator.pushReplacementNamed(
          context,
          AppRouter.sellerDashboard,
          arguments: user,
        );
      }
    }
  }
}