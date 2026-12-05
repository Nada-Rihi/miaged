const List<String> letterSizes = [
  'XXXS', 'XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL', 'XXXL',
];

final List<String> shoeSizes = [for (var i = 35; i <= 46; i++) '$i'];

const _shoeCategories = {'Chaussures', 'Bottes', 'Baskets'};

/// Tailles proposées selon la catégorie.
List<String> sizesForCategory(String category) =>
    _shoeCategories.contains(category) ? shoeSizes : letterSizes;

/// Texte court affiché dans la liste : "S" ou "XS – XL".
String sizeLabel(List<String> orderedSizes) {
  if (orderedSizes.isEmpty) return '';
  if (orderedSizes.length == 1) return orderedSizes.first;
  return '${orderedSizes.first} – ${orderedSizes.last}';
}