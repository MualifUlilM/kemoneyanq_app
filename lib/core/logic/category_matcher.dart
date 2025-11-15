import '../data/models/category.dart';

class CategoryMatcher {
  static Category? match(
    String description,
    List<Category> categories,
  ) {
    if (description.trim().isEmpty) {
      return null;
    }

    final input = description.toLowerCase();
    Category? best;
    var bestScore = 0;

    for (final category in categories) {
      var score = 0;
      for (final keyword in category.keywords) {
        if (input.contains(keyword.toLowerCase())) {
          score++;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        best = category;
      }
    }

    return bestScore > 0 ? best : null;
  }
}
