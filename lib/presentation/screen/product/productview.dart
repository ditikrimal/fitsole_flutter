import 'package:fitsole_flutter/data/local_storage/secure_storage.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_event.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_state.dart';
import 'package:fitsole_flutter/domain/blocs/wishlist/wishlist_bloc.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/domain/models/brand.dart';
import 'package:fitsole_flutter/domain/models/response/response_user.dart';
import 'package:fitsole_flutter/domain/services/color_extraction.dart';
import 'package:fitsole_flutter/domain/services/rating_service.dart';
import 'package:fitsole_flutter/domain/services/user_services.dart';
import 'package:fitsole_flutter/presentation/helpers/helpers.dart';
import 'package:fitsole_flutter/presentation/screen/brand_products/brand_products..dart';
import 'package:fitsole_flutter/presentation/screen/cart/cart_page.dart';
import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:like_button/like_button.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductView extends StatefulWidget {
  final Product product;

  ProductView({required this.product, super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView>
    with SingleTickerProviderStateMixin {
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 0;
  int _quantity = 1;
  bool _isAddedToCart = false;
  late AnimationController _animationController;
  late Animation<Offset> _animationOffset;
  late Animation<double> _animationScale;
  late OverlayEntry _overlayEntry;
  GlobalKey _bagIconKey = GlobalKey();
  Color _dominantColor = Colors.white;
  Color _secondaryColor = Colors.black;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    );

    _animationOffset = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(1.0, -2.0),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationScale = Tween<double>(
      begin: 1,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _extractColors();
  }

  Future<void> _extractColors() async {
    Map<String, Color> colors =
        await ColorExtractionService.getDominantAndSecondaryColors(
            widget.product.imageUrl);
    setState(() {
      _dominantColor = colors['dominant'] ?? Colors.white;
      _secondaryColor = colors['secondary'] ?? Colors.white;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _colorFromHex(String hexColor) {
    final hexCode = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  void _submitReview(double rating, String reviewText) async {
    try {
      await ReviewService(
        secureStorage.readToken(),
      ).submitReview(
        productId: widget.product.id.toString(),
        rating: rating,
        reviewText: reviewText,
      );

      setState(() {
        widget.product.reviews.add(Review(
          userId: 12,
          rating: rating.toInt(),
          review: reviewText,
          userName: GlobalUser().user!.fullName,
          createdAt: DateTime.now(),
        ));
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Review submitted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit review: $e')),
      );
    }
  }

  Offset _calculateOffset(GlobalKey globalKey) {
    final RenderBox renderBox =
        globalKey.currentContext!.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    return offset;
  }

  void _createOverlayEntry() {
    final Offset startOffset = _calculateOffset(_bagIconKey);
    final RenderBox appBarRenderBox = context.findRenderObject() as RenderBox;
    final Offset endOffset = appBarRenderBox.localToGlobal(Offset(
        appBarRenderBox.size.width - 50,
        50)); // Adjust this to target the cart icon

    _overlayEntry = OverlayEntry(
      builder: (context) => AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          final Offset offset = Offset.lerp(
            startOffset,
            endOffset,
            _animationController.value,
          )!;
          return Positioned(
            left: offset.dx,
            top: offset.dy,
            child: Transform.scale(
              scale: _animationScale.value,
              child: Icon(
                CupertinoIcons.bag_fill,
                color:
                    _colorFromHex(widget.product.colors[_selectedColorIndex]),
                size: 30,
              ),
            ),
          );
        },
      ),
    );

    Overlay.of(context).insert(_overlayEntry);
  }

  void _addToCartAnimation() {
    _createOverlayEntry();
    _animationController.forward().then((_) {
      _overlayEntry.remove();
      _animationController.reset();
      setState(() {
        _isAddedToCart = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = GlobalUser().user;
    if (currentUser == null) {
      return Center(
        child: Text('Error: No current user found.'),
      );
    }

    bool hasUserReviewed =
        widget.product.reviews.any((review) => review.userId == currentUser.id);
    Review? userReview;
    if (hasUserReviewed) {
      userReview = widget.product.reviews
          .firstWhere((review) => review.userId == currentUser.id);
    }

    return Scaffold(
      backgroundColor: _dominantColor,
      body: Column(
        children: [
          _buildAppBar(),
          SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductImage(),
                    _buildProductDetails(
                        currentUser, hasUserReviewed, userReview),
                  ],
                ),
              ),
            ),
          ),
          _buildAddToCartButton(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      color: _dominantColor,
      padding: EdgeInsets.fromLTRB(8, 30, 8, 0),
      height: MediaQuery.of(context).size.height * 0.12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back_ios_new),
            color: _dominantColor.computeLuminance() > 0.5
                ? Colors.black
                : Colors.white,
          ),
          Stack(
            children: [
              IconButton(
                key: GlobalKey(),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CartPage()),
                  );
                },
                icon: Icon(Icons.shopping_bag_outlined),
                color: _dominantColor.computeLuminance() > 0.5
                    ? Colors.black
                    : Colors.white,
                iconSize: 30,
              ),
              Positioned(
                right: 7,
                top: 7,
                child: BlocBuilder<CartBloc, CartState>(
                  builder: (context, state) {
                    if (state is CartLoadedState &&
                        state.cartItems.isNotEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          state.cartItems.length.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    } else {
                      return SizedBox.shrink();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    return Container(
      child: Stack(
        children: [
          Container(
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Positioned.fill(
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Image.network(
                  widget.product.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BrandProducts(
                          brand: Brand(
                            brand: widget.product.brand,
                          ),
                          listType: 'brands',
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _dominantColor.computeLuminance() > 0.5
                              ? Colors.black.withOpacity(0.7)
                              : Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${widget.product.brand.toUpperCase()}',
                          style: TextStyle(
                            color: _dominantColor.computeLuminance() > 0.5
                                ? Colors.white
                                : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.product.quantity < 10 && widget.product.quantity > 0)
                  _buildStockLimitedSection(false)
                else if (widget.product.quantity == 0)
                  _buildStockLimitedSection(true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetails(
      User currentUser, bool hasUserReviewed, Review? userReview) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 30,
        horizontal: 30,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 5,
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProductTitleAndWishlistButton(),
          SizedBox(height: 10),
          _buildPriceSection(),
          SizedBox(height: 5),
          _buildRatingsRow(),
          SizedBox(height: 20),
          _buildProductDescription(),
          SizedBox(height: 20),
          _buildColorAndSizeSelectors(),
          _buildReviewsSection(hasUserReviewed, userReview),
        ],
      ),
    );
  }

  Widget _buildStockLimitedSection(bool isOutOfStock) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.red[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 3),
            child: Icon(
              isOutOfStock
                  ? CupertinoIcons.exclamationmark_triangle_fill
                  : CupertinoIcons.bag_fill,
              color: Colors.red,
              size: 20,
            ),
          ),
          SizedBox(width: 5),
          Text(
            isOutOfStock
                ? 'Out of Stock'
                : 'Only ${widget.product.quantity} left',
            style: TextStyle(
              color: Colors.red,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTitleAndWishlistButton() {
    return Row(
      children: [
        Text(
          widget.product.name,
          style: TextStyle(
            color: _secondaryColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Spacer(),
        BlocBuilder<WishlistBloc, WishlistState>(
          builder: (context, state) {
            bool isFavorite = false;

            if (state is WishlistLoadedState) {
              isFavorite = state.wishlistItems
                  .any((item) => item.id == widget.product.id);
            }

            return LikeButton(
              isLiked: isFavorite,
              onTap: (isLiked) async {
                await userServices.ToggleWishList(widget.product.id);
                return !isLiked;
              },
              likeBuilder: (isLiked) {
                return Icon(
                  isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  color: isLiked ? Colors.red : Colors.grey[700],
                  size: 30,
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildRatingsRow() {
    return Row(
      children: [
        Icon(
          CupertinoIcons.star_fill,
          color: Colors.yellow[700],
          size: 20,
        ),
        SizedBox(width: 5),
        Text(
          '${widget.product.averageRating.toStringAsFixed(1)}',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
          ),
        ),
        SizedBox(width: 5),
        Text(
          '(${widget.product.numberOfRatings} Ratings)',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
          ),
        ),
        Spacer(),
        Text(
          'Quantity Sold: ${widget.product.quantitySold}',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '\$${(widget.product.price * (1 - widget.product.discountPercentage / 100)).toStringAsFixed(2)}',
              style: TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            if (widget.product.discountPercentage > 0)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(120),
                ),
                child: Text(
                  '${widget.product.discountPercentage.toStringAsFixed(0)}% OFF',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 5),
        if (widget.product.discountPercentage > 0)
          Text(
            '\$${widget.product.price.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 18,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }

  Widget _buildProductDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Description',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 5),
        Text(
          widget.product.description,
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildColorAndSizeSelectors() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey[300]!,
                width: 2,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Color',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 10),
              Container(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.product.colors.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColorIndex = index;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(15),
                        margin: EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _colorFromHex(widget.product.colors[index]),
                          border: Border.all(
                            color: _selectedColorIndex == index
                                ? Colors.black
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
        SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey[300]!,
                width: 2,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Size',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 15),
              Container(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.product.sizes.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedSizeIndex = index;
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 10),
                        padding: EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 15,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedSizeIndex == index
                              ? Colors.black
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            widget.product.sizes[index],
                            style: TextStyle(
                              color: _selectedSizeIndex == index
                                  ? Colors.white
                                  : Colors.black,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 15),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection(bool hasUserReviewed, Review? userReview) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Reviews',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        if (hasUserReviewed) _buildUserReview(userReview!),
        SizedBox(height: 20),
        if (!hasUserReviewed) _buildWriteReviewButton(),
        if (widget.product.reviews.isNotEmpty)
          _buildCustomerReviews(hasUserReviewed),
      ],
    );
  }

  Widget _buildUserReview(Review userReview) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Container(
        padding: EdgeInsets.only(
          left: 20,
          top: 10,
          right: 20,
          bottom: 20,
        ),
        margin: EdgeInsets.only(
          top: 20,
        ),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 3,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(CupertinoIcons.star_fill, color: Colors.amber, size: 18),
                SizedBox(width: 5),
                Text(
                  userReview.rating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorsFrave.primaryColorFitsole,
                  ),
                ),
                Spacer(),
                Text(
                  'Your Review',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              userReview.review,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWriteReviewButton() {
    return GestureDetector(
      onTap: () => _showReviewDialog(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: ColorsFrave.primaryColorFitsole,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.pencil, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text(
              'Write a Review',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerReviews(bool hasUserReviewed) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasUserReviewed) ...[
            SizedBox(height: 10),
          ],
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: widget.product.reviews.length,
            itemBuilder: (context, index) {
              final review = widget.product.reviews[index];
              if (review.userId == GlobalUser().user!.id) return Container();
              return Container(
                margin: EdgeInsets.only(bottom: 15),
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 3,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(CupertinoIcons.star_fill,
                            color: Colors.amber, size: 18),
                        SizedBox(width: 5),
                        Text(
                          review.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorsFrave.primaryColorFitsole,
                          ),
                        ),
                        Spacer(),
                        Text(
                          review.userName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      review.review,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAddToCartButton() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 5,
            blurRadius: 7,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Display selected color
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(
                CupertinoIcons.bag,
                color: ColorsFrave.primaryColorFitsole,
                key: _bagIconKey,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  Text(
                    'Selected Color:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave.primaryColorFitsole,
                    ),
                  ),
                  SizedBox(width: 5),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _colorFromHex(
                          widget.product.colors[_selectedColorIndex]),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                  ),
                ]),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Selected Size: ${widget.product.sizes[_selectedSizeIndex]}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorsFrave.primaryColorFitsole,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Divider(
            color: Colors.grey[300],
            thickness: 2,
          ),
          SizedBox(height: 10),

          // Add to Cart button with animation
          ElevatedButton(
            onPressed: () {
              setState(() {
                _isAddedToCart = true;
              });

              context.read<CartBloc>().add(
                    AddToCartEvent(
                      widget.product.id,
                      _quantity,
                      widget.product.sizes[_selectedSizeIndex],
                      widget.product.colors[_selectedColorIndex],
                    ),
                  );

              _addToCartAnimation(); // Trigger animation

              Future.delayed(Duration(seconds: 3), () {
                setState(() {
                  _isAddedToCart = false;
                });
              });
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              backgroundColor: _isAddedToCart
                  ? Color.fromARGB(255, 152, 152, 152)
                  : ColorsFrave.primaryColorFitsole,
            ),
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(child: child, scale: animation);
              },
              child: _isAddedToCart
                  ? Row(
                      key: ValueKey<int>(1),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          padding: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: ColorsFrave.popColorFitsole,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: Colors.black,
                            size: 22,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Added to cart',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Add to Cart',
                      key: ValueKey<int>(0),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showReviewDialog(BuildContext context) {
    final TextEditingController reviewController = TextEditingController();
    double rating = 0;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    "Rate this Product",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: ColorsFrave.primaryColorFitsole,
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Divider(color: Colors.grey[300], thickness: 1),
                SizedBox(height: 10),
                Center(
                  child: RatingBar.builder(
                    initialRating: 0,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemBuilder: (context, _) => Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 30,
                    ),
                    onRatingUpdate: (newRating) {
                      rating = newRating;
                    },
                  ),
                ),
                SizedBox(height: 20),
                Divider(color: Colors.grey[300], thickness: 1),
                SizedBox(height: 15),
                TextField(
                  controller: reviewController,
                  decoration: InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: ColorsFrave.primaryColorFitsole,
                        width: 2,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.all(15),
                    hintText: 'Write your review here...',
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                    fillColor: Colors.grey[100],
                    filled: true,
                  ),
                  maxLines: 3,
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 4,
                          shadowColor: Colors.grey.withOpacity(0.5),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          _submitReview(rating, reviewController.text);
                          setState(() {
                            rating = 0;
                            reviewController.clear();
                          });
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: ColorsFrave.primaryColorFitsole,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 4,
                          shadowColor:
                              ColorsFrave.primaryColorFitsole.withOpacity(0.5),
                        ),
                        child: Text(
                          'Submit',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
