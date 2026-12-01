import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';

class CropNamesListPage extends StatefulWidget {
  const CropNamesListPage({super.key});

  @override
  State<CropNamesListPage> createState() => _CropNamesListPageState();
}

class _CropNamesListPageState extends State<CropNamesListPage> {
  bool _includeArchived = false;
  bool _loading = true;
  String? _error;
  List<CropNameEntity> _names = const [];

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
    final result = await getIt<ListCropNamesUseCase>()(
      includeArchived: _includeArchived,
    );
    if (!mounted) return;
    result.when(
      success: (page) {
        setState(() {
          _names = page.items;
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
                  l10n.cropNamesTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              FilledButton(
                onPressed: () async {
                  await context.push(AppRoutes.cropNamesNew);
                  _load();
                },
                child: Text(l10n.addCropName),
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
          else if (_names.isEmpty)
            Expanded(child: Center(child: Text(l10n.noCropNames)))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView.separated(
                  itemCount: _names.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: tokens.space2),
                  itemBuilder: (context, index) {
                    final name = _names[index];
                    return EntityListCard(
                      title: name.name,
                      subtitle: name.isArchived
                          ? l10n.archived
                          : (name.notes ?? ''),
                      onTap: () async {
                        await context.push(AppRoutes.cropName(name.id));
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
