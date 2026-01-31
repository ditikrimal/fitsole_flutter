import 'package:fitsole_flutter/domain/blocs/checkout/checkout_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_event.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_state.dart';
import 'package:fitsole_flutter/domain/models/CartItem.dart';
import 'package:fitsole_flutter/domain/services/address_services.dart';
import 'package:fitsole_flutter/domain/services/checkout_services.dart';
import 'package:fitsole_flutter/domain/services/esewa_services.dart';
import 'package:fitsole_flutter/domain/services/user_services.dart';
import 'package:fitsole_flutter/presentation/screen/checkout/order_placed_page.dart';
import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:flutter/material.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:fitsole_flutter/domain/models/ShippingInformation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  _CheckoutPageState createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _phoneNumberController = TextEditingController();

  bool _saveAddress = false;
  bool _isAddingNewAddress = false;
  bool _isEditingAddress = false;
  String _selectedPaymentMethod = 'Credit Card';
  int? _selectedAddressId;
  int? _editingAddressId;
  List<ShippingInformation> _savedAddresses = [];
  List<dynamic> _provinces = [];
  List<dynamic> _districts = [];
  List<dynamic> _cities = [];

  String? _selectedProvince;
  String? _selectedDistrict;
  String? _selectedCity;

  final _checkoutServices = CheckoutServices();
  final _locationServices = LocationServices(); // Initialize location service

  List<CartItem> _cartItems = [];
  double _subtotal = 0.0;
  double _shippingCost = 10.0;
  double _total = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchShippingInfo();
    _fetchCartItems();
    _fetchProvinces(); // Fetch provinces on initialization
  }

  void _handlePlaceOrder() async {
    setState(() {
      _isProcessing = true;
    });

    // For Cash on Delivery, navigate and save the order directly
    if (_selectedPaymentMethod == 'Cash on Delivery') {
      // Dispatch the event to handle COD orders
      BlocProvider.of<CheckoutBloc>(context).add(PlaceOrderEvent(
        addressId: _selectedAddressId!,
        paymentMethod: _selectedPaymentMethod,
        cartItems: _cartItems,
        totalAmount: _total,
      ));
    } else if (_selectedPaymentMethod == 'Esewa') {
      // Handle Esewa payment and navigate upon success
      Esewa esewa = Esewa();
      esewa.pay(
        context,
        _cartItems[0].product.id.toString(),
        _cartItems[0].product.name,
        _total.toString(),
        _cartItems,
        _total,
        _selectedAddressId!,
        _selectedPaymentMethod,
      );
    }

    setState(() {
      _isProcessing = false;
    });
  }

  Color _colorFromHex(String hexColor) {
    final hexCode = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  Future<void> _fetchProvinces() async {
    try {
      List<dynamic> provinces = await _locationServices.fetchProvinces();
      setState(() {
        _provinces = provinces;
      });
    } catch (e) {
      print("Failed to fetch provinces: $e");
    }
  }

  Future<void> _fetchCities(String districtId) async {
    print("Fetching cities for district ID: $districtId");
    try {
      List<dynamic> cities = await _locationServices.fetchCities(districtId);
      setState(() {
        _cities = cities;
      });
    } catch (e) {
      print("Failed to fetch cities: $e");
    }
  }

  Future<void> _fetchShippingInfo() async {
    final userId = GlobalUser().user?.id;
    if (userId == null) {
      print("Error: User ID is null.");
      return;
    }

    try {
      List<ShippingInformation> info =
          await _checkoutServices.getShippingInfo(userId);
      setState(() {
        _savedAddresses = info;
        if (_savedAddresses.isNotEmpty) {
          _selectedAddressId = _savedAddresses.first.id;
        }
      });
    } catch (e) {
      print("Failed to fetch shipping info: $e");
    }
  }

  Future<void> _fetchCartItems() async {
    try {
      List<CartItem> items = await userServices.fetchCartItems();
      setState(() {
        _cartItems = items;
        _calculateTotals();
      });
    } catch (e) {
      print("Failed to fetch cart items: $e");
    }
  }

  void _calculateTotals() {
    _subtotal = _cartItems.fold(
        0, (sum, item) => sum + (item.product.price * item.quantity));
    _total = _subtotal + _shippingCost;
  }

  bool _isPlaceOrderButtonEnabled() {
    // Button is enabled if an address is selected and payment method is "Cash on Delivery"
    return _selectedAddressId != null;
  }

  Future<void> _saveShippingInfo() async {
    final userId = GlobalUser().user!.id;
    ShippingInformation info = ShippingInformation(
      id: _isEditingAddress ? _editingAddressId : null,
      userId: userId,
      fullName: _fullNameController.text,
      address: _addressController.text,
      cityId: int.parse(_selectedCity!),
      postalCode: _postalCodeController.text,
      phoneNumber: _phoneNumberController.text,
      provinceId: int.parse(_selectedProvince!),
      districtId: int.parse(_selectedDistrict!),
      cityName: '',
      districtName: '',
      provinceName: '',
    );

    try {
      await _checkoutServices.saveShippingInfo(info);
      await _fetchShippingInfo(); // Refresh after saving
      setState(() {
        _isAddingNewAddress = false;
        _isEditingAddress = false;
      });
    } catch (e) {
      print("Failed to save shipping info: $e");
    }
  }

  Future<void> _fetchDistricts(String provinceId) async {
    try {
      List<dynamic> districts =
          await _locationServices.fetchDistricts(provinceId);
      setState(() {
        _districts = districts;
        _cities = []; // Clear cities when province changes
        _selectedCity = null;
      });
    } catch (e) {
      print("Failed to fetch districts: $e");
    }
  }

  Future<void> _removeShippingInfo(int id) async {
    try {
      await _checkoutServices.removeShippingInfo(id);
      await _fetchShippingInfo(); // Refresh after removing
    } catch (e) {
      print("Failed to remove shipping info: $e");
    }
  }

  Future<void> _showDeleteConfirmationDialog(int addressId) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: ColorsFrave.backgroundColorFitsole,
          title: Text(
            'Confirm Deletion',
            style: TextStyle(
              color: ColorsFrave.primaryColorFitsole,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete this shipping address?',
            style: TextStyle(color: Colors.grey[700]),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                backgroundColor: Colors.grey[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: ColorsFrave.primaryColorFitsole,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _removeShippingInfo(addressId);
              },
            ),
          ],
        );
      },
    );
  }

  void _startEditingAddress(ShippingInformation address) {
    setState(() {
      _isEditingAddress = true;
      _isAddingNewAddress = false;
      _editingAddressId = address.id;
      _fullNameController.text = address.fullName;
      _addressController.text = address.address;
      _selectedProvince = null; // Reset selections for address editing
      _selectedDistrict = null;
      _selectedCity = null;
      _postalCodeController.text = address.postalCode;
      _phoneNumberController.text = address.phoneNumber;
    });
  }

  void _resetAddressForm() {
    _fullNameController.clear();
    _addressController.clear();
    _postalCodeController.clear();
    _phoneNumberController.clear();
    _selectedProvince = null;
    _selectedDistrict = null;
    _selectedCity = null;
    _saveAddress = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckoutBloc, CheckoutState>(
      listener: (context, state) {
        if (state is CheckoutLoading) {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => LoadingPage()));
        } else if (state is CheckoutSuccess) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => OrderPlacedPage(
                cartItems: _cartItems,
                totalAmount: _total,
              ),
            ),
            (route) => false,
          );
        } else if (state is CheckoutFailure) {
          // Show an error snackbar or dialog
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.error),
            backgroundColor: Colors.red,
          ));
        }
      },
      child: Scaffold(
        backgroundColor: ColorsFrave.backgroundColorFitsole,
        appBar: AppBar(
          foregroundColor: ColorsFrave.primaryColorFitsole,
          shadowColor: Colors.grey[200],
          surfaceTintColor: Colors.grey[200],
          backgroundColor: ColorsFrave.backgroundColorFitsole,
          elevation: 0,
          title: Text(
            'Checkout'.toUpperCase(),
            style: TextStyle(
              color: ColorsFrave.primaryColorFitsole,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios,
                color: ColorsFrave.primaryColorFitsole),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: ListView(
                children: [
                  _buildSectionTitle('Shipping Information'),
                  _buildAddressManagementSection(),
                  if (_isAddingNewAddress || _isEditingAddress)
                    _buildShippingInformationForm(),
                  SizedBox(height: 20),
                  _buildSectionTitle('Payment Method'),
                  _buildPaymentMethodSection(),
                  SizedBox(height: 20),
                  _buildSectionTitle('Order Summary'),
                  _buildOrderSummarySection(),
                  SizedBox(height: 80),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: _buildCheckoutButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: ColorsFrave.primaryColorFitsole,
      ),
    );
  }

  Widget _buildAddressManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        _savedAddresses.isEmpty
            ? Center(
                child: Text(
                  'No saved addresses. Add a new address.',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _savedAddresses.length,
                itemBuilder: (context, index) {
                  final address = _savedAddresses[index];

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                    padding: EdgeInsets.fromLTRB(15, 10, 15, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                address.fullName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: ColorsFrave.primaryColorFitsole,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<int>(
                                  value: address.id!,
                                  groupValue: _selectedAddressId,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedAddressId = value;
                                      _isAddingNewAddress = false;
                                      _isEditingAddress = false;
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.edit,
                                      color: ColorsFrave.primaryColorFitsole),
                                  onPressed: () =>
                                      _startEditingAddress(address),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          address.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          '${address.provinceName}, ${address.districtName}, ${address.cityName}, ${address.postalCode}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.phone,
                                size: 16, color: Colors.grey[700]),
                            SizedBox(width: 5),
                            Text(
                              address.phoneNumber,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
        SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isAddingNewAddress = true;
                  _isEditingAddress = false;
                  _resetAddressForm();
                });
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                backgroundColor: ColorsFrave.primaryColorFitsole,
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                shadowColor: Colors.grey[300],
                elevation: 3,
              ),
              icon: Icon(Icons.add, color: Colors.white),
              label: Text(
                'Add New Address',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            if (_selectedAddressId != null)
              ElevatedButton.icon(
                onPressed: () {
                  if (_selectedAddressId != null) {
                    _showDeleteConfirmationDialog(_selectedAddressId!);
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.red[400],
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  shadowColor: Colors.grey[300],
                  elevation: 3,
                ),
                icon: Icon(Icons.cancel, color: Colors.white),
                label: Text(
                  'Delete',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildShippingInformationForm() {
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          TextFormField(
            controller: _fullNameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your full name';
              }
              return null;
            },
          ),
          SizedBox(height: 15),
          DropdownButtonFormField<String>(
            hint: Text('Select Province'),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            value: _selectedProvince,
            items: _provinces.map((province) {
              return DropdownMenuItem<String>(
                value: province['province_id'].toString(),
                child: Text(province['province_name']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedProvince = value;
                _selectedDistrict = null;
                _selectedCity = null;
                _fetchDistricts(value!);
              });
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 15),
          DropdownButtonFormField<String>(
            hint: Text('Select District'),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            value: _selectedDistrict,
            items: _districts.map((district) {
              return DropdownMenuItem<String>(
                value: district['district_id'].toString(),
                child: Text(district['district_name']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedDistrict = value;
                _selectedCity = null;
                _fetchCities(value!);
              });
            },
            decoration: InputDecoration(
              focusColor: Colors.black,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 15),
          DropdownButtonFormField<String>(
            hint: Text('Select City'),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            value: _selectedCity,
            items: _cities.map((city) {
              return DropdownMenuItem<String>(
                value: city['city_id'].toString(),
                child: Text(city['city_name']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCity = value;
              });
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: _addressController,
            decoration: InputDecoration(
              labelText: 'Street Address and Ward No.',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your address';
              }
              return null;
            },
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: _postalCodeController,
            decoration: InputDecoration(
              labelText: 'Postal Code',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your postal code';
              }
              return null;
            },
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: _phoneNumberController,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your phone number';
              }
              return null;
            },
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: _saveShippingInfo,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: ColorsFrave.primaryColorFitsole,
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                ),
                child: Text(
                  _isEditingAddress ? 'Update Address' : 'Add Address',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isAddingNewAddress = false;
                    _isEditingAddress = false;
                    _resetAddressForm();
                  });
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.red[400],
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Container(
      margin: EdgeInsets.only(top: 10, left: 3, right: 3),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text('Esewa'),
            leading: Radio(
              value: 'Esewa',
              activeColor: ColorsFrave.primaryColorFitsole,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) {
                setState(() {
                  _selectedPaymentMethod = value.toString();
                });
              },
            ),
          ),
          ListTile(
            title: Text('Cash on Delivery'),
            leading: Radio(
              value: 'Cash on Delivery',
              activeColor: ColorsFrave.primaryColorFitsole,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) {
                setState(() {
                  _selectedPaymentMethod = value.toString();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummarySection() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 15, horizontal: 5),
      child: Column(
        children: [
          ..._cartItems.map((item) => _buildProductDetail(item)).toList(),
          SizedBox(height: 15),
          Container(
            padding: EdgeInsets.symmetric(vertical: 18, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                    'Subtotal', "\$${_subtotal.toStringAsFixed(2)}"),
                SizedBox(height: 4),
                Divider(color: Colors.grey[300], thickness: 2),
                SizedBox(height: 4),
                _buildSummaryRow(
                    'Shipping', "\$${_shippingCost.toStringAsFixed(2)}"),
                SizedBox(height: 4),
                Divider(color: Colors.grey[300], thickness: 2),
                SizedBox(height: 4),
                _buildSummaryRow('Total', "\$${_total.toStringAsFixed(2)}"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetail(CartItem item) {
    double totalPrice = item.product.price * item.quantity;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 5),
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Row(
            children: [
              Image.network(
                item.product.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave.primaryColorFitsole,
                    ),
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Row(
                        children: [
                          Text(
                            '\$${item.product.price.toStringAsFixed(2)} x ',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${item.quantity}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 10),
                      Row(
                        children: [
                          Text(
                            'Size: ',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            item.selectedSize,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 10),
                      Row(
                        children: [
                          Text(
                            'Color: ',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(width: 2),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _colorFromHex(item.selectedColor),
                              shape: BoxShape.circle,
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave.primaryColorFitsole,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

// Refined _buildCheckoutButton with loading state
  bool _isProcessing = false; // Add a new state variable for processing
  Widget _buildCheckoutButton() {
    return ElevatedButton(
      onPressed: _isPlaceOrderButtonEnabled() && !_isProcessing
          ? _handlePlaceOrder
          : null,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        backgroundColor: _isPlaceOrderButtonEnabled() && !_isProcessing
            ? ColorsFrave.primaryColorFitsole
            : Colors.grey,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_isProcessing)
            CircularProgressIndicator(color: Colors.white)
          else
            Icon(Icons.check_circle, color: Colors.white),
          SizedBox(width: 10),
          Text(
            'Place Order',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
