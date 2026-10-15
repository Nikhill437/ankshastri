import 'package:flutter/material.dart';
import 'package:respix/respix.dart';

import '../theme/app_theme.dart';

/// A [ListView.separated] wired to a paginated ViewModel (page, hasMore,
/// isLoadingMore, loadMore()).
///
/// Fetches the next page when the user scrolls near the bottom, and — unlike
/// a scroll-only trigger — also fetches automatically right after layout if
/// the loaded content doesn't fill the viewport, since a list that never
/// overflows can never emit the scroll notification that would otherwise ask
/// for more. The trailing spinner only appears while [isLoadingMore] is true,
/// so it never gets stuck showing once every page has loaded.
class PagedListView extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.separatorBuilder,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onRefresh,
    this.padding = EdgeInsets.zero,
    this.physics,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder separatorBuilder;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;

  @override
  State<PagedListView> createState() => _PagedListViewState();
}

class _PagedListViewState extends State<PagedListView> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
  }

  @override
  void didUpdateWidget(covariant PagedListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
  }

  void _maybeLoadMore() {
    if (!mounted || !widget.hasMore || widget.isLoadingMore) return;
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final viewportNotFull = position.maxScrollExtent <= 0;
    final nearBottom = position.pixels > position.maxScrollExtent - 300;
    if (viewportNotFull || nearBottom) {
      widget.onLoadMore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: widget.onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _maybeLoadMore();
          return false;
        },
        child: ListView.separated(
          controller: _controller,
          physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
          padding: widget.padding,
          itemCount: widget.itemCount + (widget.isLoadingMore ? 1 : 0),
          separatorBuilder: widget.separatorBuilder,
          itemBuilder: (context, i) {
            if (i >= widget.itemCount) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 20.sp(context)),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            return widget.itemBuilder(context, i);
          },
        ),
      ),
    );
  }
}
