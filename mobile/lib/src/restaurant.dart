import 'language.dart';

/// Facts about the restaurant, in one place, as published on its website.
abstract final class Restaurant {
  static const name = 'Pollos A La Brasa El Chalán';
  static const street = '405 Chelsea St';
  static const city = 'East Boston, MA 02128';
  static const mapsUrl =
      'https://www.google.com/maps/search/?api=1&query=405+Chelsea+St,+East+Boston,+MA+02128';

  static const phone = '339-228-6440';
  static const phoneUrl = 'tel:+13392286440';

  /// The restaurant's current online ordering, on its own Shift4 till.
  static const skyTabUrl =
      'https://online.skytab.com/16b6aae89be38a613412253328f80e75/order-settings';

  static const hours = [
    (days: Txt('Monday to Friday', 'Lunes a viernes'), open: '9:00 AM – 10:00 PM'),
    (days: Txt('Saturday and Sunday', 'Sábado y domingo'), open: '9:00 AM – 11:00 PM'),
  ];

  static const social = {
    'Instagram': 'https://www.instagram.com/polloselchalan',
    'Facebook': 'https://www.facebook.com/polloselchalan',
    'TikTok': 'https://www.tiktok.com/@polloselchalan',
  };

  /// Massachusetts meals tax, 6.25%, plus the 0.75% local meals excise, in
  /// hundredths of a percent. Only an estimate for the screen: the till has the
  /// final word on every total.
  static const taxBasisPoints = 700;
}
