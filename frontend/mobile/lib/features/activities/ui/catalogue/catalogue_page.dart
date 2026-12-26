import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/activities/state/catalogue.dart';
import 'package:ajil/features/activities/state/favorites.dart';
import 'package:ajil/features/activities/ui/activity/activity_card.dart';
import 'package:ajil/features/activities/ui/catalogue/catalogue_filters_sheet.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/ui/block/picking.dart';
import 'package:ajil/features/user/state/filter_defaults.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/inputs/fields.dart';
import 'package:ajil/ui/inputs/pills.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/brand.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// The catalogue's segments (A01, A02, A16, A14): one page, the segment choosing what lists.
enum CatalogueSegment { all, favorites, mine, shared }

/// The Catalogue tab: the activities, searched and filtered, or the user's favorites. *Mes
/// créations* and *Partagés avec moi* need data that does not exist yet. While an activity is
/// picked for the planning, it ends with the picking bar.
class CataloguePage extends ConsumerWidget {
  const CataloguePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.activities.catalogue;

    Widget body(CatalogueSegment segment) => switch (segment) {
      CatalogueSegment.all => const _Library(),
      CatalogueSegment.favorites => const _Favorites(),
      CatalogueSegment.mine => const ComingSoonView(wireframe: 'A16'),
      CatalogueSegment.shared => const ComingSoonView(wireframe: 'A14'),
    };

    return AppPage(
      rubric: Rubric.discover,
      header: TabHeader(title: t.title),
      // The gutter is the tabs': it insets their bar and every segment alike.
      body: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpaces.page, AppSpaces.spacing, AppSpaces.page, 0),
        child: FTabs(
          expands: true,
          scrollable: true,
          children: [
            for (final segment in CatalogueSegment.values)
              .entry(label: Text(t.segments[segment.name]!), child: body(segment)),
          ],
        ),
      ),
      // Only while picking: an action bar keeps the bottom safe area, which the dock already does.
      actions: ref.watch(pickingProvider) == null ? null : const PickingFooter(),
    );
  }
}

/// Every activity, searched and filtered, in an endless list. The search field shows only once
/// its button is pressed.
class _Library extends ConsumerStatefulWidget {
  const _Library();

  @override
  ConsumerState<_Library> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<_Library> {
  late bool _searching = ref.read(catalogueQueryProvider).search.isNotEmpty;

  void _toggleSearch() {
    // A hidden field loses its text, so its search must not keep filtering the list.
    if (_searching) ref.read(catalogueQueryProvider.notifier).search('');
    setState(() => _searching = !_searching);
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(libraryFeedProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.spacing,
      children: [
        _QuickFilters(searching: _searching, onToggleSearch: _toggleSearch),
        if (_searching)
          SearchField(
            hintText: context.t.activities.catalogue.searchHint,
            onSearch: ref.read(catalogueQueryProvider.notifier).search,
          ),
        Expanded(
          child: feed.empty
              ? EmptyState(icon: FLucideIcons.searchX, message: context.t.activities.catalogue.empty)
              : _ActivityList(
                  items: feed.items,
                  loading: feed.loading,
                  failed: feed.failed,
                  onEndReached: ref.read(libraryFeedProvider.notifier).loadMore,
                  onRetry: ref.read(libraryFeedProvider.notifier).retry,
                ),
        ),
      ],
    );
  }
}

/// The search's toggle, the full filters' button, then the quick ones on a line that scrolls.
class _QuickFilters extends ConsumerWidget {
  const _QuickFilters({required this.searching, required this.onToggleSearch});

  final bool searching;
  final VoidCallback onToggleSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final filters = ref.watch(catalogueQueryProvider).filters;
    final count = activeFilterCount(filters);

    Future<void> open({QuickFilter? only}) async {
      final edited = await showCatalogueFilters(
        context,
        applied: filters,
        defaults: ref.read(filterDefaultsProvider).value,
        only: only,
      );
      if (edited != null) ref.read(catalogueQueryProvider.notifier).apply(edited);
    }

    return Row(
      spacing: AppSpaces.xs,
      children: [
        FButton(
          variant: searching ? .primary : .outline,
          size: .sm,
          style: pillStyle,
          mainAxisSize: MainAxisSize.min,
          semanticsLabel: t.ui.search,
          onPress: onToggleSearch,
          child: const Icon(FLucideIcons.search),
        ),
        FButton(
          variant: count > 0 ? .primary : .outline,
          size: .sm,
          style: pillStyle,
          mainAxisSize: MainAxisSize.min,
          semanticsLabel: t.activities.filters.open,
          onPress: open,
          child: const Icon(FLucideIcons.slidersHorizontal),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpaces.xs,
              children: [
                for (final quick in QuickFilter.values)
                  FButton(
                    variant: isQuickFilterSet(filters, quick) ? .primary : .outline,
                    size: .sm,
                    style: pillStyle,
                    mainAxisSize: MainAxisSize.min,
                    suffix: const Icon(FLucideIcons.chevronDown),
                    onPress: () => open(only: quick),
                    child: Text(quickFilterText(t, filters, quick)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The user's favorites, in the order they were added. Read again each time the list comes back
/// on screen: an activity unpublished meanwhile is then gone from it.
class _Favorites extends ConsumerStatefulWidget {
  const _Favorites();

  @override
  ConsumerState<_Favorites> createState() => _FavoritesState();
}

class _FavoritesState extends ConsumerState<_Favorites> {
  bool _onScreen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off under another tab or under a full-screen view.
    final onScreen = TickerMode.valuesOf(context).enabled;
    if (onScreen && !_onScreen) {
      // A provider cannot be invalidated while the tree builds.
      Future.microtask(() {
        if (mounted) ref.invalidate(favoritesProvider);
      });
    }
    _onScreen = onScreen;
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView(
      value: ref.watch(favoritesProvider),
      onRetry: () => ref.invalidate(favoritesProvider),
      data: (favorites) => favorites.isEmpty
          ? EmptyState(icon: FLucideIcons.heart, message: context.t.activities.catalogue.favoritesEmpty)
          : _ActivityList(items: favorites),
    );
  }
}

/// Cards, one under the other. [onEndReached] asks for more as the end comes into view.
class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.items,
    this.loading = false,
    this.failed = false,
    this.onEndReached,
    this.onRetry,
  });

  final List<ActivityData> items;
  final bool loading;
  final bool failed;
  final VoidCallback? onEndReached;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final nearEnd = notification.metrics.extentAfter < 400;
        if (nearEnd) onEndReached?.call();
        return false;
      },
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: AppSpaces.page),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpaces.spacing),
        itemBuilder: (context, index) {
          if (index < items.length) return ActivityCard(activity: items[index]);
          if (loading) return const LoadingView();
          if (failed) return ErrorView(onRetry: onRetry);
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
