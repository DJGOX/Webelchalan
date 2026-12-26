import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pollos_el_chalan/src/app.dart';
import 'package:pollos_el_chalan/src/menu/menu.dart';
import 'package:pollos_el_chalan/src/menu/menu_data.dart';
import 'package:pollos_el_chalan/src/menu/menu_filter.dart';
import 'package:pollos_el_chalan/src/money.dart';
import 'package:pollos_el_chalan/src/order/cart.dart';
import 'package:pollos_el_chalan/src/order/order.dart';
import 'package:pollos_el_chalan/src/order/order_gateway.dart';
import 'package:pollos_el_chalan/src/preferences.dart';
import 'package:pollos_el_chalan/src/ui/brand.dart';
import 'package:pollos_el_chalan/src/ui/common.dart';
import 'package:pollos_el_chalan/src/ui/order_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeTill implements OrderGateway {
  OrderRequest? received;
  bool offline = false;
  Completer<void>? answer;

  @override
  Future<String> place(OrderRequest request) async {
    if (offline) throw const OrderNotSent();
    received = request;
    await answer?.future;
    return 'A-1';
  }

  @override
  Stream<OrderStatus> follow(String number, OrderStatus from) =>
      Stream.fromIterable(OrderStatus.values.skip(from.index + 1));
}

