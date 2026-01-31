import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_bloc.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminProducts/adminProducts_bloc.dart';
import 'package:fitsole_flutter/adminAccess/services/adminAuth_services.dart';
import 'package:fitsole_flutter/domain/blocs/brand/brand_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/product/ProductBloc.dart';
import 'package:fitsole_flutter/domain/blocs/promo_banner/PromoBannerBloc.dart';
import 'package:fitsole_flutter/domain/blocs/user/user_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/wishlist/wishlist_bloc.dart';
import 'package:fitsole_flutter/domain/repositories/brand_repository.dart';
import 'package:fitsole_flutter/domain/repositories/category_repository.dart';
import 'package:fitsole_flutter/domain/repositories/product_repository.dart';
import 'package:fitsole_flutter/domain/repositories/promo_banner_repository.dart';
import 'package:fitsole_flutter/domain/services/checkout_services.dart';
import 'package:fitsole_flutter/domain/services/user_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/blocs.dart'; // Import all BLoCs from this file
import 'package:fitsole_flutter/presentation/routes/routes.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark));

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
            create: (context) => AuthBloc()..add(CheckLoginEvent())),
        BlocProvider<UserBloc>(create: (context) => UserBloc()),
        BlocProvider<PromoBannerBloc>(
          create: (context) =>
              PromoBannerBloc(promoBannerRepository: PromoBannerRepository()),
        ),
        BlocProvider<ProductBloc>(
          create: (context) =>
              ProductBloc(productRepository: ProductRepository()),
        ),
        BlocProvider<BrandBloc>(
            create: (context) => BrandBloc(BrandRepository())),
        BlocProvider<CategoryBloc>(
            create: (context) => CategoryBloc(CategoryRepository())),
        BlocProvider(
          create: (context) => CartBloc(UserServices()),
        ),
        BlocProvider(create: (context) => WishlistBloc(UserServices())),
        BlocProvider(create: (context) => CheckoutBloc(CheckoutServices())),
        BlocProvider(create: (context) => AdminAuthBloc(AdminAuthServices())),
        BlocProvider(
            create: (context) => AdminProductsBloc(ProductRepository())),
      ],
      child: MaterialApp(
        theme: ThemeData(
          fontFamily: 'Lato',
        ),
        debugShowCheckedModeBanner: false,
        title: 'E-Commers Products - Fraved',
        initialRoute: 'loadingPage',
        routes: routes,
      ),
    );
  }
}
