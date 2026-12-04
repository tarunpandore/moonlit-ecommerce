import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../screens/auth_screen/login_screen.dart';
import '../screens/orders_details_page/orders_details.dart';
import '../screens/splash_screen.dart';
import '../screens/store_bottom_navbar.dart';
import '../screens/store_cart.dart';
import '../screens/store_favorite.dart';
import '../screens/store_product.dart';

CustomTransitionPage<void> _slideFadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => _slideFadePage(state, const SplashScreen()),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => _slideFadePage(state, const LoginScreen()),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => _slideFadePage(state, const BottomNavBar()),
    ),
    GoRoute(
      path: '/product',
      pageBuilder: (context, state) {
        final product = state.extra as Product;
        return _slideFadePage(state, StoreProduct(product: product));
      },
    ),
    GoRoute(
      path: '/cart',
      pageBuilder: (context, state) => _slideFadePage(state, const StoreCart()),
    ),
    GoRoute(
      path: '/favorites',
      pageBuilder: (context, state) => _slideFadePage(state, const StoreFavorite()),
    ),
    GoRoute(
      path: '/orders',
      pageBuilder: (context, state) => _slideFadePage(state, const OrdersDetails()),
    ),
  ],
);