void main() {
  late _FakeTill till;
  setUp(() => till = _FakeTill());

  Future<void> open(
    WidgetTester tester, {
    String language = 'en',
    List<CartLine> cart = const [],
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'language': language,
      'cart': jsonEncode(cart),
    });
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          orderGatewayProvider.overrideWithValue(till),
        ],
        child: const ElChalanApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  const lomo = CartLine(dishId: 'lomo-saltado');
  const fajitas = CartLine(dishId: 'fajitas', optionId: 'beef', quantity: 2);

  group('Menu data', () {
    final dishes = menuSections.expand((s) => s.dishes).toList();

    test('ids are unique', () {
      expect(dishes.map((d) => d.id).toSet().length, dishes.length);
      for (final d in dishes) {
        expect(d.options.map((o) => o.id).toSet().length, d.options.length, reason: d.id);
      }
    });

    test('a dish that can be ordered has a price for every option', () {
      for (final d in dishes.where((d) => d.canOrder)) {
        expect(d.options.isEmpty ? [d.price] : d.options.map(d.priceWith), everyElement(isNotNull));
      }
    });
  });

  group('Totals', () {
    const menu = RestaurantMenu(menuSections);

    test('add tax and tip over the food', () {
      final totals = Totals([
        for (final l in [lomo, fajitas]) PricedLine.of(l, menu)!,
      ], tipPercent: 18);
      expect(totals.subtotal, 2295 + 2 * 2061);
      expect(totals.tax, 449); // 7% of 64.17 is 4.4919
      expect(totals.tip, 1155); // 18% is 11.5506
      expect(totals.total, 6417 + 449 + 1155);
    });

    test('format cents', () {
      expect(dollars(590), r'$5.90');
      expect(dollars(5), r'$0.05');
    });

    test('ignore dishes without a price or no longer in the menu', () {
      expect(PricedLine.of(const CartLine(dishId: 'ceviche'), menu), isNull);
      expect(PricedLine.of(const CartLine(dishId: 'gone'), menu), isNull);
      expect(PricedLine.of(const CartLine(dishId: 'fajitas'), menu), isNull);
    });
  });

  group('Filter', () {
    List<String> found(MenuFilter filter) => [
      for (final s in filter.apply(menuSections))
        for (final d in s.dishes) d.id,
    ];

    test('searches in both languages and without accents', () {
      expect(found(const MenuFilter(text: 'TALLARIN')), ['tallarin-pollo']);
      expect(found(const MenuFilter(text: 'chicken')), found(const MenuFilter(text: 'pollo')));
      expect(found(const MenuFilter(text: 'chicken soup')), ['sopa-pollo']);
    });

    test('joins ingredient, price and availability', () {
      expect(found(const MenuFilter(proteins: {Protein.seafood})), ['ceviche', 'chaufa-mariscos']);
      expect(found(const MenuFilter(proteins: {Protein.beef}, maxPrice: 2300)), [
        'fajitas',
        'lomo-saltado',
      ]);
      expect(found(const MenuFilter(proteins: {Protein.seafood}, onlyAvailable: true)), isEmpty);
      expect(found(const MenuFilter(maxPrice: 1700)), ['aji-gallina', 'chicharron-pollo']);
    });

    test('shows everything when empty', () {
      expect(const MenuFilter(text: '  ').apply(menuSections), menuSections);
    });
  });

  testWidgets('filters the menu and clears it', (tester) async {
    await open(tester);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PickChip, 'Seafood').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 2 dishes'));
    await tester.pumpAndSettle();
    expect(find.text('Ceviche'), findsOneWidget);
    expect(find.text('Chicken Milanese'), findsNothing);
    await tester.enterText(find.byType(TextField), 'mango');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Milanese'), findsOneWidget);
    expect(find.text('mango'), findsNothing);
  });

  testWidgets('a home card shows its section even with a filter on', (tester) async {
    await open(tester);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'milanese');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Seafood'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    expect(find.text('Ceviche').hitTestable(), findsOneWidget);

    // The same card again, after hiding its dishes with a search.
    await tester.enterText(find.byType(TextField), 'milanese');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    expect(find.text('Ceviche').hitTestable(), findsOneWidget);

    // The tab itself leaves the search as it was.
    await tester.enterText(find.byType(TextField), 'milanese');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Milanese'), findsOneWidget);
    expect(find.text('Ceviche'), findsNothing);
  });

  testWidgets('tabs move to the side on wide screens', (tester) async {
    await open(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  test('US phone numbers', () {
    expect(usPhone('(617) 555-0100'), '6175550100');
    expect(usPhone('+1 617 555 0100'), '6175550100');
    expect(usPhone('617 555'), isNull);
    expect(usPhone('117 555 0100'), isNull);
  });

  test('damaged saved data is ignored', () {
    expect(decodeLines('not json'), isEmpty);
    expect(decodeLines('{"a":1}'), isEmpty);
    expect(decodeLines('[{"dish":3},{"dish":"milanesa","quantity":900}]').single.quantity, 20);
  });

  testWidgets('orders a dish from the menu to the pickup screen', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.text('Start your order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start your order'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fajitas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fajitas'));
    await tester.pumpAndSettle();
    // Chicken or beef is needed first.
    expect(tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed, isNull);
    await tester.tap(find.text('Beef').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(r'Add · $20.61'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View order (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Place test order'));
    await tester.pumpAndSettle();
    expect(find.text('Write the name for the order'), findsOneWidget);
    expect(till.received, isNull);

    await tester.enterText(find.byType(TextFormField).first, 'Ana');
    await tester.enterText(find.byType(TextFormField).last, '617 555 0100');
    await tester.ensureVisible(find.text('20%'));
    await tester.tap(find.text('20%'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Place test order'));
    await tester.pumpAndSettle();
    expect(till.received?.phone, '6175550100');
    expect(till.received?.tip, 412);
    expect(till.received?.lines.single.optionId, 'beef');
    expect(find.text('Order A-1'), findsOneWidget);
    expect(find.text('Ready for pickup'), findsWidgets);

    // The logo goes home, where the order can be repeated.
    await tester.tap(find.byType(HomeLogo));
    await tester.pumpAndSettle();
    expect(find.text('Your last order'), findsOneWidget);
    expect(find.textContaining('View order'), findsNothing);
  });

  testWidgets('keeps the order when it could not be sent', (tester) async {
    till.offline = true;
    await open(tester, cart: [lomo]);
    await tester.tap(find.text('View order (1)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ana');
    await tester.enterText(find.byType(TextFormField).last, '6175550100');
    await tester.tap(find.textContaining('Place test order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Nothing was charged'), findsOneWidget);
    expect(find.text('Lomo saltado'), findsOneWidget);
  });

  test('test order numbers do not repeat from one day to the next', () {
    final noon = DateTime(2026, 12, 26, 12);
    final numbers = {
      for (final wait in [Duration.zero, const Duration(seconds: 10000), const Duration(days: 1)])
        DemoOrderGateway.testNumber(noon.add(wait)),
    };
    expect(numbers, hasLength(3));
  });

  testWidgets('keeps what is added while the order is being sent', (tester) async {
    till.answer = Completer();
    await open(tester, cart: [lomo]);
    await tester.tap(find.text('View order (1)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ana');
    await tester.enterText(find.byType(TextFormField).last, '6175550100');
    await tester.tap(find.textContaining('Place test order'));
    await tester.pump();
    // The screen itself is locked meanwhile.
    await tester.tap(find.byTooltip('One more').first, warnIfMissed: false);
    final container = ProviderScope.containerOf(tester.element(find.byType(ElChalanApp)));
    expect(container.read(cartProvider).single.quantity, 1);

    container.read(cartProvider.notifier).add(fajitas);
    till.answer!.complete();
    await tester.pumpAndSettle();
    expect(till.received?.lines.single.dishId, 'lomo-saltado');
    expect(container.read(cartProvider).single.dishId, 'fajitas');
  });

  testWidgets('the settings change the language of the whole app', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Haz tu pedido'), findsOneWidget);
    expect(find.text('Carnes'), findsOneWidget);
    expect(find.text('Beef'), findsNothing);
  });

  testWidgets('a dish without a price cannot be ordered', (tester) async {
    await open(tester);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Steak a lo pobre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Steak a lo pobre'));
    await tester.pumpAndSettle();
    expect(find.text('Note for the kitchen'), findsNothing);
  });

  // A layout overflow fails these tests.
  for (final (name, size, scale) in [
    ('small phone', const Size(320, 568), 1.0),
    ('large text', const Size(390, 844), 1.6),
    ('phone on its side', const Size(844, 390), 1.0),
    ('iPad', const Size(820, 1180), 1.0),
    ('iPad on its side', const Size(1180, 820), 1.0),
  ]) {
    testWidgets('fits on: $name', (tester) async {
      await open(tester, language: 'es', cart: [lomo, fajitas], size: size, textScale: scale);
      for (final label in ['Menú', 'Pedidos', 'Visítanos']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Ver pedido (3)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar').first);
      await tester.pumpAndSettle();
      expect(find.text('Nota para la cocina'), findsOneWidget);
    });
  }
}
