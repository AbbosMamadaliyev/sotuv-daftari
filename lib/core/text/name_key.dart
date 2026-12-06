/// Text normalization for names (products, customers).
library;

/// The name as stored and shown: trimmed, inner whitespace collapsed to one
/// space.
String normalizeDisplayName(String name) =>
    name.trim().replaceAll(_whitespace, ' ');

/// Comparison key for uniqueness and search (SQLite `NOCASE` folds ASCII
/// only): display-normalized, Unicode lower-case, every Uzbek apostrophe
/// variant (ʻ ʼ ' ` ‘ ’) unified to `'`, and Russian `ё` folded to `е`.
String nameKey(String name) => normalizeDisplayName(name)
    .toLowerCase()
    .replaceAll(_apostrophes, "'")
    .replaceAll('\u0451', '\u0435'); // ё → е

final RegExp _whitespace = RegExp(r'\s+');
// U+02BB ʻ, U+02BC ʼ, U+0027 ', U+0060 `, U+2018 ‘, U+2019 ’.
final RegExp _apostrophes = RegExp('[\u02BB\u02BC\u0027\u0060\u2018\u2019]');
