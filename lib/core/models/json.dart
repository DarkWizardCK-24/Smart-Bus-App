/// Small, forgiving JSON readers shared by the models.
typedef Json = Map<String, dynamic>;

Json asJson(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry(k.toString(), val)) : <String, dynamic>{};

List<Json> asJsonList(Object? v) =>
    v is List ? v.whereType<Map>().map(asJson).toList() : const [];

String str(Object? v, [String fallback = '']) => v?.toString() ?? fallback;

String? strOrNull(Object? v) => v?.toString();

int integer(Object? v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

int? intOrNull(Object? v) => v == null ? null : integer(v);

double dbl(Object? v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

double? dblOrNull(Object? v) => v == null ? null : dbl(v);

bool boolean(Object? v, [bool fallback = false]) =>
    v is bool ? v : (v == null ? fallback : v.toString() == 'true');

DateTime? dt(Object? v) => v == null ? null : DateTime.tryParse(v.toString());

List<String> strList(Object? v) =>
    v is List ? v.map((e) => e.toString()).toList() : const [];
