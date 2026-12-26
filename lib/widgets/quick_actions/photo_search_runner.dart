import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/photo/image_picker_service.dart';
import '../../services/photo/query/image_query_errors.dart';

class PhotoSearchRunner {
  bool _running = false;

  Future<void> run(
    BuildContext context, {
    required Future<String?> Function(VoidCallback onPicked) search,
    required ValueChanged<String> onQuery,
  }) async {
    if (_running) return;
    _running = true;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    try {
      final query = await search(
        () => messenger?.showSnackBar(
          SnackBar(
            content: Text(l10n.photoSearchReading),
            duration: const Duration(minutes: 1),
          ),
        ),
      );
      messenger?.hideCurrentSnackBar();
      if (query != null && context.mounted) onQuery(query);
    } on MissingGroqApiKeyException {
      _showMessage(messenger, l10n.photoSearchNeedsKeyOrServer);
    } on ImagePickException catch (error) {
      _showMessage(messenger, error.message);
    } on ImageQueryException catch (error) {
      _showMessage(messenger, error.message);
    } catch (error) {
      debugPrint('Photo search failed: $error');
      _showMessage(messenger, l10n.photoSearchFailed);
    } finally {
      _running = false;
    }
  }

  void _showMessage(ScaffoldMessengerState? messenger, String message) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
