import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/auth/profile/bloc/profile_bloc.dart';
import 'package:mobile/presentation/auth/profile/widgets/profile_image_preview.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/form_field_column.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileBloc>()..add(const ProfileRequested()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  String? _imagePath;
  int _appliedRevision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _apply(context.read<ProfileBloc>().state);
    });
  }

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _apply(ProfileState state) {
    if (state.revision == _appliedRevision) return;
    _appliedRevision = state.revision;
    if (state.clearLocalImage) _imagePath = null;
    if (state.applyProfile && state.profile != null) {
      final profile = state.profile!;
      _fullName.text = profile.fullName;
      _email.text = profile.email;
      _phone.text = profile.phone;
      _address.text = profile.address;
      _latitude.text = profile.latitude.toString();
      _longitude.text = profile.longitude.toString();
    }
  }

  void _save() {
    context.read<ProfileBloc>().add(
      ProfileSubmitted(
        fullName: _fullName.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        address: _address.text.trim(),
        latitude: double.parse(_latitude.text),
        longitude: double.parse(_longitude.text),
        profileImagePath: _imagePath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) => _apply(state),
      builder: (context, state) {
        if (state.loading) return const LoadingView();
        final profile = state.profile;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              l10n.profile,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (state.errorMessage.isNotEmpty)
              Text(
                state.errorMessage,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (state.saved) Text(l10n.saved),
            ProfileImagePreview(localPath: _imagePath, bytes: state.imageBytes),
            FormFieldColumn(
              children: [
                TextField(
                  controller: _fullName,
                  decoration: InputDecoration(labelText: l10n.fullName),
                ),
                TextField(
                  controller: _email,
                  decoration: InputDecoration(labelText: l10n.email),
                ),
                TextField(
                  controller: _phone,
                  decoration: InputDecoration(labelText: l10n.phone),
                ),
                TextField(
                  controller: _address,
                  decoration: InputDecoration(labelText: l10n.address),
                ),
                TextField(
                  controller: _latitude,
                  decoration: InputDecoration(labelText: l10n.latitude),
                ),
                TextField(
                  controller: _longitude,
                  decoration: InputDecoration(labelText: l10n.longitude),
                ),
              ],
            ),
            const SizedBox(height: FormFieldColumn.gap),
            OutlinedButton(
              onPressed: () async {
                final file = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                );
                if (file != null) setState(() => _imagePath = file.path);
              },
              child: Text(l10n.pickImage),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: state.saving ? null : _save,
              child: Text(l10n.save),
            ),
            if (profile != null)
              Text(
                '${profile.email} · ${profile.updatedAt}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        );
      },
    );
  }
}
