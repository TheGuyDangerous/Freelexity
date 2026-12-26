final Uri claudeKeysPage = Uri.parse(
  'https://platform.claude.com/keys/api-keys',
);

final RegExp _appToken = RegExp(r'^sk-ant-(oat|ort)');

bool isClaudeApiKey(String key) => key.startsWith('sk-ant-api');

bool isClaudeAppToken(String key) => _appToken.hasMatch(key);

final _accessToken = RegExp(r'^sk-ant-oat[0-9]+-[A-Za-z0-9_-]+$');

bool isClaudeAccessToken(String key) => _accessToken.hasMatch(key);

bool canUseClaudeKey(String key) =>
    isClaudeApiKey(key) || isClaudeAccessToken(key);
