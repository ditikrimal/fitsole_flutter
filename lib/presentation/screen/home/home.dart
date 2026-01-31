import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:fitsole_flutter/domain/blocs/blocs.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_event.dart';
import 'package:fitsole_flutter/domain/blocs/category/category_event.dart';
import 'package:fitsole_flutter/domain/blocs/category/category_state.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_event.dart';
import 'package:fitsole_flutter/domain/blocs/product/ProductBloc.dart';
import 'package:fitsole_flutter/domain/blocs/wishlist/wishlist_bloc.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/presentation/screen/brand_products/brand_products..dart';
import 'package:fitsole_flutter/presentation/screen/cart/cart_page.dart';
import 'package:fitsole_flutter/presentation/screen/home/widgets/ice_cream_indicator.dart';
import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/profile_page.dart';
import 'package:fitsole_flutter/presentation/screen/search/search_page.dart';
import 'package:fitsole_flutter/presentation/screen/wishlist/wishlist_page.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/brand/brand_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/brand/brand_event.dart';
import 'package:fitsole_flutter/domain/blocs/brand/brand_state.dart';
import 'package:fitsole_flutter/domain/blocs/promo_banner/PromoBannerBloc.dart';
import 'package:fitsole_flutter/presentation/components/widgets.dart';
import 'package:fitsole_flutter/presentation/screen/home/widgets/home_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  final user = GlobalUser().user;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    context.read<PromoBannerBloc>().add(const LoadPromoBanners());
    context.read<BrandBloc>().add(FetchBrands());
    context.read<CategoryBloc>().add(FetchCategories());
    context.read<ProductBloc>().add(const LoadAllProducts());
    context.read<CartBloc>().add(FetchCartItemsEvent());
    context.read<WishlistBloc>().add(FetchWishlistItemsEvent());
    context.read<CheckoutBloc>().add(FetchOrderEvent(userId: user!.id));
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  List<Widget> _pages() {
    return [
      HomePageContent(),
      WishlistPage(),
      ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      body: Column(
        children: [
          if (_selectedIndex == 0)
            CustomAppBar(
              title: "FITSOLE",
            ), // Fixed Custom AppBar
          if (_selectedIndex == 1)
            CustomAppBar(
              title: "YOUR WISHLIST",
            ), // Fixed Custom AppBar
          if (_selectedIndex == 2)
            CustomAppBar(
              title: "PROFILE",
            ),
          Expanded(
            child: CustomRefreshIndicator(
              onRefresh: _loadData,
              builder: (BuildContext context, Widget child,
                  IndicatorController controller) {
                return FancyCircularRefreshIndicator(
                  controller: controller,
                  child: child,
                );
              },
              child: IndexedStack(
                index: _selectedIndex,
                children: _pages(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}

class AnimatedSplash extends StatelessWidget {
  final AnimationController animationController;

  const AnimatedSplash({Key? key, required this.animationController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Opacity(
          opacity: animationController.value,
          child: Transform.scale(
            scale: animationController.value,
            child: Image.asset(
              'assets/splash_effect.png', // Your splash effect image path
              width: 100,
              height: 100,
            ),
          ),
        );
      },
    );
  }
}

class HomePageContent extends StatefulWidget {
  @override
  _HomePageContentState createState() => _HomePageContentState();
}

class _HomePageContentState extends State<HomePageContent> {
  late ScrollController _scrollController;
  bool _showScrollToTopButton = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset >= 400) {
      setState(() {
        _showScrollToTopButton = true;
      });
    } else {
      setState(() {
        _showScrollToTopButton = false;
      });
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return SearchResultsPage(initialQuery: '');
                        },
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          const begin = Offset(0.0, 1.0);
                          const end = Offset.zero;
                          const curve = Curves.easeInOut;

                          var tween = Tween(begin: begin, end: end);
                          var offsetAnimation = animation
                              .drive(tween.chain(CurveTween(curve: curve)));

                          return SlideTransition(
                              position: offsetAnimation, child: child);
                        },
                      ),
                    );
                  },
                  child: CustomSearchBar(
                    isDisabled: true,
                  ),
                ),
                const SizedBox(height: 15),
                _buildPromoBanner(),
                const SizedBox(height: 15),
                _buildBrandFilter(),
                const SizedBox(height: 15),
                _buildProductList(
                    'Most Popular', (state) => state.popularProducts, null),
                const SizedBox(height: 15),
                _buildCategories(),
                const SizedBox(height: 15),
                _buildProductList(
                    'Latest Arrivals', (state) => state.latestProducts, null),
                const SizedBox(height: 15),
                _buildProductList('All Products', (state) => state.allProducts,
                    () {
                  context.read<ProductBloc>().add(const LoadMoreProducts());
                }),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
        if (_showScrollToTopButton)
          Positioned(
            bottom: 20,
            right: 20,
            child: GestureDetector(
              onTap: _scrollToTop,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColorFitsole,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.arrow_upward_outlined,
                  color: ColorsFrave.popColorFitsole,
                  size: 30,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPromoBanner() {
    return BlocBuilder<PromoBannerBloc, PromoBannerState>(
      builder: (context, state) {
        if (state is PromoBannerLoading) {
          return const PromoBannerWidget(promoBanners: [], isLoading: true);
        } else if (state is PromoBannerLoaded) {
          return PromoBannerWidget(promoBanners: state.promoBanners);
        } else if (state is PromoBannerError) {
          return errorContainer('Failed to load promo banners', context);
        } else {
          return Container();
        }
      },
    );
  }

  Widget _buildBrandFilter() {
    return BlocBuilder<BrandBloc, BrandState>(
      builder: (context, state) {
        if (state is BrandLoading) {
          return const BrandFilterWidget(brands: [], isLoading: true);
        } else if (state is BrandLoaded) {
          if (state.brands.isEmpty) {
            return const Text('No brands available');
          }
          return BrandFilterWidget(
            brands: state.brands,
            onBrandSelected: (brand) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BrandProducts(
                    brand: brand,
                    listType: 'brands',
                  ),
                ),
              );
            },
          );
        } else if (state is BrandError) {
          return errorContainer('Failed to load brands', context);
        } else {
          return Container();
        }
      },
    );
  }

  Widget _buildProductList(
      String title,
      List<Product> Function(ProductDataLoaded) productsSelector,
      VoidCallback? onLoadMore) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductsLoading) {
          return ProductListWidget(
            title: title.toUpperCase(),
            isLoading: true,
            products: [],
            hasReachedMax: false,
            onLoadMore: () {}, // Dummy callback when loading
          );
        } else if (state is ProductDataLoaded) {
          return ProductListWidget(
            title: title.toUpperCase(),
            isLoading: false,
            products: productsSelector(state),
            hasReachedMax: state.allProductsHasReachedMax,
            onLoadMore: onLoadMore ??
                () {}, // Use the provided callback or a dummy callback
          );
        } else if (state is ProductError) {
          return errorContainer('Failed to load $title products', context);
        } else {
          return Container();
        }
      },
    );
  }

  Widget _buildCategories() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return const BrandFilterWidget(brands: [], isLoading: true);
        } else if (state is CategoryLoaded) {
          if (state.categories.isEmpty) {
            return const Text('No categories available');
          }
          return CategoriesWidget(
            categories: state.categories,
            isLoading: false,
          );
        } else if (state is CategoryError) {
          return const Text('Failed to load categories');
        } else {
          return errorContainer('Failed to load categories', context);
        }
      },
    );
  }

  Widget errorContainer(String message, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
