import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/auth/farm_settings/bloc/farm_settings_bloc.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

class FarmSettingsPage extends StatelessWidget {
  const FarmSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<FarmSettingsBloc>()..add(const FarmSettingsRequested()),
      child: const _FarmSettingsView(),
    );
  }
}

class _FarmSettingsView extends StatefulWidget {
  const _FarmSettingsView();

  @override
  State<_FarmSettingsView> createState() => _FarmSettingsViewState();
}

class _FarmSettingsViewState extends State<_FarmSettingsView> {
  final _currency = TextEditingController();
  int _appliedRevision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _apply(context.read<FarmSettingsBloc>().state);
    });
  }

  @override
  void dispose() {
    _currency.dispose();
    super.dispose();
  }

  void _apply(FarmSettingsState state) {
    if (state.revision == _appliedRevision) return;
    _appliedRevision = state.revision;
    if (state.applyCurrency) _currency.text = state.currencyCode;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<FarmSettingsBloc, FarmSettingsState>(
      listener: (context, state) => _apply(state),
      builder: (context, state) {
        if (state.loading) return const LoadingView();
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.farmSettings,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (state.errorMessage.isNotEmpty)
                Text(
                  state.errorMessage,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (state.saved) Text(l10n.saved),
              TextField(
                controller: _currency,
                decoration: InputDecoration(labelText: l10n.currencyCode),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: state.saving
                    ? null
                    : () => context.read<FarmSettingsBloc>().add(
                        FarmSettingsSubmitted(_currency.text.trim()),
                      ),
                child: Text(l10n.save),
              ),
            ],
          ),
        );
      },
    );
  }
}
