part of 'widgets.dart';

class CustomSearchBar extends StatelessWidget {
  bool isDisabled;

  CustomSearchBar({
    Key? key,
    required this.isDisabled,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    TextEditingController _searchController = TextEditingController();

    return Container(
      padding: EdgeInsets.fromLTRB(15, 5, 5, 5),
      decoration: BoxDecoration(
        color: ColorsFrave.popColorFitsole,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 17),
                border: InputBorder.none,
              ),
              //Disable the textfield
              enabled: isDisabled ? false : true,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(15),
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.search,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
