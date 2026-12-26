import 'package:material_ui/material_ui.dart';

import '../../services/history/library_store.dart';
import '../../services/llm/summary_cache.dart';
import '../../services/search/result_cache.dart';
import '../../services/search/shared_search_state.dart';

class LibraryController with ChangeNotifier {
  final LibraryStore _store = LibraryStore();
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _shownItems = [];
  String _query = '';
  bool _isIncognito = false;
  bool _isDisposed = false;

  List<Map<String, dynamic>> get shownItems => _shownItems;
  bool get isIncognito => _isIncognito;
  int get itemCount => _items.length;
  int get savedCount => _items.where((item) => item['isSaved'] == true).length;

  Future<void> load() async {
    final isIncognito = await _store.isIncognito();
    final items = isIncognito ? <Map<String, dynamic>>[] : await _store.load();
    if (_isDisposed) return;

    _isIncognito = isIncognito;
    _items = items;
    _shownItems = [...items];
    notifyListeners();
  }

  Future<void> reload() async {
    await load();
    if (!_isDisposed && _query.isNotEmpty) search(_query);
  }

  void search(String query) {
    _query = query;
    _shownItems = _items.where((item) {
      final question = item['query'].toString().toLowerCase();
      return question.contains(query.toLowerCase());
    }).toList();
    notifyListeners();
  }

  Future<void> delete(int index) async {
    final item = _shownItems[index];
    final position = _items.indexWhere(
      (other) => LibraryStore.isSameItem(other, item),
    );
    if (position == -1) return;

    _items.removeAt(position);
    _shownItems.removeAt(index);
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    _items = [];
    _shownItems = [];
    notifyListeners();
    await _save();
    await SummaryCache().clear();
    await ResultCache().clear();
    sharedResultCache.clear();
  }

  Future<void> _save() async {
    _items = _items.take(LibraryStore.maxItems).toList();
    await _store.save(_items);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
