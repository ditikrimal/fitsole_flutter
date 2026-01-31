part of 'home_widgets.dart';

class ProductGrid extends StatelessWidget {
  final String title;
  final List<Product> products;
  final Map<String, Map<String, Color>> colorsCache;
  final bool hasReachedMax;
  final VoidCallback onLoadMore;
  final bool isSeeAll;

  const ProductGrid({
    Key? key,
    required this.title,
    required this.products,
    required this.colorsCache,
    required this.hasReachedMax,
    required this.onLoadMore,
    this.isSeeAll = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StaggeredGridView.countBuilder(
          crossAxisCount: title == "LATEST ARRIVALS" && !isSeeAll ? 1 : 2,
          itemCount: (title == "LATEST ARRIVALS" && !isSeeAll ||
                  title == "MOST POPULAR" && !isSeeAll)
              ? 4
              : products.length,
          itemBuilder: (BuildContext context, int index) {
            final product = products[index];
            final colors = colorsCache[product.imageUrl] ??
                {
                  'dominant': Colors.grey.shade300,
                  'secondary': Colors.blue.shade300,
                };
            return ProductCard(
              product: product,
              title: title,
              backgroundColor: colors['dominant']!,
              isSeeAll: isSeeAll,
            );
          },
          staggeredTileBuilder: (int index) => StaggeredTile.fit(1),
          mainAxisSpacing: 15.0,
          crossAxisSpacing: 15.0,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
        ),
      ],
    );
  }
}
