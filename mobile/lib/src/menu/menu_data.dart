import '../language.dart';
import 'menu.dart';

// The same dishes and prices as the restaurant's website (src/data/menu.ts and
// src/components/home/BestSellers.tsx). A dish without a price there has none here.

const menuSections = <MenuSection>[
  MenuSection('brasa', Txt('Rotisserie chicken', 'Pollo a la brasa'), photo: 'pollo', [
    Dish(
      'pollo-entero',
      Txt('Whole rotisserie chicken', 'Pollo a la brasa entero'),
      proteins: {Protein.chicken},
      price: 2600,
      photo: 'pollo',
      description: Txt(
        'Marinated for 24 hours and slow-roasted over charcoal',
        'Macerado por 24 horas y asado lentamente al carbón',
      ),
    ),
  ]),
  MenuSection('chicken', Txt('Chicken dishes', 'Platos con pollo'), photo: 'chaufa', [
    Dish(
      'chaufa-pollo',
      Txt('Chicken fried rice (chaufa)', 'Arroz chaufa de pollo'),
      proteins: {Protein.chicken},
      price: 2289,
      photo: 'chaufa',
      description: Txt(
        'Wok-fried rice with chicken, egg and green onion',
        'Arroz salteado al wok con pollo, huevo y cebollita china',
      ),
    ),
    Dish(
      'chaufa-mixto',
      Txt('Mixed fried rice (chaufa)', 'Arroz chaufa mixto'),
      proteins: {Protein.chicken},
      price: 2449,
    ),
    Dish(
      'tallarin-pollo',
      Txt('Stir-fried noodles with chicken', 'Tallarín saltado de pollo'),
      proteins: {Protein.chicken},
      price: 2175,
    ),
    Dish(
      'aji-gallina',
      Txt('Ají de gallina, creamy chicken stew', 'Ají de gallina'),
      proteins: {Protein.chicken},
      price: 1603,
    ),
    Dish(
      'milanesa',
      Txt('Chicken Milanese', 'Milanesa de pollo'),
      proteins: {Protein.chicken},
      price: 1946,
    ),
    Dish(
      'chicharron-pollo',
      Txt('Crispy fried chicken (chicharrón)', 'Chicharrón de pollo'),
      proteins: {Protein.chicken},
      price: 1661,
    ),
    Dish(
      'fajitas',
      Txt.same('Fajitas'),
      proteins: {Protein.chicken, Protein.beef},
      price: 2061,
      optionLabel: Txt('chicken or beef', 'pollo o res'),
      options: [
        DishOption('chicken', Txt('Chicken', 'Pollo')),
        DishOption('beef', Txt('Beef', 'Res')),
      ],
    ),
  ]),
  MenuSection('beef', Txt('Beef', 'Carnes'), photo: 'lomo', [
    Dish(
      'lomo-saltado',
      Txt.same('Lomo saltado'),
      proteins: {Protein.beef},
      price: 2295,
      photo: 'lomo',
      description: Txt(
        'Wok-seared sirloin, onion and tomato, with fries and rice',
        'Lomo salteado al wok con cebolla y tomate, papas fritas y arroz',
      ),
    ),
    Dish('bistec-pobre', Txt('Steak a lo pobre', 'Bistec a lo pobre'), proteins: {Protein.beef}),
  ]),
  MenuSection('seafood', Txt('Seafood', 'Pescados y mariscos'), photo: 'ceviche', [
    Dish('ceviche', Txt.same('Ceviche'), proteins: {Protein.seafood}, photo: 'ceviche'),
    Dish(
      'chaufa-mariscos',
      Txt('Seafood fried rice (chaufa)', 'Arroz chaufa de mariscos'),
      proteins: {Protein.seafood},
    ),
  ]),
  MenuSection('more', Txt('Soups, sides and drinks', 'Sopas, guarniciones y bebidas'), [
    Dish('sopa-pollo', Txt('Chicken soup', 'Sopa de pollo'), proteins: {Protein.chicken}),
    Dish('papas', Txt('French fries', 'Papas fritas')),
    Dish('desayuno', Txt('Peruvian breakfast', 'Desayuno peruano')),
    Dish('inca-kola', Txt.same('Inca Kola')),
  ]),
];
