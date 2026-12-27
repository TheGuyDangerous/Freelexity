class GlassMenuItem<T> {
  final T value;
  final String title;
  final String? symbol;
  final bool isSelected;
  final bool isDestructive;

  const GlassMenuItem({
    required this.value,
    required this.title,
    this.symbol,
    this.isSelected = false,
    this.isDestructive = false,
  });

  Map<String, Object?> get look => {
    'title': title,
    'symbol': symbol,
    'isSelected': isSelected,
    'isDestructive': isDestructive,
  };
}
