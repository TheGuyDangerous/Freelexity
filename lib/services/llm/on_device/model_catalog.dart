/// A GGUF model the app offers to download, pinned to an exact file.
class CuratedModel {
  const CuratedModel({
    required this.id,
    required this.name,
    required this.description,
    required this.repo,
    required this.revision,
    required this.fileName,
    required this.sizeBytes,
    required this.sha256,
    required this.parameters,
    required this.quantization,
    required this.ramBytes,
    required this.license,
    this.recommended = false,
  });

  final String id;
  final String name;
  final String description;

  /// Hugging Face repository, for example `bartowski/Llama-3.2-1B-Instruct-GGUF`.
  final String repo;

  /// The repository commit the file is taken from, so the file (and its
  /// checksum) cannot change under the app.
  final String revision;
  final String fileName;
  final int sizeBytes;

  /// SHA-256 of the file, checked after every download.
  final String sha256;

  /// Parameter count as people quote it, for example "1.2B".
  final String parameters;
  final String quantization;

  /// Approximate memory needed to run the model with the app's
  /// 2048-token context: weights, KV cache and compute buffers.
  final int ramBytes;
  final String license;
  final bool recommended;

  Uri get downloadUrl =>
      Uri.https('huggingface.co', '/$repo/resolve/$revision/$fileName');
}

const int _mb = 1000 * 1000;

/// Estimates the memory a GGUF file of [fileBytes] needs once loaded, for
/// imported models the catalog knows nothing about.
int estimateRamBytes(int fileBytes) => fileBytes + fileBytes ~/ 5 + 300 * _mb;

