import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_store.dart';

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super(_load());

  static Set<String> _load() {
    final stored = LocalStore.favoritesBox.get('ids');
    if (stored == null) return {};
    return Set<String>.from(stored as List);
  }

  void _persist() => LocalStore.favoritesBox.put('ids', state.toList());

  bool isFavorite(String id) => state.contains(id);

  void toggle(String id) {
    final next = {...state};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;
    _persist();
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>(
  (ref) => FavoritesNotifier(),
);
