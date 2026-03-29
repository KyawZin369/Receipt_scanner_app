import '../../domain/entities/ingredient.dart';
import '../../domain/entities/recipe.dart';

/// Static mock data used while the real backend is not yet connected.
class MockRecipes {
  MockRecipes._();

  static List<Recipe> get all => [
        _carbonara,
        _avocadoToast,
        _chickenTikka,
        _greekSalad,
        _pancakes,
        _salmonTeriyaki,
        _hummus,
        _beefTacos,
      ];

  static List<Recipe> get recent => all.take(4).toList();
  static List<Recipe> get saved   => [_carbonara, _chickenTikka, _pancakes];

  static List<String> get categories =>
      ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack', 'Quick'];

  // ── Recipes ───────────────────────────────────────────────────────────────

  static final _carbonara = Recipe(
    id: 'r1',
    name: 'Spaghetti Carbonara',
    description: 'Creamy Italian pasta made with eggs, cheese, pancetta, and black pepper.',
    ingredients: [
      const Ingredient(name: 'Spaghetti', amount: '400', unit: 'g'),
      const Ingredient(name: 'Pancetta', amount: '150', unit: 'g'),
      const Ingredient(name: 'Eggs', amount: '4', unit: 'pcs'),
      const Ingredient(name: 'Parmesan', amount: '80', unit: 'g'),
      const Ingredient(name: 'Black Pepper', amount: '1', unit: 'tsp'),
    ],
    instructions: [
      'Boil spaghetti in salted water until al dente.',
      'Fry pancetta until crispy.',
      'Whisk eggs with grated parmesan and plenty of black pepper.',
      'Drain pasta, toss with pancetta off heat, then pour egg mix and toss quickly.',
      'Serve immediately with extra parmesan.',
    ],
    createdAt: DateTime(2024, 2, 1),
    category: 'Dinner',
    prepTimeMinutes: 10,
    cookTimeMinutes: 20,
    servings: 4,
    rating: 4.8,
    isSaved: true,
    scanType: RecipeScanType.manual,
  );

  static final _avocadoToast = Recipe(
    id: 'r2',
    name: 'Avocado Toast',
    description: 'Crispy sourdough topped with smashed avocado and a soft-boiled egg.',
    ingredients: [
      const Ingredient(name: 'Sourdough Bread', amount: '2', unit: 'slices'),
      const Ingredient(name: 'Avocado', amount: '1', unit: 'pc'),
      const Ingredient(name: 'Eggs', amount: '2', unit: 'pcs'),
      const Ingredient(name: 'Chili Flakes', amount: '1', unit: 'pinch'),
      const Ingredient(name: 'Lemon Juice', amount: '1', unit: 'tsp'),
    ],
    instructions: [
      'Toast sourdough bread until golden.',
      'Soft-boil eggs for 6 minutes, then peel.',
      'Mash avocado with lemon juice and salt.',
      'Spread avocado on toast, top with egg halves and chili flakes.',
    ],
    createdAt: DateTime(2024, 2, 3),
    category: 'Breakfast',
    prepTimeMinutes: 5,
    cookTimeMinutes: 8,
    servings: 2,
    rating: 4.5,
    scanType: RecipeScanType.barcode,
  );

  static final _chickenTikka = Recipe(
    id: 'r3',
    name: 'Chicken Tikka Masala',
    description: 'Tender chicken in a rich, spiced tomato-cream sauce. A classic.',
    ingredients: [
      const Ingredient(name: 'Chicken Breast', amount: '600', unit: 'g'),
      const Ingredient(name: 'Yoghurt', amount: '150', unit: 'ml'),
      const Ingredient(name: 'Tomato Puree', amount: '400', unit: 'ml'),
      const Ingredient(name: 'Heavy Cream', amount: '100', unit: 'ml'),
      const Ingredient(name: 'Garam Masala', amount: '2', unit: 'tsp'),
    ],
    instructions: [
      'Marinate chicken in yoghurt and spices for at least 1 hour.',
      'Grill or pan-fry chicken until charred.',
      'Simmer tomato puree with onion and spices for 15 min.',
      'Add chicken and cream, cook for 10 more minutes.',
      'Serve with basmati rice or naan.',
    ],
    createdAt: DateTime(2024, 2, 5),
    category: 'Dinner',
    prepTimeMinutes: 70,
    cookTimeMinutes: 30,
    servings: 4,
    rating: 4.9,
    isSaved: true,
    scanType: RecipeScanType.manual,
  );

  static final _greekSalad = Recipe(
    id: 'r4',
    name: 'Greek Salad',
    description: 'Fresh Mediterranean salad with feta, olives, and a zesty dressing.',
    ingredients: [
      const Ingredient(name: 'Tomatoes', amount: '3', unit: 'pcs'),
      const Ingredient(name: 'Cucumber', amount: '1', unit: 'pc'),
      const Ingredient(name: 'Feta Cheese', amount: '200', unit: 'g'),
      const Ingredient(name: 'Kalamata Olives', amount: '80', unit: 'g'),
      const Ingredient(name: 'Olive Oil', amount: '3', unit: 'tbsp'),
    ],
    instructions: [
      'Chop tomatoes, cucumber, and red onion into chunks.',
      'Add olives and crumbled feta.',
      'Drizzle with olive oil and sprinkle with oregano.',
      'Toss gently and serve.',
    ],
    createdAt: DateTime(2024, 2, 7),
    category: 'Lunch',
    prepTimeMinutes: 10,
    cookTimeMinutes: 0,
    servings: 2,
    rating: 4.3,
    scanType: RecipeScanType.ocr,
  );

