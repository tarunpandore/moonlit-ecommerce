import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../core/theme.dart';
import '../models/product.dart';
import '../widgets/state_views.dart';

class StoreProduct extends StatefulWidget {
  const StoreProduct({super.key, required this.product});
  final Product product;

  @override
  State<StoreProduct> createState() => _StoreProductState();
}

class _StoreProductState extends State<StoreProduct> {
  late String _selectedSize;
  String? _selectedVariety;
  int _galleryIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedSize =
        widget.product.sizes.isNotEmpty ? widget.product.sizes.first : 'Standard';
    _selectedVariety =
        widget.product.varieties.isNotEmpty ? widget.product.varieties.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final gallery = p.images.isNotEmpty ? p.images : [p.imageUrl];
    final outOfStock = p.stock <= 0;
    final lowStock = p.stock > 0 && p.stock <= 5;

    return BlocListener<CartBloc, CartState>(
      listenWhen: (prev, curr) => curr.error != null && prev.error != curr.error,
      listener: (context, state) {
        if (state.error != null) {
          AppFeedback.show(context, state.error!.message, isError: true);
        }
      },
      child: Scaffold(
        backgroundColor: MoonLitTheme.canvas,
        appBar: AppBar(
          title: Text(
            p.roomType.toUpperCase(),
            style: const TextStyle(fontSize: 12, letterSpacing: 2),
          ),
          actions: [
            BlocBuilder<FavoritesBloc, FavoritesState>(
              builder: (context, favState) {
                final fav = favState.isFavorite(p.id);
                return IconButton(
                  onPressed: () {
                    context.read<FavoritesBloc>().add(FavoriteToggled(p));
                    AppFeedback.show(
                      context,
                      fav ? 'Removed from saved lights' : 'Saved to your list',
                    );
                  },
                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                );
              },
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 320,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: PageView.builder(
                      itemCount: gallery.length,
                      onPageChanged: (idx) => setState(() => _galleryIndex = idx),
                      itemBuilder: (context, idx) {
                        final img = CachedNetworkImage(
                          imageUrl: gallery[idx],
                          width: double.infinity,
                          fit: BoxFit.cover,
                        );
                        return idx == 0
                            ? Hero(tag: 'product-${p.id}', child: img)
                            : img;
                      },
                    ),
                  ),
                ),
                if (gallery.length > 1) ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      gallery.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 6,
                        width: _galleryIndex == i ? 18 : 6,
                        decoration: BoxDecoration(
                          color: _galleryIndex == i
                              ? MoonLitTheme.bronze
                              : MoonLitTheme.primary.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(p.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '₹${p.priceRupees.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: MoonLitTheme.bronze,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (outOfStock)
                      const Text(
                        'Currently out of stock',
                        style: TextStyle(fontSize: 13, color: Colors.redAccent),
                      )
                    else if (lowStock)
                      Text(
                        'Only ${p.stock} left',
                        style: const TextStyle(fontSize: 13, color: MoonLitTheme.bronze),
                      )
                    else
                      Text(
                        '${p.stock} ready to ship',
                        style: const TextStyle(fontSize: 13, color: MoonLitTheme.muted),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SpecChip(label: p.wattage),
                    _SpecChip(label: p.colorTemp),
                    _SpecChip(label: p.material),
                    if (p.dimensions.isNotEmpty) _SpecChip(label: p.dimensions),
                  ],
                ),
                if (p.varieties.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text('Finish', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: p.varieties.map((v) {
                      final active = _selectedVariety == v;
                      return ChoiceChip(
                        label: Text(v),
                        selected: active,
                        selectedColor: MoonLitTheme.button,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : MoonLitTheme.ink,
                        ),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedVariety = v);
                        },
                      );
                    }).toList(),
                  ),
                ],
                if (p.sizes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Modular Edition', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: p.sizes.map((s) {
                      final active = _selectedSize == s;
                      return ChoiceChip(
                        label: Text(s),
                        selected: active,
                        selectedColor: MoonLitTheme.button,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : MoonLitTheme.ink,
                        ),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedSize = s);
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  p.description,
                  style: const TextStyle(fontSize: 14, height: 1.6, color: MoonLitTheme.muted),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: outOfStock
                  ? null
                  : () {
                      if (context.read<AuthBloc>().state is! AuthAuthenticated) {
                        AppFeedback.show(
                          context,
                          'Sign in to add lights to your bag.',
                          actionLabel: 'Sign in',
                          onAction: () => context.go('/login'),
                        );
                        return;
                      }
                      context
                          .read<CartBloc>()
                          .add(CartItemAdded(productId: p.id, size: _selectedSize));
                      AppFeedback.show(
                        context,
                        'Added ${p.title} to your bag',
                        actionLabel: 'View bag',
                        onAction: () => context.push('/cart'),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: MoonLitTheme.button,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(outOfStock ? 'Out of stock' : 'Add to bag'),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MoonLitTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MoonLitTheme.border),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
