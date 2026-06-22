import 'package:hive_flutter/hive_flutter.dart';

class LocalStore {
  static const profileBoxName = 'profile_box';
  static const favoritesBoxName = 'favorites_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(profileBoxName);
    await Hive.openBox(favoritesBoxName);
  }

  static Box get profileBox => Hive.box(profileBoxName);
  static Box get favoritesBox => Hive.box(favoritesBoxName);
}
