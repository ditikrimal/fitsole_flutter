import 'package:fitsole_flutter/adminAccess/screen/pages/manage_products.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminProducts/adminProducts_bloc.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';

class ProductManagementFormPage extends StatefulWidget {
  final Product? product;
  final List<String> availableColors;
  final List<String> availableSizes;

  ProductManagementFormPage({
    this.product,
    required this.availableColors,
    required this.availableSizes,
  });

  @override
  _ProductManagementFormPageState createState() =>
      _ProductManagementFormPageState();
}

class _ProductManagementFormPageState extends State<ProductManagementFormPage> {
  final _formKey = GlobalKey<FormState>();
  List<String> _selectedColors = [];
  List<String> _selectedSizes = [];
  TextEditingController _nameController = TextEditingController();
  TextEditingController _descriptionController = TextEditingController();
  TextEditingController _priceController = TextEditingController();
  TextEditingController _discountController = TextEditingController();
  TextEditingController _brandController = TextEditingController();
  TextEditingController _categoryController = TextEditingController();
  TextEditingController _imageUrlController = TextEditingController();
  TextEditingController _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toString();
      _discountController.text = widget.product!.discountPercentage.toString();
      _brandController.text = widget.product!.brand;
      _categoryController.text = widget.product!.category;
      _imageUrlController.text = widget.product!.imageUrl;
      _quantityController.text = widget.product!.quantity.toString();
      _selectedColors = widget.product!.colors;
      _selectedSizes = widget.product!.sizes;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          widget.product == null ? 'Add Product' : 'Edit Product',
          style: TextStyle(
              color: Colors.black, fontSize: 22, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildTextField(_nameController, 'Product Name'),
                _buildTextField(_descriptionController, 'Product Description'),
                _buildTextField(_priceController, 'Price',
                    keyboardType: TextInputType.number),
                _buildTextField(_discountController, 'Discount Percentage',
                    keyboardType: TextInputType.number),
                _buildTextField(_brandController, 'Brand'),
                _buildTextField(_categoryController, 'Category'),
                _buildTextField(_imageUrlController, 'Image URL'),
                _buildTextField(_quantityController, 'Quantity',
                    keyboardType: TextInputType.number),
                SizedBox(height: 20),
                _buildColorSelection(),
                SizedBox(height: 20),
                _buildSizeSelection(),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding:
                            EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                      ),
                      icon: Icon(Icons.save, color: Colors.white),
                      label: Text(
                        widget.product == null
                            ? 'Add Product'
                            : 'Update Product',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _onSavePressed,
                    ),
                    SizedBox(width: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding:
                            EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                      ),
                      icon: Icon(Icons.cancel, color: Colors.white),
                      label: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          fillColor: Colors.grey[100],
          filled: true,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildColorSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Colors', style: TextStyle(fontSize: 16)),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.availableColors.map((colorHex) {
              final isSelected = _selectedColors.contains(colorHex);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedColors.remove(colorHex);
                    } else {
                      _selectedColors.add(colorHex);
                    }
                  });
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      margin: EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Color(
                            int.parse(colorHex.substring(1), radix: 16) +
                                0xFF000000),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    if (isSelected) Icon(Icons.check, color: Colors.white),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSizeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Sizes', style: TextStyle(fontSize: 16)),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.availableSizes.map((size) {
              final isSelected = _selectedSizes.contains(size);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedSizes.remove(size);
                    } else {
                      _selectedSizes.add(size);
                    }
                  });
                },
                child: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  margin: EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.black : Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    size,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _onSavePressed() {
    if (_formKey.currentState!.validate()) {
      final newProduct = Product(
        id: widget.product?.id ?? 0,
        name: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        discountPercentage: double.tryParse(_discountController.text) ?? 0,
        imageUrl: _imageUrlController.text,
        category: _categoryController.text,
        brand: _brandController.text,
        createdAt: DateTime.now(),
        quantity: int.parse(_quantityController.text),
        quantitySold: 0,
        colors: _selectedColors,
        sizes: _selectedSizes,
        averageRating: 0,
        numberOfRatings: 0,
        reviews: [],
      );

      if (widget.product == null) {
        BlocProvider.of<AdminProductsBloc>(context)
            .add(AddProductEvent(newProduct));
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => ManageAdminProductsPage(),
        ));

        _showSuccessDialog(context, 'Product added successfully', newProduct);
      } else {
        BlocProvider.of<AdminProductsBloc>(context)
            .add(UpdateProductEvent(newProduct));
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (context) => ManageAdminProductsPage(),
        ));

        _showSuccessDialog(context, 'Product updated successfully', newProduct);
      }
    }
  }

  void _showSuccessDialog(
      BuildContext context, String message, Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 10,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 60,
                ),
                SizedBox(height: 20),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),
                Divider(),
                SizedBox(height: 10),
                if (product.imageUrl.isNotEmpty)
                  Image.network(
                    product.imageUrl,
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                SizedBox(height: 10),
                _buildProductDetailsRow('Product Name:', product.name),
                SizedBox(height: 10),
                _buildProductDetailsRow('Category:', product.category),
                SizedBox(height: 10),
                _buildProductDetailsRow(
                  'Price:',
                  '\$${product.price.toStringAsFixed(2)}',
                ),
                SizedBox(height: 10),
                if (product.discountPercentage > 0)
                  _buildProductDetailsRow(
                    'Discount:',
                    '${product.discountPercentage.toString()}%',
                  ),
                SizedBox(height: 10),
                Divider(),
                SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductDetailsRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
