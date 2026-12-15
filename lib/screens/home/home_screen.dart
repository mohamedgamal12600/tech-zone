import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/state/cart_model.dart';
import '../../core/state/favorites_model.dart';
import '../../core/state/settings_model.dart';
import '../../core/theme/app_colors.dart';
import '../../data/products.dart';
import '../../models/product.dart';
import '../../widgets/app_bottom_bar.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/category_tabs.dart';
import '../../widgets/product_card.dart';
import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageController = PageController(viewportFraction: 0.86);
  final _search = TextEditingController();
  final List<String> _categories = [
    'ALL',
    ...{for (final p in products) p.category},
  ];
  int _category = 0;
  int _nav = 0;
  String _query = '';

  @override
  void dispose() {
    _pageController.dispose();
    _search.dispose();
    super.dispose();
  }

  List<Product> get _visible =>
      products.where((p) {
        final inCategory =
            _category == 0 || p.category == _categories[_category];
        final query = _query.toLowerCase();
        final matches =
            p.name.toLowerCase().contains(query) ||
            p.brand.toLowerCase().contains(query);
        return inCategory && matches;
      }).toList();

  void _resetPage() {
    if (_pageController.hasClients) _pageController.jumpToPage(0);
  }

  Widget _homeBody() {
    final text = Theme.of(context).textTheme;
    final t = context.tr;
    final items = _visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
          child: Row(
            children: [
              const BrandMark(size: 36),
              const Spacer(),
              _HeaderAction(
                icon: Icons.compare_arrows_rounded,
                tooltip: t('home.compare'),
                onTap: () => Navigator.pushNamed(context, '/compare_products'),
              ),
              const SizedBox(width: 6),
              _HeaderAction(
                icon: Icons.favorite_border_rounded,
                tooltip: t('home.favorites'),
                onTap: () => Navigator.pushNamed(context, '/favorites'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(
            children: [
              Expanded(child: Text(t('home.categories'), style: text.titleLarge)),
              IconButton(
                tooltip: t('home.allCategories'),
                onPressed: () => Navigator.pushNamed(context, '/categories'),
                icon: const Icon(Icons.grid_view_rounded, size: 20),
              ),
            ],
          ),
        ),
        CategoryTabs(
          items: _categories,
          selected: _category,
          onSelected: (i) {
            setState(() => _category = i);
            _resetPage();
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (v) {
                    setState(() => _query = v);
                    _resetPage();
                  },
                  decoration: InputDecoration(
                    hintText: t('home.searchHint'),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    suffixIcon:
                        _query.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                                _resetPage();
                              },
                            )
                            : const Icon(Icons.search_rounded, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => Navigator.pushNamed(context, '/search'),
                borderRadius: BorderRadius.circular(AppRadius.field),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: const Icon(Icons.tune_rounded, size: 20),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child:
              items.isEmpty
                  ? Center(
                    child: Text(t('home.empty'), style: text.bodyMedium),
                  )
                  : PageView.builder(
                    controller: _pageController,
                    padEnds: false,
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final p = items[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          left: i == 0 ? 20 : 7,
                          right: 7,
                          bottom: 14,
                        ),
                        child: ProductCard(
                          product: p,
                          isFavorite: context.watch<FavoritesModel>().contains(
                            p.id,
                          ),
                          onFavorite:
                              () => context.read<FavoritesModel>().toggle(p.id),
                          onTap:
                              () => Navigator.pushNamed(
                                context,
                                '/product_details',
                                arguments: p,
                              ),
                          onAddToCart: () {
                            context.read<CartModel>().add(p);
                            if (!context
                                .read<SettingsModel>()
                                .notificationsEnabled) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${p.name} ${t('home.added')}'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watching settings keeps every tab in sync when the theme or language
    // changes from the settings screen.
    context.watch<SettingsModel>();
    final cartCount = context.watch<CartModel>().itemCount;

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _nav,
          children: [_homeBody(), const CartScreen(), const ProfileScreen()],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        index: _nav,
        cartCount: cartCount,
        onChanged: (i) => setState(() => _nav = i),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          child: Icon(icon, size: 19),
        ),
      ),
    );
  }
}
