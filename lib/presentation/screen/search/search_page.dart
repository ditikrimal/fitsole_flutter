import 'package:fitsole_flutter/presentation/screen/home/widgets/home_widgets.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/product/ProductBloc.dart';

class SearchResultsPage extends StatefulWidget {
  final String initialQuery;

  const SearchResultsPage({Key? key, required this.initialQuery})
      : super(key: key);

  @override
  _SearchResultsPageState createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late TextEditingController _searchController;
  late FocusNode _focusNode;
  String _query = '';
  late ScrollController _scrollController;
  bool _showScrollToTopButton = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();
    _scrollController = ScrollController();

    if (widget.initialQuery.isNotEmpty) {
      context.read<ProductBloc>().add(SearchProducts(widget.initialQuery));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });

    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_scrollListener);
  }

  void _onSearchChanged() {
    setState(() {
      _query = _searchController.text;
    });
    if (_query.isNotEmpty) {
      context.read<ProductBloc>().add(SearchProducts(_query));
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
    context.read<ProductBloc>().add(LoadPopularProducts());
  }

  void _scrollListener() {
    if (_scrollController.offset >= 400) {
      setState(() {
        _showScrollToTopButton = true;
      });
    } else {
      setState(() {
        _showScrollToTopButton = false;
      });
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 40, 5, 0),
            child: Column(
              children: [
                SizedBox(height: 15),
                Container(
                  padding: EdgeInsets.fromLTRB(7, 0, 7, 20),
                  height: MediaQuery.of(context).size.height * 0.1,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: ColorsFrave.popColorFitsole,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Icon(Icons.arrow_back_ios),
                          color: Colors.black,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            focusNode: _focusNode,
                            decoration: InputDecoration(
                              hintText: 'Search for shoes...',
                              hintStyle:
                                  TextStyle(color: Colors.grey, fontSize: 17),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: IconButton(
                            onPressed: _query.isEmpty ? null : _clearSearch,
                            icon: Icon(
                              _query.isEmpty ? Icons.search : Icons.clear,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<ProductBloc, ProductState>(
                    builder: (context, state) {
                      if (state is ProductsLoading) {
                        return Center(child: CircularProgressIndicator());
                      } else if (state is ProductDataLoaded) {
                        return ListView(
                          controller: _scrollController,
                          padding: EdgeInsets.zero,
                          children: [
                            if (_query.isEmpty) ...[
                              _buildTrySearchingSection(),
                              _buildSuggestions(state),
                            ] else if (state.searchResults.isEmpty) ...[
                              _buildNoResultsSection(),
                              _buildSuggestions(state),
                            ] else ...[
                              Padding(
                                padding: const EdgeInsets.all(18.0),
                                child: ProductListWidget(
                                  title: 'Search Results for "$_query"',
                                  isLoading: false,
                                  products: state.searchResults,
                                  hasReachedMax:
                                      state.searchResultsHasReachedMax,
                                  isSearch: true,
                                  onLoadMore: () {},
                                ),
                              ),
                            ],
                          ],
                        );
                      } else if (state is ProductError) {
                        return Column(
                          children: [
                            _buildNoResultsSection(),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildTrySearchingSection(),
                          ],
                        );
                      }
                    },
                  ),
                )
              ],
            ),
          ),
          if (_showScrollToTopButton)
            Positioned(
              bottom: 20,
              right: 20,
              child: GestureDetector(
                onTap: _scrollToTop,
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ColorsFrave.primaryColorFitsole,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_upward_outlined,
                    color: ColorsFrave.popColorFitsole,
                    size: 30,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrySearchingSection() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Try searching for something...',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'You can search for shoes by brand, model, or style!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNoResultsSection() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No results found for "$_query"',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Try searching for something else or explore popular products below!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSuggestions(ProductState state) {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: ProductListWidget(
        title: _query.isEmpty ? 'You may also like' : 'Suggested for you',
        isLoading: false,
        products: (state as ProductDataLoaded).popularProducts,
        hasReachedMax: state.popularProductsHasReachedMax,
        isSearch: true,
        onLoadMore: () {},
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
