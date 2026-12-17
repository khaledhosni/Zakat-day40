import 'package:material_ui/material_ui.dart';

class StackDemo extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Stack Demo'),
      ),

      body: Column(
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  color: Colors.blue,
                  child: Icon(
                    Icons.phone,
                    color: Colors.white,
                    size: 96,
                  ),
                ),

                const Positioned(
                  top: 10,
                  left: 10,
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red,
                  ),
                ),

                const Positioned(
                  bottom: 10,
                  left: 10,
                  child: Text("Product Name"),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Badge(
            label: const Text("5"),
            child: IconButton(
              icon: const Icon(Icons.shopping_cart,
              color: Colors.orange,
              ),
              onPressed: () {},
            ),
          )
        ],
      ),
    ) ;
  }
}