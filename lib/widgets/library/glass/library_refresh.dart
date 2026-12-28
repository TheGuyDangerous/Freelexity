import 'package:cupertino_ui/cupertino_ui.dart';

class LibraryRefresh extends StatelessWidget {
  final double topSpace;
  final RefreshCallback onRefresh;

  const LibraryRefresh({
    super.key,
    required this.topSpace,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoSliverRefreshControl(
      onRefresh: onRefresh,
      builder: (context, state, pulled, trigger, extent) => Transform.translate(
        offset: Offset(0, topSpace),
        child: CupertinoSliverRefreshControl.buildRefreshIndicator(
          context,
          state,
          pulled,
          trigger,
          extent,
        ),
      ),
    );
  }
}
