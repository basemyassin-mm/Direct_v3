import 'package:flutter/material.dart';

import 'CategoryModelAPI.dart';

class CategoriesPageModel with ChangeNotifier {
  List<CategoryModelAPI> _categoriesList = [];

  List<CategoryModelAPI> get categoriesList => _categoriesList;

  void addCategory(CategoryModelAPI category) {
    _categoriesList.add(category);
    notifyListeners();
  }
}