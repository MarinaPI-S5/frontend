import 'package:flutter/material.dart';
import 'package:frontend/main.dart';
import 'package:frontend/viewmodels/login_viewmodel.dart';
import 'package:frontend/views/pages/cadastroCliente_page.dart';
import 'package:frontend/views/pages/admin_shell_page.dart';
import 'package:frontend/views/pages/home_page.dart';
import 'package:frontend/views/widgets/headerCard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _viewModel = LoginViewmodel();

  bool _isLoading = false;
  String? _errorMessage;

  static const Color _boxFillColor = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFF9E9E9E);
  static const Color _focusedBorderColor = Color(0xFF1565C0);
  static const Color _textColor = Color(0xFF111827);
  static const Color _labelColor = Color(0xFF4B5563);
  static const Color _primaryButtonColor = Colors.green;
  static const Color _primaryButtonTextColor = Colors.white;
  static const Color _secondaryTextColor = Color(0xFF1565C0);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await _viewModel.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (error == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }
  }

  void _goToRegister() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const CadastroclientePage()));
  }

  Widget _buildCircularIcon(
    BuildContext context, {
    IconData icon = Icons.directions_boat,
  }) {
    const double size = 104;

    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border.all(color: _focusedBorderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 48, color: _focusedBorderColor),
      ),
    );
  }

  InputDecoration _inputDecoration({required String label}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _labelColor),
      floatingLabelStyle: const TextStyle(color: _focusedBorderColor),
      filled: true,
      fillColor: _boxFillColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _focusedBorderColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const CustomHeader(title: 'Login', showBackButton: false),
          Expanded(
            child: SafeArea(
              top: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildCircularIcon(
                          context,
                          icon: Icons.directions_boat,
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(
                            color: _textColor,
                            fontSize: 16,
                          ),
                          cursorColor: _focusedBorderColor,
                          decoration: _inputDecoration(label: 'E-mail'),
                          validator: _viewModel.validateEmail,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          style: const TextStyle(
                            color: _textColor,
                            fontSize: 16,
                          ),
                          cursorColor: _focusedBorderColor,
                          decoration: _inputDecoration(label: 'Senha'),
                          validator: _viewModel.validatePassword,
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryButtonColor,
                              foregroundColor: _primaryButtonTextColor,
                            ),
                            onPressed: _isLoading ? null : _submit,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _primaryButtonTextColor,
                                    ),
                                  )
                                : const Text('Entrar'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Ainda não tem conta?'),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: _secondaryTextColor,
                              ),
                              onPressed: _isLoading ? null : _goToRegister,
                              child: const Text('Criar conta'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
