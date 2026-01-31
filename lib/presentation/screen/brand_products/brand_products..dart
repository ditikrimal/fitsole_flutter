import 'package:fitsole_flutter/presentation/screen/home/home.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/product/ProductBloc.dart';
import 'package:fitsole_flutter/domain/models/brand.dart';
import 'package:fitsole_flutter/presentation/screen/home/widgets/home_widgets.dart';

class BrandProducts extends StatelessWidget {
  final Brand brand;
  final String listType;

  const BrandProducts({
    Key? key,
    required this.brand,
    required this.listType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Trigger the FilterByBrandsEvent when the page is built
    context.read<ProductBloc>().add(FilterByBrandsEvent(brand.brand));

    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 30, 10, 0),
            height: MediaQuery.of(context).size.height * 0.12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Text(
                  "Fitsole".toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                  color: Colors.transparent,
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ListView(
                children: [
                  Text(
                    "Products by " + brand.brand.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  BlocBuilder<ProductBloc, ProductState>(
                    builder: (context, state) {
                      if (state is ProductsLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is ProductDataLoaded) {
                        if (listType == 'all') {
                          return ProductListWidget(
                            title: '', // You can set a title if needed
                            isLoading: false,
                            products: state.allProducts, // Display all products
                            hasReachedMax: state.allProductsHasReachedMax,
                            isSearch: false,
                            onLoadMore: () {},
                          );
                        } else if (listType == 'brands') {
                          return ProductListWidget(
                            title: '', // You can set a title if needed
                            isLoading: false,
                            products: state
                                .filteredProducts, // Display filtered products
                            hasReachedMax: state.filteredProductsHasReachedMax,
                            isSearch: true,
                            onLoadMore: () {},
                          );
                        } else if (listType == 'popular') {
                          return ProductListWidget(
                            title: '', // You can set a title if needed
                            isLoading: false,
                            products: state
                                .popularProducts, // Display searched products
                            hasReachedMax: state.popularProductsHasReachedMax,
                            isSearch: true,
                            onLoadMore: () {},
                          );
                        }
                        return Container();
                      } else if (state is ProductError) {
                        return Center(
                          child:
                              Text('Failed to load products: ${state.error}'),
                        );
                      } else {
                        return const Center(
                            child: Text('Unexpected state encountered.'));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
