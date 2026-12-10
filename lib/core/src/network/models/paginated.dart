class PaginationMeta {
  PaginationMeta({
    this.currentPage,
    this.from,
    this.lastPage,
    this.perPage,
    this.to,
    this.total,
    this.path,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['current_page'] is int
          ? json['current_page'] as int
          : null,
      from: json['from'] is int ? json['from'] as int : null,
      lastPage: json['last_page'] is int ? json['last_page'] as int : null,
      perPage: json['per_page'] is int ? json['per_page'] as int : null,
      to: json['to'] is int ? json['to'] as int : null,
      total: json['total'] is int ? json['total'] as int : null,
      path: json['path'] is String ? json['path'] as String : null,
    );
  }

  final int? currentPage;
  final int? from;
  final int? lastPage;
  final int? perPage;
  final int? to;
  final int? total;
  final String? path;

  bool get hasMore {
    final current = currentPage;
    final last = lastPage;
    if (current == null || last == null) {
      return false;
    }
    return current < last;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'current_page': currentPage,
      'from': from,
      'last_page': lastPage,
      'per_page': perPage,
      'to': to,
      'total': total,
      'path': path,
    };
  }

  @override
  String toString() =>
      'PaginationMeta(page: $currentPage/$lastPage, total: $total)';
}

class Paginated<T> {
  const Paginated({required this.items, this.meta});

  final List<T> items;
  final PaginationMeta? meta;

  factory Paginated.fromJson(
    Object? json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    if (json is! Map) {
      return Paginated<T>(items: <T>[]);
    }
    final map = Map<String, dynamic>.from(json);
    final items = <T>[];
    final rawItems = map['data'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(itemFromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    final rawMeta = map['meta'];
    final meta = rawMeta is Map
        ? PaginationMeta.fromJson(Map<String, dynamic>.from(rawMeta))
        : null;
    return Paginated<T>(items: items, meta: meta);
  }

  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;

  @override
  String toString() => 'Paginated(${items.length} items, meta: $meta)';
}
