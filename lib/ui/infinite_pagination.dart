
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:material_ui/material_ui.dart';

class PaginationScreen extends StatefulWidget {
  const PaginationScreen({super.key});

  @override
  State<PaginationScreen> createState() =>
      _PaginationScreenState();
}

class _PaginationScreenState extends State<PaginationScreen> {

  static const int pageSize = 15;
  static const int totalItems = 100;

  // Pagination Controller
  late final pagingController = PagingController<int, String>(
    getNextPageKey: (state) {
      return state.lastPageIsEmpty
          ? null
          : state.nextIntPageKey;
    },
    fetchPage: fetchProducts,
  );

  // Fake API — Local Data
  Future<List<String>> fetchProducts(int page) async {

    await Future.delayed(const Duration(seconds: 2));

    final start = (page - 1) * pageSize;

    if (start >= totalItems) {
      return [];
    }

    return List.generate(
      pageSize,
          (index) => start + index + 1,
    )
        .where((id) => id <= totalItems)
        .map((id) => "Product $id")
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        actions: [
          IconButton(
            onPressed: () {
              pagingController.refresh();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: PagingListener(
        controller: pagingController,

        builder: (context, state, fetchNextPage) {

          return RefreshIndicator(
            onRefresh: () async {
              pagingController.refresh();
            },

            child: PagedListView<int, String>(
              state: state,
              fetchNextPage: fetchNextPage,

              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(12),

              builderDelegate: PagedChildBuilderDelegate<String>(

                itemBuilder: (context, item, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),

                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),

                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.indigo.shade50,
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          color: Colors.indigo,
                        ),
                      ),

                      title: Text(
                        item,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      subtitle: Text(
                        "EGP ${(index + 1) * 150}",
                      ),

                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                    ),
                  );
                },

                firstPageProgressIndicatorBuilder: (context) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                },

                newPageProgressIndicatorBuilder: (context) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                },

                noMoreItemsIndicatorBuilder: (context) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text("All products loaded"),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    pagingController.dispose();
    super.dispose();
  }
}