/// Small instruction-tuned models that run on phones, smallest first.
/// Sizes and checksums come from the Hugging Face API for each revision.
///
/// The small models come in more than one quantization: Q4_K_M as the
/// default, Q8_0 for summaries closer to the full model, and Q4_0, which
/// llama.cpp repacks for the dot-product and matrix instructions of recent
/// ARM CPUs, as the faster choice.
const List<CuratedModel> curatedModels = [
  CuratedModel(
    id: 'qwen2.5-0.5b-instruct-q4_k_m',
    name: 'Qwen2.5 0.5B Instruct',
    description:
        'Smallest and fastest. Shorter, simpler summaries; fine on older phones.',
    repo: 'Qwen/Qwen2.5-0.5B-Instruct-GGUF',
    revision: '9217f5db79a29953eb74d5343926648285ec7e67',
    fileName: 'qwen2.5-0.5b-instruct-q4_k_m.gguf',
    sizeBytes: 491400032,
    sha256: '74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db',
    parameters: '0.5B',
    quantization: 'Q4_K_M',
    ramBytes: 800 * _mb,
    license: 'Apache 2.0',
  ),
  CuratedModel(
    id: 'qwen2.5-0.5b-instruct-q8_0',
    name: 'Qwen2.5 0.5B Instruct Q8_0',
    description:
        'The smallest model at 8-bit quantization: closer to its full quality, a little bigger and slower than Q4_K_M.',
    repo: 'Qwen/Qwen2.5-0.5B-Instruct-GGUF',
    revision: '9217f5db79a29953eb74d5343926648285ec7e67',
    fileName: 'qwen2.5-0.5b-instruct-q8_0.gguf',
    sizeBytes: 675710816,
    sha256: 'ca59ca7f13d0e15a8cfa77bd17e65d24f6844b554a7b6c12e07a5f89ff76844e',
    parameters: '0.5B',
    quantization: 'Q8_0',
    ramBytes: 1000 * _mb,
    license: 'Apache 2.0',
  ),
  CuratedModel(
    id: 'llama-3.2-1b-instruct-q4_0',
    name: 'Llama 3.2 1B Instruct Q4_0',
    description:
        'Llama 3.2 1B at Q4_0, which llama.cpp speeds up on most recent ARM phones. Slightly rougher than Q4_K_M.',
    repo: 'bartowski/Llama-3.2-1B-Instruct-GGUF',
    revision: '067b946cf014b7c697f3654f621d577a3e3afd1c',
    fileName: 'Llama-3.2-1B-Instruct-Q4_0.gguf',
    sizeBytes: 773025920,
    sha256: 'fa0390e7c043f89ae1847bd6682d748041a99d4ef3de0e0b27d33b6af97a8be8',
    parameters: '1.2B',
    quantization: 'Q4_0',
    ramBytes: 1150 * _mb,
    license: 'Llama 3.2 Community License',
  ),
  CuratedModel(
    id: 'llama-3.2-1b-instruct-q4_k_m',
    name: 'Llama 3.2 1B Instruct',
    description: 'Good balance of quality and speed. A sensible first model.',
    repo: 'bartowski/Llama-3.2-1B-Instruct-GGUF',
    revision: '067b946cf014b7c697f3654f621d577a3e3afd1c',
    fileName: 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    sizeBytes: 807694464,
    sha256: '6f85a640a97cf2bf5b8e764087b1e83da0fdb51d7c9fab7d0fece9385611df83',
    parameters: '1.2B',
    quantization: 'Q4_K_M',
    ramBytes: 1200 * _mb,
    license: 'Llama 3.2 Community License',
    recommended: true,
  ),
  CuratedModel(
    id: 'qwen2.5-1.5b-instruct-q4_k_m',
    name: 'Qwen2.5 1.5B Instruct',
    description: 'Noticeably better summaries than the 1B class, still quick.',
    repo: 'bartowski/Qwen2.5-1.5B-Instruct-GGUF',
    revision: '9eadc66189c7641e1ddd226b8267a9119b2ce2d4',
    fileName: 'Qwen2.5-1.5B-Instruct-Q4_K_M.gguf',
    sizeBytes: 986048768,
    sha256: '1adf0b11065d8ad2e8123ea110d1ec956dab4ab038eab665614adba04b6c3370',
    parameters: '1.5B',
    quantization: 'Q4_K_M',
    ramBytes: 1400 * _mb,
    license: 'Apache 2.0',
  ),
  CuratedModel(
    id: 'llama-3.2-1b-instruct-q8_0',
    name: 'Llama 3.2 1B Instruct Q8_0',
    description:
        'Llama 3.2 1B at 8-bit quantization: better summaries than Q4_K_M, at about one and a half times the size and memory.',
    repo: 'bartowski/Llama-3.2-1B-Instruct-GGUF',
    revision: '067b946cf014b7c697f3654f621d577a3e3afd1c',
    fileName: 'Llama-3.2-1B-Instruct-Q8_0.gguf',
    sizeBytes: 1321083008,
    sha256: '432f310a77f4650a88d0fd59ecdd7cebed8d684bafea53cbff0473542964f0c3',
    parameters: '1.2B',
    quantization: 'Q8_0',
    ramBytes: 1800 * _mb,
    license: 'Llama 3.2 Community License',
  ),
  CuratedModel(
    id: 'llama-3.2-3b-instruct-q4_k_m',
    name: 'Llama 3.2 3B Instruct',
    description: 'Strong summaries. Wants a phone with 6 GB of RAM or more.',
    repo: 'bartowski/Llama-3.2-3B-Instruct-GGUF',
    revision: '5ab33fa94d1d04e903623ae72c95d1696f09f9e8',
    fileName: 'Llama-3.2-3B-Instruct-Q4_K_M.gguf',
    sizeBytes: 2019377696,
    sha256: '6c1a2b41161032677be168d354123594c0e6e67d2b9227c84f296ad037c728ff',
    parameters: '3.2B',
    quantization: 'Q4_K_M',
    ramBytes: 2600 * _mb,
    license: 'Llama 3.2 Community License',
  ),
  CuratedModel(
    id: 'phi-3.5-mini-instruct-q4_k_m',
    name: 'Phi-3.5 mini Instruct',
    description:
        'Best quality in this list, and the slowest. Wants 8 GB of RAM.',
    repo: 'bartowski/Phi-3.5-mini-instruct-GGUF',
    revision: '6d70da17e749a471ccb62ade694486011a75cda3',
    fileName: 'Phi-3.5-mini-instruct-Q4_K_M.gguf',
    sizeBytes: 2393232672,
    sha256: 'e4165e3a71af97f1b4820da61079826d8752a2088e313af0c7d346796c38eff5',
    parameters: '3.8B',
    quantization: 'Q4_K_M',
    ramBytes: 3500 * _mb,
    license: 'MIT',
  ),
];

/// The curated model stored as [fileName], or null for an imported file.
CuratedModel? curatedModelForFile(String fileName) {
  for (final model in curatedModels) {
    if (model.fileName == fileName) return model;
  }
  return null;
}
