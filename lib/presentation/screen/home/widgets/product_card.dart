part of 'home_widgets.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final String title;
  final Color backgroundColor;
  final bool isSeeAll;

  const ProductCard({
    Key? key,
    required this.product,
    required this.title,
    required this.backgroundColor,
    this.isSeeAll = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double discountedPrice =
        product.price - (product.price * (product.discountPercentage / 100));

    return Container(
      margin: EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            routeSlide(
              page: ProductView(
                product: product,
              ),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(
              title == "LATEST ARRIVALS" && !isSeeAll ? 20 : 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  // Image Background Color
                  Container(
                    height: title == "LATEST ARRIVALS" && !isSeeAll ? 240 : 180,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  // Product Image
                  Positioned.fill(
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: CachedNetworkImage(
                          imageUrl: product.imageUrl,
                        ),
                      ),
                    ),
                  ),
                  // Sale Badge
                  if (product.discountPercentage > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'SALE',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  // Favorite Icon
                  Positioned(
                    top: 8,
                    right: 8,
                    child: WishlistButton(product: product),
                  ),
                ],
              ),
              // Product Name
              Column(
                children: [
                  SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 2),
                    width: double.infinity,
                    child: Text(
                      product.name,
                      style: TextStyle(
                        fontSize:
                            title == 'LATEST ARRIVALS' && !isSeeAll ? 22 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 5),
                  // Product Prices (Original and Discounted)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 2),
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "\$ ${discountedPrice.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        if (product.discountPercentage > 0)
                          Text(
                            "\$ ${product.price.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.red,
                              decorationThickness: 2.0,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Row(
                        children: [
                          Text(
                            product.category,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: title == 'LATEST ARRIVALS' && !isSeeAll
                                  ? 15
                                  : 13,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: Colors.yellow[700],
                            size: 20,
                          ),
                          Text(
                            product.averageRating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WishlistButton extends StatefulWidget {
  final Product product;

  const WishlistButton({Key? key, required this.product}) : super(key: key);

  @override
  _WishlistButtonState createState() => _WishlistButtonState();
}

class _WishlistButtonState extends State<WishlistButton> {
  late ValueNotifier<bool> _isFavoriteNotifier;

  @override
  void initState() {
    super.initState();

    // Initialize the notifier with the current state of the product in the wishlist
    _isFavoriteNotifier = ValueNotifier<bool>(
      BlocProvider.of<WishlistBloc>(context).state is WishlistLoadedState &&
          (BlocProvider.of<WishlistBloc>(context).state as WishlistLoadedState)
              .wishlistItems
              .any((item) => item.id == widget.product.id),
    );
  }

  void _toggleWishlist() {
    bool isCurrentlyLiked = _isFavoriteNotifier.value;
    // Toggle the local state first
    _isFavoriteNotifier.value = !isCurrentlyLiked;

    // Trigger the actual bloc event
    BlocProvider.of<WishlistBloc>(context).add(
      ToggleWishlistEvent(widget.product.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isFavoriteNotifier,
      builder: (context, isFavorite, child) {
        return LikeButton(
          isLiked: isFavorite,
          onTap: (isLiked) async {
            _toggleWishlist();
            return !isLiked;
          },
          likeBuilder: (isLiked) {
            return Icon(
              isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              color: isLiked ? Colors.red : Colors.grey[700],
              size: 24,
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _isFavoriteNotifier.dispose();
    super.dispose();
  }
}
