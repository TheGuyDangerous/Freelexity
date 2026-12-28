class GlassMenuItem<T> {
  final T value;
  final String title;
  final String? symbol;
  final String? locale;
  final bool isSelected;
  final bool isDestructive;

  const GlassMenuItem({
    required this.value,
    required this.title,
    this.symbol,
    this.locale,
    this.isSelected = false,
    this.isDestructive = false,
  });

  Map<String, Object?> get look => {
    'title': title,
    'symbol': symbol,
    'locale': locale,
    'isSelected': isSelected,
    'isDestructive': isDestructive,
  };
}
