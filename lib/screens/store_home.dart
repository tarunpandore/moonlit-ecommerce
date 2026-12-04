import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/catalog/catalog_bloc.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../core/theme.dart';
import '../models/product.dart';
import '../widgets/state_views.dart';

const _rooms = <(String?, String)>[
  (null, 'All Rooms'),
  ('desk', 'Desk Setup'),
  ('bedroom', 'Bedroom'),
  ('living-room', 'Living Room'),
  ('drawing-room', 'Drawing Room'),
];

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});

  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoonLitTheme.canvas,
      appBar: AppBar(
        title: const Text(
          'MOONLIT',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 3, fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () {
              context.read<AuthBloc>().add(AuthSignOutRequested());
              context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final state = context.read<CatalogBloc>().state;
          context.read<CatalogBloc>().add(
                CatalogLoadRequested(
                  roomType: state.selectedRoom,
                  query: _searchCtrl.text.trim(),
                ),
              );
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                const Text(
                  'Modular lighting for desks and living spaces.',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (q) => context.read<CatalogBloc>().add(
                        CatalogLoadRequested(
                          roomType: context.read<CatalogBloc>().state.selectedRoom,
                          query: q.trim(),
                        ),
                      ),
                  decoration: InputDecoration(
                    hintText: 'Search desk lamps, wall sconces, orbs...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: MoonLitTheme.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: MoonLitTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: MoonLitTheme.border),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                BlocBuilder<CatalogBloc, CatalogState>(
                  builder: (context, state) {
                    return SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _rooms.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final (slug, label) = _rooms[idx];
                          final selected = state.selectedRoom == slug;
                          return ChoiceChip(
                            label: Text(label),
                            selected: selected,
                            selectedColor: MoonLitTheme.button,
                            backgroundColor: MoonLitTheme.surface,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : MoonLitTheme.ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => context.read<CatalogBloc>().add(
                                  CatalogLoadRequested(
                                    roomType: slug,
                                    query: _searchCtrl.text.trim(),
                                  ),
                                ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                BlocBuilder<CatalogBloc, CatalogState>(
                  builder: (context, state) {
                    if (state.loading && state.products.isEmpty) {
                      return _ShimmerGrid();
                    }
                    if (state.error != null && state.products.isEmpty) {
                      return AppStateView.fromError(
                        state.error!,
                        onRetry: () => context.read<CatalogBloc>().add(
                              CatalogLoadRequested(
                                roomType: state.selectedRoom,
                                query: _searchCtrl.text.trim(),
                              ),
                            ),
                      );
                    }
                    if (state.products.isEmpty) {
                      return AppStateView(
                        icon: Icons.lightbulb_outline_rounded,
                        title: 'No lights found',
                        message: 'Try another room filter or clear your search.',
                        actionLabel: 'Show all lights',
                        onAction: () {
                          _searchCtrl.clear();
                          context.read<CatalogBloc>().add(const CatalogLoadRequested());
                        },
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 840
                            ? 4
                            : constraints.maxWidth >= 560
                                ? 3
                                : 2;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: state.products.length,
                          itemBuilder: (context, i) => _ProductCard(product: state.products[i])
                              .animate()
                              .fadeIn(delay: (i * 50).ms, duration: 320.ms)
                              .slideY(begin: 0.05, end: 0),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/product', extra: product);
      },
      child: Container(
        decoration: BoxDecoration(
          color: MoonLitTheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: MoonLitTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                    child: Hero(
                      tag: 'product-${product.id}',
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: MoonLitTheme.canvas),
                        errorWidget: (_, __, ___) => const Center(
                          child: Icon(Icons.lightbulb_outline, size: 32),
                        ),
                      ),
                    ),
                  ),
                  if (product.stock <= 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: MoonLitTheme.button.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Out of stock',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: BlocBuilder<FavoritesBloc, FavoritesState>(
                      builder: (context, favState) {
                        final fav = favState.isFavorite(product.id);
                        return InkWell(
                          onTap: () =>
                              context.read<FavoritesBloc>().add(FavoriteToggled(product)),
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.white.withValues(alpha: 0.92),
                            child: Icon(
                              fav ? Icons.favorite : Icons.favorite_border,
                              size: 16,
                              color: fav ? Colors.redAccent : MoonLitTheme.ink,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${product.wattage} · ${product.colorTemp}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: MoonLitTheme.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${product.priceRupees.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: MoonLitTheme.bronze,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.72,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: const Color(0xFFE3DDD7),
        highlightColor: MoonLitTheme.canvas,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
