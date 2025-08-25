import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import 'register_screen.dart';
import '../../widgets/glassmorphism_container.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(authProvider.errorMessage ?? AppStrings.somethingWentWrong),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/ucad-coud.png',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingLarge),
                child: GlassmorphismContainer(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height,
                  borderRadius: 32,
                  blur: 16,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSizes.paddingExtraLarge),
                        Container(
                          padding: const EdgeInsets.all(AppSizes.paddingLarge),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(AppSizes.borderRadiusLarge),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingLarge),
                        const Text(
                          AppStrings.appName,
                          style: AppStyles.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSizes.paddingSmall),
                        const Text(
                          AppStrings.appSubtitle,
                          style: AppStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSizes.paddingExtraLarge),
                        Card(
                          elevation: AppSizes.elevationMedium,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.paddingLarge),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  AppStrings.login,
                                  style: AppStyles.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSizes.paddingLarge),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: AppStrings.email,
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppStrings.fieldRequired;
                                    }
                                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                        .hasMatch(value)) {
                                      return AppStrings.emailInvalid;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSizes.paddingMedium),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText: AppStrings.password,
                                    prefixIcon: const Icon(Icons.lock_outlined),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppStrings.fieldRequired;
                                    }
                                    if (value.length < 6) {
                                      return AppStrings.passwordTooShort;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSizes.paddingLarge),
                                Consumer<AuthProvider>(
                                  builder: (context, authProvider, child) {
                                    return SizedBox(
                                      height: AppSizes.buttonHeight,
                                      child: ElevatedButton(
                                        onPressed: authProvider.isLoading
                                            ? null
                                            : _handleLogin,
                                        child: authProvider.isLoading
                                            ? const CircularProgressIndicator(
                                                color: Colors.white)
                                            : const Text(AppStrings.login),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: AppSizes.paddingMedium),
                                TextButton(
                                  onPressed: _navigateToRegister,
                                  child: RichText(
                                    text: const TextSpan(
                                      style: AppStyles.bodyMedium,
                                      children: [
                                        TextSpan(text: "Pas encore de compte? "),
                                        TextSpan(
                                          text: AppStrings.createAccount,
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingLarge),
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            if (authProvider.errorMessage != null) {
                              return Container(
                                padding: const EdgeInsets.all(AppSizes.paddingMedium),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.1),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.borderRadius),
                                  border: Border.all(color: AppColors.error),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error, color: AppColors.error),
                                    const SizedBox(width: AppSizes.paddingSmall),
                                    Expanded(
                                      child: Text(
                                        authProvider.errorMessage!,
                                        style: const TextStyle(color: AppColors.error),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: authProvider.clearError,
                                      child: const Text(AppStrings.retry),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
