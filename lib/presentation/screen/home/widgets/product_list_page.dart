import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/presentation/helpers/helpers.dart';
import 'package:fitsole_flutter/presentation/screen/home/widgets/home_widgets.dart';
import 'package:flutter/material.dart';

class ProductListPage extends StatelessWidget {
  final List<Product> product;
  final String title;

  const ProductListPage({
    super.key,
    required this.product,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(10, 30, 10, 0),
            height: MediaQuery.of(context).size.height * 0.12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Text(
                  "Fitsole".toUpperCase(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Expanded(
                      child: ProductListWidget(
                    title: title,
                    isLoading: false,
                    products: product,
                    hasReachedMax: false,
                    onLoadMore: () {},
                    isSeeAll: true,
                  )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