  static final _pancakes = Recipe(
    id: 'r5',
    name: 'Fluffy Pancakes',
    description: 'Light and airy American-style pancakes perfect for Sunday morning.',
    ingredients: [
      const Ingredient(name: 'Flour', amount: '200', unit: 'g'),
      const Ingredient(name: 'Milk', amount: '250', unit: 'ml'),
      const Ingredient(name: 'Eggs', amount: '2', unit: 'pcs'),
      const Ingredient(name: 'Baking Powder', amount: '2', unit: 'tsp'),
      const Ingredient(name: 'Butter', amount: '2', unit: 'tbsp'),
    ],
    instructions: [
      'Mix dry ingredients in a bowl.',
      'Whisk wet ingredients separately, then combine.',
      'Cook on a buttered pan over medium heat until bubbles form.',
      'Flip and cook 1 more minute. Serve with maple syrup.',
    ],
    createdAt: DateTime(2024, 2, 10),
    category: 'Breakfast',
    prepTimeMinutes: 5,
    cookTimeMinutes: 15,
    servings: 4,
    rating: 4.7,
    isSaved: true,
    scanType: RecipeScanType.manual,
  );

  static final _salmonTeriyaki = Recipe(
    id: 'r6',
    name: 'Salmon Teriyaki',
    description: 'Glazed salmon with a sweet-savory teriyaki sauce, served over rice.',
    ingredients: [
      const Ingredient(name: 'Salmon Fillets', amount: '2', unit: 'pcs'),
      const Ingredient(name: 'Soy Sauce', amount: '3', unit: 'tbsp'),
      const Ingredient(name: 'Honey', amount: '2', unit: 'tbsp'),
      const Ingredient(name: 'Garlic', amount: '2', unit: 'cloves'),
      const Ingredient(name: 'Sesame Seeds', amount: '1', unit: 'tsp'),
    ],
    instructions: [
      'Mix soy sauce, honey, and minced garlic for the marinade.',
      'Marinate salmon for 30 minutes.',
      'Pan-fry skin-side down for 4 min, flip and baste with glaze.',
      'Serve over steamed rice with sesame seeds and spring onion.',
    ],
    createdAt: DateTime(2024, 2, 12),
    category: 'Dinner',
    prepTimeMinutes: 35,
    cookTimeMinutes: 10,
    servings: 2,
    rating: 4.6,
    scanType: RecipeScanType.barcode,
  );

  static final _hummus = Recipe(
    id: 'r7',
    name: 'Classic Hummus',
    description: 'Silky smooth chickpea dip with tahini, lemon and olive oil.',
    ingredients: [
      const Ingredient(name: 'Chickpeas', amount: '400', unit: 'g'),
      const Ingredient(name: 'Tahini', amount: '3', unit: 'tbsp'),
      const Ingredient(name: 'Lemon Juice', amount: '2', unit: 'tbsp'),
      const Ingredient(name: 'Garlic', amount: '1', unit: 'clove'),
      const Ingredient(name: 'Olive Oil', amount: '2', unit: 'tbsp'),
    ],
    instructions: [
      'Drain and rinse chickpeas.',
      'Blend all ingredients until very smooth.',
      'Adjust seasoning, add a splash of ice water for creaminess.',
      'Serve drizzled with olive oil and paprika.',
    ],
    createdAt: DateTime(2024, 2, 14),
    category: 'Snack',
    prepTimeMinutes: 10,
    cookTimeMinutes: 0,
    servings: 6,
    rating: 4.4,
    scanType: RecipeScanType.manual,
  );

  static final _beefTacos = Recipe(
    id: 'r8',
    name: 'Crispy Beef Tacos',
    description: 'Seasoned ground beef in crispy shells with fresh toppings.',
    ingredients: [
      const Ingredient(name: 'Ground Beef', amount: '500', unit: 'g'),
      const Ingredient(name: 'Taco Shells', amount: '8', unit: 'pcs'),
      const Ingredient(name: 'Taco Seasoning', amount: '2', unit: 'tbsp'),
      const Ingredient(name: 'Cheddar', amount: '100', unit: 'g'),
      const Ingredient(name: 'Sour Cream', amount: '4', unit: 'tbsp'),
    ],
    instructions: [
      'Brown beef in a pan, drain excess fat.',
      'Add taco seasoning and a splash of water, simmer 3 min.',
      'Fill taco shells with beef.',
      'Top with shredded cheese, lettuce, tomato, and sour cream.',
    ],
    createdAt: DateTime(2024, 2, 16),
    category: 'Lunch',
    prepTimeMinutes: 10,
    cookTimeMinutes: 15,
    servings: 4,
    rating: 4.5,
    scanType: RecipeScanType.ocr,
  );
}
