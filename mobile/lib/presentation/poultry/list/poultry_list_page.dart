import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/poultry/list/bloc/poultry_list_bloc.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';

class PoultryListPage extends StatelessWidget {
  const PoultryListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PoultryListBloc>()
        ..add(const PoultryListRequested(includeArchived: false, requestId: 1)),
      child: const _PoultryListView(),
    );
  }
}

class _PoultryListView extends StatelessWidget {
  const _PoultryListView();

  void _reload(BuildContext context, {required bool includeArchived}) {
    final bloc = context.read<PoultryListBloc>();
    bloc.add(
      PoultryListRequested(
        includeArchived: includeArchived,
        requestId: bloc.state.requestId + 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocBuilder<PoultryListBloc, PoultryListState>(
      builder: (context, state) {
        final groups = state.groups;
        return Padding(
          padding: EdgeInsets.all(tokens.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.poultryTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await context.push(AppRoutes.poultryNew);
                      if (!context.mounted) return;
                      _reload(context, includeArchived: state.includeArchived);
                    },
                    child: Text(l10n.addPoultryGroup),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.includeArchived),
                value: state.includeArchived,
                onChanged: (value) => _reload(context, includeArchived: value),
              ),
              if (state.errorMessage.isNotEmpty)
                ErrorView(message: state.errorMessage),
              if (state.loading)
                const Expanded(child: LoadingView())
              else if (groups.isEmpty)
                Expanded(child: Center(child: Text(l10n.noPoultryGroups)))
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () {
                      final bloc = context.read<PoultryListBloc>();
                      final requestId = bloc.state.requestId + 1;
                      bloc.add(
                        PoultryListRequested(
                          includeArchived: bloc.state.includeArchived,
                          requestId: requestId,
                        ),
                      );
                      return bloc.stream.firstWhere(
                        (next) => next.requestId >= requestId && !next.loading,
                      );
                    },
                    child: ListView.separated(
                      itemCount: groups.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: tokens.space2),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return EntityListCard(
                          title: group.name,
                          subtitle:
                              '${group.poultryType.name} · ${group.birdCount} ${l10n.birds}'
                              '${group.isArchived ? ' · ${l10n.archived}' : ''}',
                          onTap: () async {
                            await context.push(
                              AppRoutes.poultryGroup(group.id),
                            );
                            if (!context.mounted) return;
                            _reload(
                              context,
                              includeArchived: state.includeArchived,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
