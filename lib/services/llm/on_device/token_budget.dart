import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'device_conditions.dart';

int tokenBudget(int limit, DeviceConditions device) {
  if (device.tooHot) {
    throw SummarizationException(L10n.current.onDeviceTooHot);
  }
  return device.shouldSave ? limit ~/ 2 : limit;
}
