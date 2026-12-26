import 'package:freelexity/widgets/quick_actions/quick_action_host.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_listener.dart';
import 'package:material_ui/material_ui.dart';

import '../photo/fake_image_search.dart';
import 'fake_quick_action_source.dart';

class FakeHome extends StatefulWidget {
  const FakeHome({super.key, required this.source, required this.log});

  final FakeQuickActionSource source;
  final List<String> log;

  @override
  State<FakeHome> createState() => _FakeHomeState();
}

class _FakeHomeState extends State<FakeHome> {
  bool showSearch = false;

  @override
  Widget build(BuildContext context) {
    return QuickActionHost(
      source: widget.source,
      imageSearch: fakeImageSearch(),
      onAction: (action) {
        widget.log.add('onAction ${action.name}');
        setState(() => showSearch = true);
      },
      child: Scaffold(
        body: showSearch
            ? QuickActionListener(
                onFocusSearch: () => widget.log.add('focus'),
                onStartVoice: () => widget.log.add('voice'),
                onQuery: (query) => widget.log.add('query $query'),
                child: const Text('Search tab'),
              )
            : TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Thread')),
                  ),
                ),
                child: const Text('Library tab'),
              ),
      ),
    );
  }
}
