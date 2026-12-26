enum SummarizationProviderType {
  onDevice('onDevice'),
  claude('claude'),
  localServer('localServer');

  const SummarizationProviderType(this.storageValue);

  final String storageValue;

  static SummarizationProviderType fromStorage(String? value) =>
      values.firstWhere(
        (type) => type.storageValue == value,
        orElse: () => SummarizationProviderType.onDevice,
      );
}
