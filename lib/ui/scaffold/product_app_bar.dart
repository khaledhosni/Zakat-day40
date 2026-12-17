
import 'package:material_ui/material_ui.dart';

class ProductsAppBar extends StatefulWidget
    implements PreferredSizeWidget {

  const ProductsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<ProductsAppBar> createState() => _ProductsAppBarState();
}

class _ProductsAppBarState extends State<ProductsAppBar> {

  bool isSearching = false;

  @override
  Widget build(BuildContext context) {
    return AppBar(


      title: isSearching
          ? TextField(
        autofocus: true,
        cursorColor: Colors.white,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: "Search products...",
          hintStyle: TextStyle(color: Colors.white70),
          border: InputBorder.none,
        ),
        onChanged: (value) {
          print(value);
        },
      )
          : const Text("Products"),

      centerTitle: true,
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      elevation: 8,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black,


      actions: [
        IconButton(
          icon: Icon(
            isSearching ? Icons.close : Icons.search,
          ),
          onPressed: () {
            setState(() {
              isSearching = !isSearching;
            });
          },
        ),
        IconButton(
          icon: const Icon(Icons.shopping_cart),
          onPressed: () {},
        ),
      ],
    );
  }
}