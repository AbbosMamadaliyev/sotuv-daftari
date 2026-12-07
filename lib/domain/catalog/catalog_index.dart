import 'package:sotuv_daftari/core/money/int_math.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';

/// What a quick add records (spec §6.2: two large choices).
enum EntryKind { sold, bought }

/// Lookups over one [Book] that the product screens and the entry form need:
/// last prices (price prefill, spec §6.2), recently used products, name
/// search, and suggestions for channel / customer / supplier fields.
///
/// Built once per book snapshot in one pass over the records, so every
/// lookup afterwards is cheap.
final class CatalogIndex {
  CatalogIndex._({
    required this._products,
    required List<Product> sortedProducts,
    required this._byKey,
    required this._lastSale,
    required this._lastPurchase,
    required this._lastSoldAt,
    required this._lastBoughtAt,
    required this._withHistory,
    required this.channels,
    required this.customers,
    required this.suppliers,
  }) : _sorted = sortedProducts;

  factory CatalogIndex.build(Book book) {
    final products = {for (final p in book.products) p.id: p};
    final keyed = [for (final p in book.products) (nameKey(p.name), p)]
      ..sort((a, b) {
        final c = a.$1.compareTo(b.$1);
        return c != 0 ? c : a.$2.id.compareTo(b.$2.id);
      });

    final lastSale = <int, _Last>{};
    final lastPurchase = <int, _Last>{};
    final lastSoldAt = <int, DateTime>{};
    final lastBoughtAt = <int, DateTime>{};
    final withHistory = <int>{};
    final channels = _SuggestionCollector();
    final customers = _SuggestionCollector();
    final suppliers = _SuggestionCollector();

    for (final s in book.sales) {
      withHistory.add(s.productId);
      _keepLatest(
        lastSale,
        s.productId,
        _Last(s.date.key, s.createdAt, s.id, s.unitPrice),
      );
      _keepNewest(lastSoldAt, s.productId, s.createdAt);
      channels.add(s.channel, s.createdAt);
      customers.add(s.customerName, s.createdAt);
    }
    for (final p in book.purchases) {
      withHistory.add(p.productId);
      _keepLatest(
        lastPurchase,
        p.productId,
        _Last(p.date.key, p.createdAt, p.id, p.unitPrice),
      );
      _keepNewest(lastBoughtAt, p.productId, p.createdAt);
      suppliers.add(p.supplier, p.createdAt);
    }
    for (final a in book.adjustments) {
      withHistory.add(a.productId);
    }

    return CatalogIndex._(
      products: products,
      sortedProducts: [for (final entry in keyed) entry.$2],
      byKey: {for (final entry in keyed) entry.$1: entry.$2},
      lastSale: lastSale,
      lastPurchase: lastPurchase,
      lastSoldAt: lastSoldAt,
      lastBoughtAt: lastBoughtAt,
      withHistory: withHistory,
      channels: channels.result(),
      customers: customers.result(),
      suppliers: suppliers.result(),
    );
  }

  final Map<int, Product> _products;
  final List<Product> _sorted;
  final Map<String, Product> _byKey;
  final Map<int, _Last> _lastSale;
  final Map<int, _Last> _lastPurchase;
  final Map<int, DateTime> _lastSoldAt;
  final Map<int, DateTime> _lastBoughtAt;
  final Set<int> _withHistory;

  /// Distinct sale channels, most recently used first.
  final List<String> channels;

  /// Distinct customer names of sales, most recently used first.
  final List<String> customers;

  /// Distinct suppliers of purchases, most recently used first.
  final List<String> suppliers;

  Product? product(int id) => _products[id];

  /// Active products by name.
  List<Product> get activeProducts => [
    for (final p in _sorted)
      if (!p.isArchived) p,
  ];

  /// Archived products by name.
  List<Product> get archivedProducts => [
    for (final p in _sorted)
      if (p.isArchived) p,
  ];

  /// The price of the chronologically last sale of [productId] (date, then
  /// entry order).
  Money? lastSalePrice(int productId) => _lastSale[productId]?.price;

  /// The price of the chronologically last purchase of [productId].
  Money? lastPurchasePrice(int productId) => _lastPurchase[productId]?.price;

  /// Price prefill of the entry form (spec §6.2): the last sale price for
  /// Sold, the last purchase price for Bought.
  Money? lastPrice(int productId, EntryKind kind) => switch (kind) {
    EntryKind.sold => lastSalePrice(productId),
    EntryKind.bought => lastPurchasePrice(productId),
  };

  /// Whether the product has purchases, sales or adjustments (then it can
  /// only be archived, never deleted — spec §4.5).
  bool hasHistory(int productId) => _withHistory.contains(productId);

