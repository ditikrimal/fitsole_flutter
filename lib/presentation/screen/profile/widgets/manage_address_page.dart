import 'package:fitsole_flutter/domain/models/ShippingInformation.dart';
import 'package:fitsole_flutter/domain/services/address_services.dart';
import 'package:fitsole_flutter/domain/services/checkout_services.dart';
import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/profile_widgets.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';

class ManageAddressesPage extends StatefulWidget {
  @override
  _ManageAddressesPageState createState() => _ManageAddressesPageState();
}

class _ManageAddressesPageState extends State<ManageAddressesPage> {
  final _formKey = GlobalKey<FormState>(); // Added form key for validation
  final _fullNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _phoneNumberController = TextEditingController();

  bool _isAddingNewAddress = false;
  bool _isEditingAddress = false;
  int? _editingAddressId;
  List<ShippingInformation> _savedAddresses = [];
  List<dynamic> _provinces = [];
  List<dynamic> _districts = [];
  List<dynamic> _cities = [];

  String? _selectedProvince;
  String? _selectedDistrict;
  String? _selectedCity;

  final _checkoutServices = CheckoutServices();
  final _locationServices = LocationServices();

  @override
  void initState() {
    super.initState();
    _fetchShippingInfo();
    _fetchProvinces(); // Fetch provinces on initialization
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

  Future<void> _fetchCities(String districtId) async {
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
      });
    } catch (e) {
      print("Failed to fetch shipping info: $e");
    }
  }

  Future<void> _saveShippingInfo() async {
    if (!_formKey.currentState!.validate()) {
      return; // Form is not valid, do not proceed
    }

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
      _fetchShippingInfo();
      setState(() {
        _isAddingNewAddress = false;
        _isEditingAddress = false;
      });
    } catch (e) {
      print("Failed to save shipping info: $e");
    }
  }

  Future<void> _removeShippingInfo(int id) async {
    try {
      await _checkoutServices.removeShippingInfo(id);
      _fetchShippingInfo();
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
      _selectedProvince = null;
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
                                IconButton(
                                  icon: Icon(Icons.edit,
                                      color: ColorsFrave.primaryColorFitsole),
                                  onPressed: () =>
                                      _startEditingAddress(address),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () =>
                                      _showDeleteConfirmationDialog(
                                          address.id!),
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
        ElevatedButton(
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
          child: Text(
            'Add New Address',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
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
      child: Form(
        // Added Form widget for validation
        key: _formKey,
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a province';
                }
                return null;
              },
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a district';
                }
                return null;
              },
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a city';
                }
                return null;
              },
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
                  return 'Please enter your street address';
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Manage Addresses'),
        backgroundColor: ColorsFrave.backgroundColorFitsole,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: ListView(
          children: [
            _buildSectionTitle('Shipping Information'),
            _buildAddressManagementSection(),
            if (_isAddingNewAddress || _isEditingAddress)
              _buildShippingInformationForm(),
          ],
        ),
      ),
    );
  }
}
