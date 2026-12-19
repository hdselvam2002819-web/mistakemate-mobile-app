import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

// Provides reusable login, registration and password recovery interfaces.
class AuthScreen extends StatefulWidget {
  final AuthPage page;

  const AuthScreen({super.key, required this.page});

  @override
  State<AuthScreen> createState() {
    return _AuthScreenState();
  }
}

class _AuthScreenState extends State<AuthScreen> {
  // Identifies the form and allows its input fields to be validated.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers provide access to the values entered by the student.
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  // Releases text controllers when the authentication screen is removed.
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    super.dispose();
  }

  // Validates the form and performs the selected authentication operation.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Closes the keyboard before submitting the form.
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();

    String email = _emailController.text.trim();
    String password = _passwordController.text;

    if (widget.page == AuthPage.login) {
      await auth.signIn(email, password);
    } else if (widget.page == AuthPage.register) {
      await auth.register(_nameController.text.trim(), email, password);
    } else {
      bool success = await auth.resetPassword(email);

      // Ensures the screen still exists after the asynchronous operation.
      if (!mounted) {
        return;
      }

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'If an account exists, a password reset link '
              'will be sent to your email.',
            ),
          ),
        );

        auth.changePage(AuthPage.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Observes authentication state changes through Provider.
    final auth = context.watch<AuthProvider>();

    bool isLogin = widget.page == AuthPage.login;
    bool isRegister = widget.page == AuthPage.register;
    bool isReset = widget.page == AuthPage.resetPassword;

    String heading;
    String description;
    String buttonText;

    // Selects the appropriate text for the current authentication mode.
    if (isLogin) {
      heading = 'Welcome back!';
      description = 'Sign in to continue your learning journey.';
      buttonText = 'Sign in';
    } else if (isRegister) {
      heading = 'Create account';
      description = 'Start learning from your mistakes today.';
      buttonText = 'Register';
    } else {
      heading = 'Reset password';
      description = 'Enter your email address to recover your account.';
      buttonText = 'Send reset link';
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          // Allows the form to scroll on smaller screens
          // and when the keyboard is visible.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Application branding.
                    const Icon(
                      Icons.school_outlined,
                      size: 72,
                      color: AppColors.primary,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'MistakeMate',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Learn from every mistake',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 32),

                    Text(
                      heading,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      description,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: 24),

                    // The student's name is required only for registration.
                    if (isRegister) ...[
                      TextFormField(
                        controller: _nameController,
                        enabled: !auth.isBusy,
                        textCapitalization: TextCapitalization.words,

                        decoration: const InputDecoration(
                          labelText: 'Full name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),
                    ],

                    // Email is required for all authentication operations.
                    TextFormField(
                      controller: _emailController,
                      enabled: !auth.isBusy,
                      keyboardType: TextInputType.emailAddress,

                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email.';
                        }

                        return null;
                      },
                    ),

                    // Password is not required when requesting a reset link.
                    if (!isReset) ...[
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _passwordController,
                        enabled: !auth.isBusy,

                        // Password visibility is controlled by AuthProvider.
                        obscureText: !auth.passwordVisible,

                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),

                          suffixIcon: IconButton(
                            onPressed: auth.togglePasswordVisibility,

                            tooltip: auth.passwordVisible
                                ? 'Hide password'
                                : 'Show password',

                            icon: Icon(
                              auth.passwordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password.';
                          }

                          // Enforces the minimum registration password length.
                          if (isRegister && value.length < 6) {
                            return 'Password must contain at least 6 characters.';
                          }

                          return null;
                        },
                      ),
                    ],

                    // Confirms that both registration passwords match.
                    if (isRegister) ...[
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _confirmController,
                        enabled: !auth.isBusy,
                        obscureText: !auth.confirmPasswordVisible,

                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: const Icon(Icons.lock_outline),

                          suffixIcon: IconButton(
                            onPressed: auth.toggleConfirmPasswordVisibility,

                            tooltip: auth.confirmPasswordVisible
                                ? 'Hide confirmation password'
                                : 'Show confirmation password',

                            icon: Icon(
                              auth.confirmPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password.';
                          }

                          if (value != _passwordController.text) {
                            return 'Passwords do not match.';
                          }

                          return null;
                        },
                      ),
                    ],

                    // Provides access to password recovery from login.
                    if (isLogin)
                      Align(
                        alignment: Alignment.centerRight,

                        child: TextButton(
                          onPressed: auth.isBusy
                              ? null
                              : () {
                                  auth.changePage(AuthPage.resetPassword);
                                },

                          child: const Text('Forgot password?'),
                        ),
                      ),

                    // Displays validation or authentication service errors.
                    if (auth.errorMessage != null) ...[
                      const SizedBox(height: 12),

                      Text(
                        auth.errorMessage!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Disables submission while an operation is in progress.
                    FilledButton(
                      onPressed: auth.isBusy ? null : _submit,

                      child: auth.isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,

                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(buttonText),
                    ),

                    const SizedBox(height: 12),

                    // Separates ordinary text from the clickable action.
                    // Wrap allows the content to fit on smaller screens.
                    if (isLogin)
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account?",
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          // Only the Register text is clickable.
                          TextButton(
                            onPressed: auth.isBusy
                                ? null
                                : () {
                                    auth.changePage(AuthPage.register);
                                  },

                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            child: const Text('Register'),
                          ),
                        ],
                      )
                    else if (isRegister)
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Already have an account?',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          // Only the Sign in text is clickable.
                          TextButton(
                            onPressed: auth.isBusy
                                ? null
                                : () {
                                    auth.changePage(AuthPage.login);
                                  },

                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            child: const Text('Sign in'),
                          ),
                        ],
                      )
                    else
                      // Returns the student to the login interface.
                      TextButton(
                        onPressed: auth.isBusy
                            ? null
                            : () {
                                auth.changePage(AuthPage.login);
                              },

                        child: const Text('Back to login'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
