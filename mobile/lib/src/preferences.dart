import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app keeps on the phone. No card or password is ever stored.
const preferenceKeys = {'language', 'cart', 'orders'};

final preferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError('Set in main()'),
);
