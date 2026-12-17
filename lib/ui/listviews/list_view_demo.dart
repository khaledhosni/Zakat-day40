import 'dart:convert';

import 'package:day37/ui/listviews/data.dart';
import 'package:day37/ui/listviews/model/recipie.dart';
import 'package:day37/ui/listviews/recipe_card.dart';
import 'package:material_ui/material_ui.dart';

class ListViewScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ListViewScreen> createState() => _ListViewScreenState();
}

class _ListViewScreenState extends State<ListViewScreen> {
  List<Recipe> recipes = [];
  @override
    void initState() {
      // TODO: implement initState

      var res=getRecipes();
      setState(() {
              recipes= res;
            });

    }


  List<Recipe> getRecipes() {
    final data = jsonDecode(ReciepeData.data);

    return (data['recipes'] as List)
        .map((item) => Recipe.fromJson(item))
        .toList();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ListView of Recipes'),
      ),

      body: ListView.builder(
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          return RecipeCard(recipe: recipes[index],
          onTap: () {
                      print(recipes[index].name);
                    },
          );
        }
      )   ,
    );
  }
}