  /// Active products for the picker's chips (spec §6.2): the ones last used
  /// for this [kind] first, then the ones last used for the other kind, then
  /// the newest products never used.
  List<Product> recentProducts(EntryKind kind, {int limit = 6}) {
    final own = kind == EntryKind.sold ? _lastSoldAt : _lastBoughtAt;
    final other = kind == EntryKind.sold ? _lastBoughtAt : _lastSoldAt;
    final result = <Product>[];
    final seen = <int>{};

    void addAll(Iterable<int> ids) {
      for (final id in ids) {
        if (result.length >= limit) return;
        final product = _products[id];
        if (product == null || product.isArchived || !seen.add(id)) continue;
        result.add(product);
      }
    }

    addAll(_newestFirst(own));
    addAll(_newestFirst(other));
    final fresh =
        [
          for (final p in _products.values)
            if (!_withHistory.contains(p.id)) p,
        ]..sort((a, b) {
          final c = b.createdAt.compareTo(a.createdAt);
          return c != 0 ? c : b.id.compareTo(a.id);
        });
    addAll(fresh.map((p) => p.id));
    return result;
  }

  /// Products whose name or SKU contains [query] (case-, apostrophe- and
  /// `ё`-insensitive): names starting with it first, then by name.
  List<Product> search(String query, {bool archived = false}) {
    final key = nameKey(query);
    if (key.isEmpty) return archived ? archivedProducts : activeProducts;
    final starts = <Product>[];
    final contains = <Product>[];
    for (final p in _sorted) {
      if (p.isArchived != archived) continue;
      final name = nameKey(p.name);
      if (name.startsWith(key)) {
        starts.add(p);
      } else if (name.contains(key) ||
          (p.sku != null && nameKey(p.sku!).contains(key))) {
        contains.add(p);
      }
    }
    return [...starts, ...contains];
  }

  /// The product — active or archived — whose name equals [name] by
  /// `nameKey` (names are unique that way).
  Product? exactMatch(String name) {
    final key = nameKey(name);
    return key.isEmpty ? null : _byKey[key];
  }

  static Iterable<int> _newestFirst(Map<int, DateTime> lastUsed) {
    final entries = lastUsed.entries.toList()
      ..sort((a, b) {
        final c = b.value.compareTo(a.value);
        return c != 0 ? c : b.key.compareTo(a.key);
      });
    return entries.map((e) => e.key);
  }

  static void _keepLatest(Map<int, _Last> map, int productId, _Last candidate) {
    final current = map[productId];
    if (current == null || candidate.isAfter(current)) {
      map[productId] = candidate;
    }
  }

  static void _keepNewest(Map<int, DateTime> map, int id, DateTime at) {
    final current = map[id];
    if (current == null || at.isAfter(current)) map[id] = at;
  }
}

/// Suggestions from [values] (most recent first) for what is typed: all of
/// them while [query] is empty, else the ones containing it — never the one
/// already typed in full.
List<String> suggest(List<String> values, String query, {int limit = 5}) {
  final key = nameKey(query);
  final result = <String>[];
  for (final value in values) {
    if (result.length >= limit) break;
    final valueKey = nameKey(value);
    if (key.isEmpty || (valueKey.contains(key) && valueKey != key)) {
      result.add(value);
    }
  }
  return result;
}

/// Profit share of the selling [price] in whole percent, rounded half away
/// from zero: `(price − cost) ÷ price`. `null` without a cost or a price.
/// Negative when selling below cost.
int? marginPercent({required Money? price, required Money? cost}) {
  if (price == null || cost == null || !price.isPositive) return null;
  return divRound((price.minorUnits - cost.minorUnits) * 100, price.minorUnits);
}

/// Low-stock highlight (spec §5): a threshold is set and stock is at or
/// below it.
bool isLowStock(Product product, int quantity) {
  final min = product.minStock;
  return min != null && quantity <= min;
}

final class _Last {
  const _Last(this.dateKey, this.createdAt, this.id, this.price);

  final int dateKey;
  final DateTime createdAt;
  final int id;
  final Money price;

  bool isAfter(_Last other) {
    if (dateKey != other.dateKey) return dateKey > other.dateKey;
    if (createdAt != other.createdAt) return createdAt.isAfter(other.createdAt);
    return id > other.id;
  }
}

/// Collects distinct names (by `nameKey`), keeping the spelling and time of
/// the most recent use.
final class _SuggestionCollector {
  final Map<String, (String, DateTime)> _latest = {};

  void add(String? value, DateTime at) {
    if (value == null || value.trim().isEmpty) return;
    final key = nameKey(value);
    final current = _latest[key];
    if (current == null || !at.isBefore(current.$2)) {
      _latest[key] = (value, at);
    }
  }

  List<String> result() {
    final entries = _latest.values.toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return List.unmodifiable(entries.map((e) => e.$1));
  }
}
