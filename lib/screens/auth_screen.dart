import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/haptic_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/liquid_glass/liquid_glass.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  void _submit() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) return;

    HapticService.light();
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    
    if (_isLogin) {
      await authService.signIn(_emailController.text.trim(), _passwordController.text.trim());
    } else {
      await authService.register(_emailController.text.trim(), _passwordController.text.trim());
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _continueAsGuest() async {
    HapticService.medium();
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signInAnonymously();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          ValueListenableBuilder(
            valueListenable: AmbientGlass.notifier,
            builder: (context, mood, _) {
              return AnimatedContainer(
                duration: LiquidGlassTokens.springDuration,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.55),
                    radius: 1.2,
                    colors: [
                      Color.lerp(mood.backdropTop, mood.accent, 0.18) ??
                          mood.backdropTop,
                      mood.backdropMid,
                      mood.backdropBottom,
                    ],
                  ),
                ),
              );
            },
          ),
          ...List.generate(3, (index) {
            final mood = AmbientGlass.mood;
            final color = index == 0
                ? mood.accent
                : index == 1
                    ? mood.glassTint
                    : mood.accentDim;
            return Positioned(
              top: 100.0 * index,
              left: index.isEven ? -50 : null,
              right: index.isOdd ? -50 : null,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                ),
              ),
            );
          }),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const BrandLogo(size: 60),
                  const SizedBox(height: 48),
                  
                  LiquidGlassCard(
                    animateIn: true,
                    tint: LiquidGlassTokens.accent,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          _isLogin ? 'Welcome Back' : 'Join Bubble',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildTextField(
                            _emailController, 'Email', Icons.email_outlined),
                        const SizedBox(height: 16),
                        _buildTextField(_passwordController, 'Password',
                            Icons.lock_outline,
                            obscure: true),
                        const SizedBox(height: 24),
                        if (_isLoading)
                          CircularProgressIndicator(
                              color: LiquidGlassTokens.accent)
                        else
                          LiquidGlassButton(
                            label: _isLogin ? 'Sign in' : 'Create account',
                            expand: true,
                            onPressed: _submit,
                          ),
                        const SizedBox(height: 12),
                        if (!_isLoading && _isLogin)
                          LiquidGlassButton(
                            label: 'Try as guest',
                            style: LiquidGlassButtonStyle.glass,
                            expand: true,
                            onPressed: _continueAsGuest,
                          ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () {
                            HapticService.selection();
                            setState(() => _isLogin = !_isLogin);
                          },
                          child: Text(
                            _isLogin
                                ? 'Need an account? Sign Up'
                                : 'Already have an account? Sign In',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        prefixIcon: Icon(icon,
            color: LiquidGlassTokens.accent.withValues(alpha: 0.7)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: LiquidGlassTokens.accent),
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.02),
      ),
    );
  }
}

