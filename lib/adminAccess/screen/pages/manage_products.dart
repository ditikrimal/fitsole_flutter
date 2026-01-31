import 'package:fitsole_flutter/adminAccess/screen/adminHome.dart';
import 'package:fitsole_flutter/adminAccess/screen/pages/productsmanagement_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminProducts/adminProducts_bloc.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';

class ManageAdminProductsPage extends StatefulWidget {
  @override
  _ManageAdminProductsPageState createState() =>
      _ManageAdminProductsPageState();
}

class _ManageAdminProductsPageState extends State<ManageAdminProductsPage> {
  List<String> _availableColors = [];
  List<String> _availableSizes = [];
  String _searchQuery = '';
  bool _onSaleFilter = false;
  bool _outOfStockFilter = false;
  bool _priceAscending = true;

  @override
  void initState() {
    super.initState();
    // Fetch all products when the page is opened
    BlocProvider.of<AdminProductsBloc>(context).add(FetchAdminProductsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        onPressed: () {
          _navigateToFormPage(context);
        },
        child: Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: _buildSearchBar(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _buildFilters(),
          ),
          Expanded(
            child: BlocBuilder<AdminProductsBloc, AdminProductState>(
              builder: (context, state) {
                if (state is AdminProductLoading) {
                  return Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  );
                } else if (state is AdminProductsLoaded) {
                  _extractColorsAndSizes(state.products);
                  final filteredProducts = _filterProducts(state.products);
                  return _buildProductList(filteredProducts);
                } else if (state is AdminProductError) {
                  return _buildErrorState(state.message);
                }
                return Container();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: TextEditingController(text: _searchQuery),
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search Products...',
        prefixIcon: Icon(Icons.search, color: Colors.black),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.clear, color: Colors.black),
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                  });
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: Colors.grey[300],
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: FilterChip(
                selectedColor: Colors.grey[700],
                backgroundColor: Colors.white,
                label: Text(
                  'On Sale',
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
                selected: _onSaleFilter,
                onSelected: (isSelected) {
                  setState(() {
                    _onSaleFilter = isSelected;
                  });
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: FilterChip(
                selectedColor: Colors.grey[700],
                backgroundColor: Colors.white,
                label: Text(
                  'Out of Stock',
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
                selected: _outOfStockFilter,
                onSelected: (isSelected) {
                  setState(() {
                    _outOfStockFilter = isSelected;
                  });
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ChoiceChip(
                selectedColor: Colors.grey[700],
                backgroundColor: Colors.white,
                label: Text(
                  'Price Ascending',
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
                selected: _priceAscending,
                onSelected: (isSelected) {
                  setState(() {
                    _priceAscending = true;
                  });
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ChoiceChip(
                selectedColor: Colors.grey[700],
                backgroundColor: Colors.white,
                label: Text(
                  'Price Descending',
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
                selected: !_priceAscending,
                onSelected: (isSelected) {
                  setState(() {
                    _priceAscending = false;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Extract unique colors and sizes from products
  void _extractColorsAndSizes(List<Product> products) {
    final colorsSet = <String>{};
    final sizesSet = <String>{};

    for (var product in products) {
      colorsSet.addAll(product.colors);
      sizesSet.addAll(product.sizes);
    }

    _availableColors = colorsSet.toList();
    _availableSizes = sizesSet.toList();
  }

  // Filter products based on search query and selected filters
  List<Product> _filterProducts(List<Product> products) {
    var filteredProducts = products;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filteredProducts = filteredProducts
          .where((product) =>
              product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              product.category
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Apply "On Sale" filter
    if (_onSaleFilter) {
      filteredProducts = filteredProducts
          .where((product) => product.discountPercentage > 0)
          .toList();
    }

    // Apply "Out of Stock" filter
    if (_outOfStockFilter) {
      filteredProducts =
          filteredProducts.where((product) => product.quantity <= 0).toList();
    }

    // Apply price sorting
    filteredProducts.sort((a, b) => _priceAscending
        ? a.price.compareTo(b.price)
        : b.price.compareTo(a.price));

    return filteredProducts;
  }

  // Navigate to OrderManagementFormPage and pass colors and sizes
  void _navigateToFormPage(BuildContext context, {Product? product}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductManagementFormPage(
          product: product,
          availableColors: _availableColors,
          availableSizes: _availableSizes,
        ),
      ),
    );
  }

  Widget _buildProductList(List<Product> products) {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return _buildProductCard(product);
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          child: Card(
            color: Colors.white,
            elevation: 8,
            shadowColor: Colors.grey.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'ID: ${product.id}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildProductImage(product.imageUrl),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Category: ${product.category}',
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[600]),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Brand: ${product.brand}',
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[600]),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'In Stock: ${product.quantity}',
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[600]),
                            ),
                            SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                  ),
                                ),
                                SizedBox(width: 26),
                                if (product.discountPercentage > 0)
                                  Text(
                                    '${product.discountPercentage}% OFF',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red[700],
                                        fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 20, thickness: 1),
                  _buildActionButtons(product),
                ],
              ),
            ),
          ),
        ),
        if (product.quantity <= 0) // Condition for out-of-stock
          Positioned(
            top: 35,
            right: 0,
            child: Transform.rotate(
              angle: 0.785398, // 45 degrees rotation in radians
              child: Container(
                width: 100,
                color: Colors.red[600],
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Center(
                    child: Text(
                      'Out of Stock',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons(Product product) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.color_lens, color: Colors.grey[600], size: 20),
                SizedBox(width: 6),
                Wrap(
                  spacing: 4.0, // Smaller spacing between chips
                  children: product.colors.map((colorHex) {
                    return Container(
                      width: 20, // Adjust the width to make the chip smaller
                      height: 20, // Adjust the height to make the chip smaller
                      decoration: BoxDecoration(
                        color: Color(
                            int.parse(colorHex.substring(1), radix: 16) +
                                0xFF000000), // Convert hex to color
                        shape:
                            BoxShape.circle, // Circle shape for a modern look
                        border: Border.all(color: Colors.grey[400]!, width: 1),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.straighten, color: Colors.grey[600], size: 20),
                SizedBox(width: 6),
                Text(
                  product.sizes.join(', '),
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        Spacer(),
        FloatingActionButton.small(
          heroTag: 'edit-${product.id}',
          backgroundColor: Colors.blue[600],
          onPressed: () {
            _navigateToFormPage(context, product: product);
          },
          child: Icon(Icons.edit, color: Colors.white),
        ),
        SizedBox(width: 12),
        FloatingActionButton.small(
          heroTag: 'delete-${product.id}',
          backgroundColor: Colors.red[600],
          onPressed: () {
            _confirmDelete(context, product.id);
          },
          child: Icon(Icons.delete, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Text(
        'Error: $message',
        style: TextStyle(fontSize: 18, color: Colors.red),
      ),
    );
  }

  Widget _buildProductImage(String? imageUrl) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[300],
      ),
      child: imageUrl != null && imageUrl.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            )
          : Icon(Icons.image_not_supported, color: Colors.grey[600], size: 30),
    );
  }

  void _confirmDelete(BuildContext context, int productId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Delete Product', style: TextStyle(color: Colors.black)),
          content: Text('Are you sure you want to delete this product?',
              style: TextStyle(color: Colors.black)),
          actions: [
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: Text('Delete', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                BlocProvider.of<AdminProductsBloc>(context)
                    .add(DeleteProductEvent(productId));
                Navigator.of(context).pop();
                _showSuccessDialog(context, 'Product deleted successfully');
              },
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success', style: TextStyle(color: Colors.black)),
          content: Text(message, style: TextStyle(color: Colors.black87)),
          actions: [
            ElevatedButton(
              child: Text('OK', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
