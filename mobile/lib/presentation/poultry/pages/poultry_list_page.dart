import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/domain/use_cases/poultry/list_poultry_groups_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';

class PoultryListPage extends StatefulWidget {
  const PoultryListPage({super.key});

  @override
  State<PoultryListPage> createState() => _PoultryListPageState();
}

class _PoultryListPageState extends State<PoultryListPage> {
  bool _includeArchived = false;
  bool _loading = true;
  String? _error;
  List<PoultryGroupEntity> _groups = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<ListPoultryGroupsUseCase>()(
      includeArchived: _includeArchived,
    );
    if (!mounted) return;
    result.when(
      success: (page) {
        setState(() {
          _groups = page.items;
          _loading = false;
        });
      },
      failure: (failure) {
        setState(() {
          _error = failure.message;
          _loading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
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
                  _load();
                },
                child: Text(l10n.addPoultryGroup),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.includeArchived),
            value: _includeArchived,
            onChanged: (value) {
              setState(() => _includeArchived = value);
              _load();
            },
          ),
          if (_error != null) ErrorView(message: _error!),
          if (_loading)
            const Expanded(child: LoadingView())
          else if (_groups.isEmpty)
            Expanded(child: Center(child: Text(l10n.noPoultryGroups)))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView.separated(
                  itemCount: _groups.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: tokens.space2),
                  itemBuilder: (context, index) {
                    final group = _groups[index];
                    return EntityListCard(
                      title: group.name,
                      subtitle:
                          '${group.poultryType.name} · ${group.birdCount} ${l10n.birds}'
                          '${group.isArchived ? ' · ${l10n.archived}' : ''}',
                      onTap: () async {
                        await context.push(AppRoutes.poultryGroup(group.id));
                        _load();
                      },
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
