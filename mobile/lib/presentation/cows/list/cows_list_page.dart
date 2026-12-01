import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/cows/list/bloc/cows_list_bloc.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';

class CowsListPage extends StatelessWidget {
  const CowsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CowsListBloc>()
        ..add(const CowsListRequested(includeArchived: false, requestId: 1)),
      child: const _CowsListView(),
    );
  }
}

class _CowsListView extends StatelessWidget {
  const _CowsListView();

  void _reload(BuildContext context, {required bool includeArchived}) {
    final bloc = context.read<CowsListBloc>();
    bloc.add(
      CowsListRequested(
        includeArchived: includeArchived,
        requestId: bloc.state.requestId + 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocBuilder<CowsListBloc, CowsListState>(
      builder: (context, state) {
        final cows = state.cows;
        return Padding(
          padding: EdgeInsets.all(tokens.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.cowsTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await context.push(AppRoutes.cowsNew);
                      if (!context.mounted) return;
                      _reload(context, includeArchived: state.includeArchived);
                    },
                    child: Text(l10n.addCow),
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
              else if (cows.isEmpty)
                Expanded(
                  child: EmptyView(
                    message: l10n.noCows,
                    action: FilledButton(
                      onPressed: () async {
                        await context.push(AppRoutes.cowsNew);
                        if (!context.mounted) return;
                        _reload(
                          context,
                          includeArchived: state.includeArchived,
                        );
                      },
                      child: Text(l10n.addCow),
                    ),
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () {
                      final bloc = context.read<CowsListBloc>();
                      final requestId = bloc.state.requestId + 1;
                      bloc.add(
                        CowsListRequested(
                          includeArchived: bloc.state.includeArchived,
                          requestId: requestId,
                        ),
                      );
                      return bloc.stream.firstWhere(
                        (next) => next.requestId >= requestId && !next.loading,
                      );
                    },
                    child: ListView.separated(
                      itemCount: cows.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: tokens.space2),
                      itemBuilder: (context, index) {
                        final cow = cows[index];
                        return EntityListCard(
                          title: cow.name == null || cow.name!.isEmpty
                              ? cow.tagNumber
                              : '${cow.tagNumber} · ${cow.name}',
                          subtitle:
                              '${cow.purpose.name} · ${cow.gender.name}'
                              '${cow.isArchived ? ' · ${l10n.archived}' : ''}',
                          onTap: () async {
                            await context.push(AppRoutes.cow(cow.id));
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
