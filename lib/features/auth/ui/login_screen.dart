import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/glass_text_field.dart';
import '../cubit/auth_cubit.dart';
import 'widgets/auth_form_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
      identifier: _identifier.text,
      password: _password.text,
    );
  }

  void _openRegister() {
    context.read<AuthCubit>().clearError();
    context.go(AppRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      formKey: _formKey,
      title: 'Welcome back',
      subtitle: 'Sign in to your wallet',
      submitLabel: 'Sign in',
      onSubmit: _submit,
      switchLabel: 'New here? Create an account',
      onSwitch: _openRegister,
      fields: [
        GlassTextField(
          controller: _identifier,
          label: 'Email or phone number',
          icon: Icons.person_outline,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username],
          validator: Validators.required('Enter your email or phone number'),
        ),
        GlassTextField(
          controller: _password,
          label: 'Password',
          icon: Icons.lock_outline,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          validator: Validators.required('Enter your password'),
          onSubmitted: _submit,
        ),
      ],
    );
  }
}
