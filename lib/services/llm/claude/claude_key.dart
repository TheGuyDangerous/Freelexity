final Uri claudeKeysPage = Uri.parse(
  'https://platform.claude.com/keys/api-keys',
);

final RegExp _appToken = RegExp(r'^sk-ant-(oat|ort)');

bool isClaudeApiKey(String key) => key.startsWith('sk-ant-api');

bool isClaudeAppToken(String key) => _appToken.hasMatch(key);
