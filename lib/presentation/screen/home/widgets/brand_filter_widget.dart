part of 'home_widgets.dart';

class BrandFilterWidget extends StatefulWidget {
  final List<Brand> brands;
  final bool isLoading;
  final ValueChanged<Set<Brand>>? onSelectedBrandsChanged;
  final void Function(Brand)? onBrandSelected; // New callback for navigation

  const BrandFilterWidget({
    Key? key,
    required this.brands,
    this.isLoading = false,
    this.onSelectedBrandsChanged,
    this.onBrandSelected, // Add the callback here
  }) : super(key: key);

  @override
  State<BrandFilterWidget> createState() => _BrandFilterWidgetState();
}

class _BrandFilterWidgetState extends State<BrandFilterWidget> {
  final Set<Brand> _selectedBrands = {};

  void _onBrandTap(Brand brand) {
    setState(() {
      if (_selectedBrands.contains(brand)) {
        _selectedBrands.remove(brand);
      } else {
        _selectedBrands.add(brand);
      }
    });

    // Notify the parent widget about the change in selected brands
    if (widget.onSelectedBrandsChanged != null) {
      widget.onSelectedBrandsChanged!(_selectedBrands);
    }

    // Navigate to the brand-specific page
    if (widget.onBrandSelected != null) {
      widget.onBrandSelected!(brand); // Call the navigation function
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.only(top: 10),
      width: double.infinity,
      child: widget.isLoading ? _buildLoadingSkeleton() : _buildContent(),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 6,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            height: 35,
            width: 100,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: widget.brands.length,
      itemBuilder: (context, index) {
        final brand = widget.brands[index];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FilterChip(
            selectedColor: ColorsFrave.primaryColorFitsole,
            showCheckmark: false,
            backgroundColor: ColorsFrave.popColorFitsole,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: Colors.transparent,
              ),
            ),
            label: Text(
              brand.brand,
              style: TextStyle(
                color: ColorsFrave.primaryColorFitsole,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            avatar: Image.asset(
              "assets/${brand.brand}.png",
              width: 30,
              height: 30,
              color: Colors.black,
            ),
            onSelected: (_) => _onBrandTap(brand),
          ),
        );
      },
    );
  }
}
