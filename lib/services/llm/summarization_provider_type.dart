enum SummarizationProviderType {
  claude('claude'),
  groq('groq'),
  localServer('localServer'),
  onDevice('onDevice');

  const SummarizationProviderType(this.storageValue);

  final String storageValue;

  static SummarizationProviderType fromStorage(String? value) =>
      values.firstWhere(
        (type) => type.storageValue == value,
        orElse: () => SummarizationProviderType.groq,
      );
}
