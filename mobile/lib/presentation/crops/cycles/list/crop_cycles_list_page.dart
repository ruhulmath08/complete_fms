import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/crops/cycles/list/bloc/crop_cycles_list_bloc.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';

class CropCyclesListPage extends StatelessWidget {
  const CropCyclesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CropCyclesListBloc>()
        ..add(
          const CropCyclesListRequested(includeArchived: false, requestId: 1),
        ),
      child: const _CropCyclesListView(),
    );
  }
}

class _CropCyclesListView extends StatelessWidget {
  const _CropCyclesListView();

  void _reload(BuildContext context, {required bool includeArchived}) {
    final bloc = context.read<CropCyclesListBloc>();
    bloc.add(
      CropCyclesListRequested(
        includeArchived: includeArchived,
        requestId: bloc.state.requestId + 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocBuilder<CropCyclesListBloc, CropCyclesListState>(
      builder: (context, state) {
        final cycles = state.cycles;
        return Padding(
          padding: EdgeInsets.all(tokens.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.cropsTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await context.push(AppRoutes.cropNames);
                      if (!context.mounted) return;
                      _reload(context, includeArchived: state.includeArchived);
                    },
                    child: Text(l10n.cropNamesTitle),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await context.push(AppRoutes.cropCyclesNew);
                      if (!context.mounted) return;
                      _reload(context, includeArchived: state.includeArchived);
                    },
                    child: Text(l10n.addCropCycle),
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
              else if (cycles.isEmpty)
                Expanded(child: Center(child: Text(l10n.noCropCycles)))
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () {
                      final bloc = context.read<CropCyclesListBloc>();
                      final requestId = bloc.state.requestId + 1;
                      bloc.add(
                        CropCyclesListRequested(
                          includeArchived: bloc.state.includeArchived,
                          requestId: requestId,
                        ),
                      );
                      return bloc.stream.firstWhere(
                        (next) => next.requestId >= requestId && !next.loading,
                      );
                    },
                    child: ListView.separated(
                      itemCount: cycles.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: tokens.space2),
                      itemBuilder: (context, index) {
                        final cycle = cycles[index];
                        final cropLabel =
                            state.nameById[cycle.cropNameId] ?? l10n.cropLabel;
                        final title =
                            cycle.plotName == null || cycle.plotName!.isEmpty
                            ? cropLabel
                            : '$cropLabel · ${cycle.plotName}';
                        return EntityListCard(
                          title: title,
                          subtitle:
                              '${l10n.plantedPrefix} ${cycle.plantedAt}'
                              '${cycle.isArchived ? ' · ${l10n.archived}' : ''}',
                          onTap: () async {
                            await context.push(AppRoutes.cropCycle(cycle.id));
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
