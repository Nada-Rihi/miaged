const List<String> letterSizes = [
  'XXXS', 'XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL', 'XXXL',
];

final List<String> shoeSizes = [for (var i = 24; i <= 47; i++) '$i'];

const shoeCategories = {
  'Chaussures',
  'Bottes',
  'Baskets',
  'Sandales',
  'Escarpins',
};

/// Catégories sans taille (sacs, accessoires).
const noSizeCategories = {'Sac', 'Accessoire'};

bool hasSizes(String category) => !noSizeCategories.contains(category);

/// Tailles proposées selon la catégorie.
List<String> sizesForCategory(String category) =>
    shoeCategories.contains(category) ? shoeSizes : letterSizes;

/// Texte court affiché dans la liste : "S" ou "XS – XL".
String sizeLabel(List<String> orderedSizes) {
  if (orderedSizes.isEmpty) return 'Taille unique';
  if (orderedSizes.length == 1) return orderedSizes.first;
  return '${orderedSizes.first} – ${orderedSizes.last}';
}