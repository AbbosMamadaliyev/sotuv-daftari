import 'package:equatable/equatable.dart';

/// A catalog item (spec §3). Identified by [id], never by name. Products with
/// history are archived, never deleted.
final class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.createdAt,
    this.sku,
    this.minStock,
    this.isArchived = false,
  });

  final int id;

  /// Display name, unique by `nameKey` (case/apostrophe-insensitive).
  final String name;
  final String? sku;

  /// Optional low-stock threshold (pieces).
  final int? minStock;
  final bool isArchived;

  /// UTC.
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, sku, minStock, isArchived, createdAt];
}
