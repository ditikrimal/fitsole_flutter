part of 'home_widgets.dart';

class PromoBannerWidget extends StatefulWidget {
  final List<PromoBanner> promoBanners;
  final bool isLoading;

  const PromoBannerWidget({
    Key? key,
    required this.promoBanners,
    this.isLoading = false,
  }) : super(key: key);

  @override
  _PromoBannerWidgetState createState() => _PromoBannerWidgetState();
}

class _PromoBannerWidgetState extends State<PromoBannerWidget> {
  final PageController _pageController = PageController();
  Timer? _timer;

  Map<String, Map<String, Color>> _colorsCache = {};

  @override
  void initState() {
    super.initState();
    if (!widget.isLoading) {
      _preloadColors();
      _startAutoScroll();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PromoBannerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading && !widget.isLoading) {
      _preloadColors();
      _startAutoScroll();
    } else if (widget.isLoading) {
      _timer?.cancel();
    }
  }

  void _startAutoScroll() {
    _timer?.cancel(); // Cancel any previous timers
    _timer = Timer.periodic(Duration(seconds: 5), (timer) {
      if (_pageController.page == widget.promoBanners.length - 1) {
        _pageController.animateToPage(
          0,
          duration: Duration(milliseconds: 600),
          curve: Curves.easeIn,
        );
      } else {
        _pageController.nextPage(
          duration: Duration(milliseconds: 600),
          curve: Curves.easeIn,
        );
      }
    });
  }

  Future<void> _preloadColors() async {
    final imageUrls =
        widget.promoBanners.map((banner) => banner.product.imageUrl).toList();
    final colors = await ColorExtractionService.batchExtractColors(imageUrls);
    setState(() {
      _colorsCache = colors;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200, // Adjusted height for the design
      child: widget.isLoading ? _buildLoadingSkeleton() : _buildContent(),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 2),
              width: MediaQuery.of(context).size.width - 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 10),
          Container(
            width: 80,
            height: 8,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (widget.promoBanners.isEmpty) {
      return Center(child: Text('No promo banners available'));
    }

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.promoBanners.length,
            itemBuilder: (context, index) {
              final banner = widget.promoBanners[index];
              final colors = _colorsCache[banner.product.imageUrl] ??
                  {
                    'dominant': Colors.grey.shade300,
                    'secondary': Colors.blue.shade300,
                  };

              // Ensure the colors are not null
              final backgroundColor =
                  colors['dominant'] ?? Colors.grey.shade300;
              final discountColor = colors['secondary'] ?? Colors.blue.shade300;

              // Calculate the brightness of the background color
              final isDarkBackground =
                  ThemeData.estimateBrightnessForColor(backgroundColor) ==
                      Brightness.dark;

              // Set text color based on background brightness
              final flashSaleTextColor =
                  isDarkBackground ? Colors.white : Colors.black;

              // Check if the discount color is similar in brightness to the background color
              final isDarkDiscountColor =
                  ThemeData.estimateBrightnessForColor(discountColor) ==
                      Brightness.dark;
              if (isDarkBackground == isDarkDiscountColor) {
                // If brightness is similar, use a complementary color for better visibility
                final adjustedDiscountColor =
                    isDarkBackground ? Colors.white : Colors.black;

                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      routeSlide(
                        page: ProductView(
                          product: banner.product,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 2),
                    width: MediaQuery.of(context).size.width - 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: backgroundColor,
                    ),
                    child: Stack(
                      children: [
                        // Left Section with Text
                        Positioned(
                          left: 20,
                          top: 20,
                          bottom: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "FLASH SALE",
                                style: TextStyle(
                                  color: flashSaleTextColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 30,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: adjustedDiscountColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  '${banner.product.discountPercentage.toStringAsFixed(0)}% OFF',
                                  style: TextStyle(
                                    color: adjustedDiscountColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Right Section with Image
                        Positioned(
                          right: 20,
                          top: 0,
                          bottom: 20,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..rotateY(math.pi)
                              ..rotateZ(0.4), // Tilts the image slightly
                            child: CachedImageService.loadImage(
                              banner.product.imageUrl,
                              fit: BoxFit.cover,
                              height: 400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                // If brightness is not similar, use the original discount color
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      routeSlide(
                        page: ProductView(
                          product: banner.product,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 2),
                    width: MediaQuery.of(context).size.width - 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: backgroundColor,
                    ),
                    child: Stack(
                      children: [
                        // Left Section with Text
                        Positioned(
                          left: 20,
                          top: 20,
                          bottom: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "FLASH SALE",
                                style: TextStyle(
                                  color: flashSaleTextColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 30,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: discountColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  '${banner.product.discountPercentage.toStringAsFixed(0)}% OFF',
                                  style: TextStyle(
                                    color: discountColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Right Section with Image
                        Positioned(
                          right: 20,
                          top: 0,
                          bottom: 20,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..rotateY(math.pi)
                              ..rotateZ(0.4), // Tilts the image slightly
                            child: CachedImageService.loadImage(
                              banner.product.imageUrl,
                              fit: BoxFit.contain,
                              height: 300,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
        ),
        SizedBox(height: 10),
        SmoothPageIndicator(
          controller: _pageController,
          count: widget.promoBanners.length,
          effect: WormEffect(
            dotHeight: 8,
            dotWidth: 8,
            activeDotColor: Colors.black,
          ),
        ),
      ],
    );
  }
}
