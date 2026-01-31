part of 'home_widgets.dart';

class ProductListWidget extends StatefulWidget {
  final String title;
  final bool isLoading;
  final List<Product> products;
  final bool hasReachedMax;
  final bool isSearch;
  final VoidCallback onLoadMore;
  final bool isSeeAll;

  const ProductListWidget({
    Key? key,
    required this.title,
    this.isLoading = false,
    required this.products,
    this.hasReachedMax = false,
    this.isSearch = false,
    required this.onLoadMore,
    this.isSeeAll = false,
  }) : super(key: key);

  @override
  _ProductListWidgetState createState() => _ProductListWidgetState();
}

class _ProductListWidgetState extends State<ProductListWidget> {
  Map<String, Map<String, Color>> _colorsCache = {};
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    if (widget.products.isNotEmpty) {
      _loadBatchColorsAndImages();
    }
  }

  @override
  void didUpdateWidget(ProductListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-run color extraction if product list changes and is not empty
    if (widget.products.isNotEmpty && widget.products != oldWidget.products) {
      _loadBatchColorsAndImages();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        !widget.hasReachedMax) {
      widget.onLoadMore();
    }
  }

  Future<void> _loadBatchColorsAndImages() async {
    if (widget.products.isEmpty) {
      // Early return if no products
      return;
    }

    final colors = await _extractColorsForProducts(widget.products);
    setState(() {
      _colorsCache = colors;
    });
  }

  Future<Map<String, Map<String, Color>>> _extractColorsForProducts(
      List<Product> products) async {
    print("Extracting colors for ${products.length} products");
    final imageUrls = products.map((product) => product.imageUrl).toList();
    final extractedColors =
        await ColorExtractionService.batchExtractColors(imageUrls);
    return extractedColors;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!widget.isSearch) SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Text(
                widget.title.toUpperCase(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              if (!widget.isSearch)
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      routeFade(
                          page: ProductListPage(
                        product: widget.products,
                        title: widget.title,
                      )),
                    );
                  },
                  child: Text(
                    'See All',
                    style: TextStyle(
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.isLoading)
          _buildLoadingSkeleton()
        else
          Column(
            children: [
              ProductGrid(
                title: widget.title,
                products: widget.products,
                colorsCache: _colorsCache,
                hasReachedMax: widget.hasReachedMax,
                onLoadMore: () {
                  widget.onLoadMore();
                },
                isSeeAll: widget.isSeeAll,
              ),
              SizedBox(height: 15),
              if (widget.hasReachedMax)
                Text(
                  'No more products to show',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return StaggeredGridView.countBuilder(
      controller: _scrollController,
      crossAxisCount: 2,
      itemCount: 6,
      itemBuilder: (BuildContext context, int index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
          ),
          margin: EdgeInsets.only(bottom: 15),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey[300],
                  ),
                ),
                SizedBox(height: 5),
                Container(
                  height: 20,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
                SizedBox(height: 5),
                Container(
                  height: 20,
                  width: 100,
                  color: Colors.grey[300],
                ),
              ],
            ),
          ),
        ),
      ),
      staggeredTileBuilder: (int index) => StaggeredTile.fit(1),
      mainAxisSpacing: 15.0,
      crossAxisSpacing: 15.0,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
    );
  }
}
