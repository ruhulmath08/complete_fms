import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/domain/entities/auth/owner_profile_entity.dart';
import 'package:mobile/domain/use_cases/auth/get_profile_image_bytes_use_case.dart';
import 'package:mobile/domain/use_cases/auth/get_profile_use_case.dart';
import 'package:mobile/domain/use_cases/auth/update_profile_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/auth/widgets/profile_image_preview.dart';
import 'package:mobile/presentation/shared/widgets/form_field_column.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  OwnerProfileEntity? _profile;
  Uint8List? _imageBytes;
  String? _error;
  String? _imagePath;
  bool _loading = true;
  bool _saving = false;
  bool _saved = false;

  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profileResult = await getIt<GetProfileUseCase>()();
    if (!mounted) return;

    await profileResult.when(
      success: (profile) async {
        final bytesResult = await getIt<GetProfileImageBytesUseCase>()();
        if (!mounted) return;
        bytesResult.when(
          success: (bytes) {
            setState(() {
              _profile = profile;
              _imageBytes = Uint8List.fromList(bytes);
              _fullName.text = profile.fullName;
              _email.text = profile.email;
              _phone.text = profile.phone;
              _address.text = profile.address;
              _latitude.text = profile.latitude.toString();
              _longitude.text = profile.longitude.toString();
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
      },
      failure: (failure) async {
        setState(() {
          _error = failure.message;
          _loading = false;
        });
      },
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
      _saved = false;
    });
    final updatedResult = await getIt<UpdateProfileUseCase>()(
      fullName: _fullName.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      latitude: double.parse(_latitude.text),
      longitude: double.parse(_longitude.text),
      profileImagePath: _imagePath,
    );
    if (!mounted) return;

    await updatedResult.when(
      success: (updated) async {
        final bytesResult = await getIt<GetProfileImageBytesUseCase>()();
        if (!mounted) return;
        bytesResult.when(
          success: (bytes) {
            setState(() {
              _profile = updated;
              _imageBytes = Uint8List.fromList(bytes);
              _imagePath = null;
              _saved = true;
            });
          },
          failure: (failure) => setState(() => _error = failure.message),
        );
      },
      failure: (failure) async => setState(() => _error = failure.message),
    );
    if (mounted) setState(() => _saving = false);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) return const LoadingView();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l10n.profile, style: Theme.of(context).textTheme.headlineSmall),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (_saved) Text(l10n.saved),
        ProfileImagePreview(localPath: _imagePath, bytes: _imageBytes),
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
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
        if (_profile != null)
          Text(
            '${_profile!.email} · ${_profile!.updatedAt}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
