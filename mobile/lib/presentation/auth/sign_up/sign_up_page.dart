import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/auth/sign_up_params_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/auth/sign_up/bloc/sign_up_bloc.dart';
import 'package:mobile/presentation/shared/widgets/form_field_column.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SignUpBloc>(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController(text: '23.81');
  final _longitude = TextEditingController(text: '90.41');
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _imagePath;
  String? _formError;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null) setState(() => _imagePath = file.path);
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    if (_imagePath == null) {
      setState(() => _formError = l10n.profileImage);
      return;
    }
    setState(() => _formError = null);
    context.read<SignUpBloc>().add(
      SignUpSubmitted(
        SignUpParamsEntity(
          fullName: _fullName.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          latitude: double.parse(_latitude.text),
          longitude: double.parse(_longitude.text),
          password: _password.text,
          confirmPassword: _confirm.text,
          profileImagePath: _imagePath!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<SignUpBloc, SignUpState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SignUpStatus.success) {
          context.go(AppRoutes.signIn);
        }
      },
      builder: (context, state) {
        final busy = state.status == SignUpStatus.submitting;
        final error =
            _formError ??
            (state.errorMessage.isEmpty ? null : state.errorMessage);
        return Scaffold(
          appBar: AppBar(title: Text(l10n.signUp)),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(l10n.signUpSubtitle),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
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
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: _longitude,
                    decoration: InputDecoration(labelText: l10n.longitude),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              const SizedBox(height: FormFieldColumn.gap),
              OutlinedButton(
                onPressed: _pickImage,
                child: Text(
                  _imagePath == null ? l10n.pickImage : l10n.profileImage,
                ),
              ),
              const SizedBox(height: FormFieldColumn.gap),
              FormFieldColumn(
                children: [
                  TextField(
                    controller: _password,
                    decoration: InputDecoration(labelText: l10n.password),
                    obscureText: true,
                  ),
                  TextField(
                    controller: _confirm,
                    decoration: InputDecoration(
                      labelText: l10n.confirmPassword,
                    ),
                    obscureText: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: busy ? null : _submit,
                child: Text(l10n.signUp),
              ),
              TextButton(
                onPressed: () => context.go(AppRoutes.signIn),
                child: Text(l10n.alreadyRegistered),
              ),
            ],
          ),
        );
      },
    );
  }
}
