import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/orders/orders_bloc.dart';
import '../core/theme.dart';
import 'orders_details_page/orders_details.dart';
import 'store_cart.dart';
import 'store_favorite.dart';
import 'store_home.dart';
import 'user_profile_page/user_profile_page.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    if (context.read<AuthBloc>().state is AuthAuthenticated) {
      context.read<CartBloc>().add(CartLoadRequested());
      context.read<FavoritesBloc>().add(FavoritesLoadRequested());
      context.read<OrdersBloc>().add(OrdersLoadRequested());
    }
  }

  final List<Widget> _pages = const [
    StoreHome(),
    StoreFavorite(),
    StoreCart(),
    OrdersDetails(),
    UserProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, cartState) {
          return NavigationBar(
            selectedIndex: _index,
            backgroundColor: MoonLitTheme.surface,
            indicatorColor: MoonLitTheme.primary.withValues(alpha: 0.25),
            onDestinationSelected: (idx) {
              HapticFeedback.selectionClick();
              setState(() => _index = idx);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.light_outlined),
                selectedIcon: Icon(Icons.light),
                label: 'Lights',
              ),
              const NavigationDestination(
                icon: Icon(Icons.favorite_outline),
                selectedIcon: Icon(Icons.favorite),
                label: 'Saved',
              ),
              NavigationDestination(
                icon: badges.Badge(
                  showBadge: cartState.totalCount > 0,
                  badgeContent: Text(
                    '${cartState.totalCount}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: const Icon(Icons.shopping_bag),
                label: 'Bag',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Account',
              ),
            ],
          );
        },
      ),
    );
  }
}
