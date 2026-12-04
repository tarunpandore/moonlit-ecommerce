import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/cart/cart_bloc.dart';
import 'blocs/catalog/catalog_bloc.dart';
import 'blocs/favorites/favorites_bloc.dart';
import 'blocs/orders/orders_bloc.dart';
import 'core/router.dart';
import 'core/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MoonLitApp());
}

class MoonLitApp extends StatelessWidget {
  const MoonLitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()..add(AuthStarted())),
        BlocProvider(create: (_) => CatalogBloc()..add(const CatalogLoadRequested())),
        BlocProvider(create: (_) => CartBloc()),
        BlocProvider(create: (_) => FavoritesBloc()),
        BlocProvider(create: (_) => OrdersBloc()),
      ],
      child: MaterialApp.router(
        title: 'MoonLit',
        debugShowCheckedModeBanner: false,
        theme: MoonLitTheme.light(),
        routerConfig: appRouter,
      ),
    );
  }
}
