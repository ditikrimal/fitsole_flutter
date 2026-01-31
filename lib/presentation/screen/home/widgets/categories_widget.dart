part of 'home_widgets.dart';

class CategoriesWidget extends StatefulWidget {
  const CategoriesWidget({
    Key? key,
    required this.categories,
    required this.isLoading,
  }) : super(key: key);

  final List<ShoeCategory> categories;
  final bool isLoading;

  @override
  _CategoriesWidgetState createState() => _CategoriesWidgetState();
}

class _CategoriesWidgetState extends State<CategoriesWidget> {
  late PageController _pageController;
  double _currentPage = 0;
  Map<String, Map<String, Color>> _colorsCache = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
        viewportFraction: 0.6, initialPage: widget.categories.length * 100)
      ..addListener(() {
        setState(() {
          _currentPage = _pageController.page! % widget.categories.length;
        });
      });
    _loadBatchColorsAndImages();
  }

  Future<void> _loadBatchColorsAndImages() async {
    final colors = await _extractColorsForCategories(widget.categories);
    setState(() {
      _colorsCache = colors;
    });
  }

  Future<Map<String, Map<String, Color>>> _extractColorsForCategories(
      List<ShoeCategory> categories) async {
    final imageUrls = categories
        .map((category) => category.imageUrl)
        .whereType<String>()
        .toList();

    final extractedColors =
        await ColorExtractionService.batchExtractColors(imageUrls);
    return extractedColors;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        SizedBox(height: 30),
        widget.isLoading
            ? _buildSkeletonLoader()
            : widget.categories.isEmpty
                ? const Center(child: Text('No categories available'))
                : _build3DCarousel(),
        SizedBox(
          height: 10,
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Categories'.toUpperCase(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          GestureDetector(
            onTap: () {
              // Add navigation to see all categories page
            },
            child: Text(
              'See All',
              style: TextStyle(
                fontSize: 16,
                color: ColorsFrave.primaryColorFitsole,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Container(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _build3DCarousel() {
    return SizedBox(
      height: 250,
      child: PageView.builder(
        controller: _pageController,
        itemBuilder: (context, index) {
          final actualIndex = index % widget.categories.length;
          final double rotation = (_currentPage - actualIndex).abs();
          final double scale = 1 - (rotation * 0.2);

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspective
              ..rotateY(rotation * 0.6) // Y-axis rotation
              ..scale(scale),
            alignment: Alignment.center,
            child: Opacity(
              opacity: (1 - rotation * 0.5).clamp(0.0, 1.0), // Adjust opacity
              child: _buildCategoryCard(widget.categories[actualIndex]),
            ),
          );
        },
        onPageChanged: (index) {
          // No need to jump pages here; just let it scroll naturally
        },
      ),
    );
  }

  Widget _buildCategoryCard(ShoeCategory category) {
    // Use the extracted color from the cached colors, or fallback to a default color
    final dominantColor = _colorsCache[category.imageUrl]?['dominant'] ??
        ColorsFrave.primaryColorFitsole.withOpacity(0.3);

    String? imageUrl = category.imageUrl ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) {
          return CategoryProducts(
            listType: "category",
            selectedCategory: category.shoecategory ?? '',
          );
        }));
      },
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Container(
          width: 200, // Adjust card width
          height: 250,
          decoration: BoxDecoration(
            color: dominantColor, // Apply the dominant color
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Shoe Image
              Positioned(
                left: 32,
                top: 0,
                child: Transform.rotate(
                  angle: 1, // Slight rotation for the vertical shoe position
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 200, // Adjust the image width
                    height: 200,
                    fit: BoxFit.contain,
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  ),
                ),
              ),
              // Semi-transparent overlay between image and text
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black
                        .withOpacity(0.3), // Adjust opacity for overlay
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              // Category Name
              Positioned(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  margin: EdgeInsets.only(
                    left: 1,
                    right: 1,
                  ),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                  ),
                  child: Text(
                    category.shoecategory!.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave
                          .primaryColorFitsole, // Use the secondary color for text
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
