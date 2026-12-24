import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/glass_text_field.dart';
import '../cubit/auth_cubit.dart';
import 'widgets/auth_form_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().register(
      fullName: _fullName.text,
      email: _email.text,
      phoneNumber: _phone.text,
      password: _password.text,
    );
  }

  void _openLogin() {
    context.read<AuthCubit>().clearError();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      formKey: _formKey,
      heroHeight: 140,
      title: 'Create your account',
      subtitle: 'Your wallet is ready as soon as you sign up',
      submitLabel: 'Create account',
      onSubmit: _submit,
      switchLabel: 'Have an account? Sign in',
      onSwitch: _openLogin,
      fields: [
        GlassTextField(
          controller: _fullName,
          label: 'Full name',
          icon: Icons.badge_outlined,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          validator: Validators.fullName,
        ),
        GlassTextField(
          controller: _email,
          label: 'Email',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          validator: Validators.email,
        ),
        GlassTextField(
          controller: _phone,
          label: 'Phone number',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          validator: Validators.phone,
        ),
        GlassTextField(
          controller: _password,
          label: 'Password',
          icon: Icons.lock_outline,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          validator: Validators.newPassword,
          onSubmitted: _submit,
        ),
      ],
    );
  }
}
