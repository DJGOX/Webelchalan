import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'language.dart';

final stringsProvider = Provider<Strings>((ref) => Strings(ref.watch(languageProvider)));

/// Every text of the interface. Dish names live with the menu.
class Strings {
  const Strings(this.language);

  final AppLanguage language;

  String _t(String en, String es) => language == AppLanguage.en ? en : es;

  // Navigation
  String get home => _t('Home', 'Inicio');
  String get menu => _t('Menu', 'Menú');
  String get orders => _t('Orders', 'Pedidos');
  String get visit => _t('Visit us', 'Visítanos');
  String get back => _t('Back', 'Volver');

  // Home
  String get headline =>
      _t('Peruvian chicken, roasted over charcoal', 'Pollo a la brasa, asado al carbón');
  String get intro => _t(
    'Rotisserie chicken, chaufa, lomo saltado and more Peruvian dishes in East Boston.',
    'Pollo a la brasa, chaufa, lomo saltado y más platos peruanos en East Boston.',
  );
  String get startOrder => _t('Start your order', 'Haz tu pedido');
  String get openDaily => _t('Open every day from 9 AM', 'Abierto todos los días desde las 9 AM');
  String get call => _t('Call', 'Llamar');
  String get cravings => _t('What are you craving?', '¿Qué se te antoja?');
  String get orderAgain => _t('Your last order', 'Tu último pedido');
  String get repeat => _t('Order again', 'Pedir de nuevo');

  // Search and filter
  String get search => _t('Search the menu', 'Buscar en el menú');
  String get clearSearch => _t('Clear search', 'Borrar búsqueda');
  String get filter => _t('Filter', 'Filtrar');
  String get mainIngredient => _t('Main ingredient', 'Ingrediente principal');
  String get price => _t('Price', 'Precio');
  String upTo(String price) => _t('Up to $price', 'Hasta $price');
  String get onlyAvailable => _t('Only what I can order now', 'Solo lo que puedo pedir ahora');
  String get clearFilters => _t('Clear', 'Limpiar');
  String showDishes(int count) => switch (count) {
    0 => _t('No dishes', 'Ningún plato'),
    1 => _t('Show 1 dish', 'Ver 1 plato'),
    _ => _t('Show $count dishes', 'Ver $count platos'),
  };
  String get nothingFound => _t('Nothing matches', 'No encontramos nada');
  String get nothingFoundHint =>
      _t('Try another word or fewer filters.', 'Prueba con otra palabra o menos filtros.');

  // Menu and dish
  String get priceSoon => _t('Ask for the price', 'Consulta el precio');
  String from(String price) => _t('From $price', 'Desde $price');
  String add(String price) => _t('Add · $price', 'Agregar · $price');
  String update(String price) => _t('Update · $price', 'Guardar · $price');
  String choose(String what) => _t('Choose $what', 'Elige $what');
  String get note => _t('Note for the kitchen', 'Nota para la cocina');
  String get noteHint => _t('No onion, extra ají…', 'Sin cebolla, más ají…');
  String added(String dish) => _t('$dish added', '$dish agregado');
  String get fewer => _t('One less', 'Uno menos');
  String get more => _t('One more', 'Uno más');

  // Order
  String get yourOrder => _t('Your order', 'Tu pedido');
  String viewOrder(int count) => _t('View order ($count)', 'Ver pedido ($count)');
  String get emptyOrder => _t('Your order is empty', 'Tu pedido está vacío');
  String get emptyOrderHint =>
      _t('Start with a whole chicken or a chaufa.', 'Empieza con un pollo entero o un chaufa.');
  String get seeMenu => _t('See the menu', 'Ver el menú');
  String get remove => _t('Remove', 'Quitar');
  String get edit => _t('Edit', 'Editar');
  String get tip => _t('Tip for the team', 'Propina para el equipo');
  String get noTip => _t('No tip', 'Sin propina');
  String get subtotal => 'Subtotal';
  String get tax => _t('Estimated tax (7%)', 'Impuesto estimado (7%)');
  String get tipLine => _t('Tip', 'Propina');
  String get total => 'Total';
  String get checkout => _t('Continue', 'Continuar');
  String get pickup => _t('Pickup', 'Recojo en el local');
  String get asap => _t('As soon as it is ready', 'Apenas esté listo');
  String get yourName => _t('Name for the order', 'Nombre para el pedido');
  String get yourPhone => _t('Mobile phone', 'Celular');
  String get nameNeeded => _t('Write the name for the order', 'Escribe el nombre para el pedido');
  String get phoneNeeded => _t('Write a 10-digit US number', 'Escribe un número de 10 dígitos');
  String get allergy => _t(
    'Before placing your order, please inform the restaurant if a person in your party has a food '
        'allergy.',
    'Antes de hacer tu pedido, avisa al restaurante si alguien de tu grupo tiene alergia a algún '
        'alimento.',
  );
  String place(String total) => _t('Place test order · $total', 'Enviar pedido de prueba · $total');
  String get testMode => _t(
    'Test version: nothing is charged and the kitchen does not receive the order.',
    'Versión de prueba: no se cobra nada y la cocina no recibe el pedido.',
  );
  String get notSent => _t(
    'We could not send your order. Nothing was charged. Please try again.',
    'No pudimos enviar tu pedido. No se cobró nada. Inténtalo de nuevo.',
  );

  // Status
  String orderNumber(String n) => _t('Order $n', 'Pedido $n');
  String get received => _t('Received', 'Recibido');
  String get preparing => _t('In the kitchen', 'En la cocina');
  String get ready => _t('Ready for pickup', 'Listo para recoger');
  String get pickUpAt => _t('Pick up at', 'Recoge en');
  String get noOrders => _t('No orders yet', 'Todavía no tienes pedidos');
  String get noOrdersHint => _t(
    'Your orders will be listed here so you can repeat them.',
    'Aquí verás tus pedidos para poder repetirlos.',
  );

  // Visit
  String get address => _t('Address', 'Dirección');
  String get hours => _t('Hours', 'Horario');
  String get directions => _t('Get directions', 'Cómo llegar');
  String callAt(String phone) => _t('Call $phone', 'Llamar al $phone');
  String get orderOnline => _t('Order on SkyTab', 'Pedir por SkyTab');
  String get orderOnlineHint => _t(
    'This app does not send orders yet. To order today, use SkyTab or call.',
    'Esta app todavía no envía pedidos. Para pedir hoy, usa SkyTab o llama.',
  );
  String get follow => _t('Follow us', 'Síguenos');
  // Settings
  String get settings => _t('Settings', 'Ajustes');
  String get languageLabel => _t('Language', 'Idioma');
  String get licenses => _t('Licenses', 'Licencias');
  String get about => _t(
    'No reservations needed. For delivery, call to confirm your area.',
    'No necesitas reservar. Para delivery, llama y confirma tu zona.',
  );
  String get couldNotOpen => _t('Could not open the link', 'No se pudo abrir el enlace');
}
