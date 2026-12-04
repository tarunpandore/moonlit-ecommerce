import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/favorites/favorites_bloc.dart';
import '../core/theme.dart';
import '../widgets/state_views.dart';

class StoreFavorite extends StatelessWidget {
  const StoreFavorite({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoonLitTheme.canvas,
      appBar: AppBar(title: const Text('Saved Lights')),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          if (state.error != null && state.items.isEmpty) {
            return AppStateView.fromError(
              state.error!,
              onRetry: () => context.read<FavoritesBloc>().add(FavoritesLoadRequested()),
            );
          }
          if (state.items.isEmpty) {
            return const AppStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved yet',
              message: 'Tap the heart on any light to keep it here for later.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = state.items[i];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: MoonLitTheme.border),
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: p.imageUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('₹${p.priceRupees.toStringAsFixed(0)} · ${p.wattage}'),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                  onPressed: () => context.read<FavoritesBloc>().add(FavoriteToggled(p)),
                ),
                onTap: () => context.push('/product', extra: p),
              );
            },
          );
        },
      ),
    );
  }
}
