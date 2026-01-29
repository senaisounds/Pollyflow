import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/haptic_service.dart';
import '../widgets/brand_logo.dart';
import 'dart:ui';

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
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF121212), Color(0xFF000000)],
              ),
            ),
          ),
          
          // Animated Bubbles in background
          ...List.generate(3, (index) => Positioned(
            top: 100.0 * index,
            left: index.isEven ? -50 : null,
            right: index.isOdd ? -50 : null,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (index == 0 ? Colors.purpleAccent : index == 1 ? Colors.blueAccent : Colors.cyanAccent).withValues(alpha: 0.1),
              ),
            ),
          )),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const BrandLogo(size: 60),
                  const SizedBox(height: 48),
                  
                  // Glass Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _isLogin ? 'Welcome Back' : 'Join Polyflow',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildTextField(_emailController, 'Email', Icons.email_outlined),
                            const SizedBox(height: 16),
                            _buildTextField(_passwordController, 'Password', Icons.lock_outline, obscure: true),
                            const SizedBox(height: 24),
                            
                            if (_isLoading)
                              const CircularProgressIndicator(color: Colors.purpleAccent)
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purpleAccent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text(_isLogin ? 'SIGN IN' : 'CREATE ACCOUNT'),
                                ),
                              ),
                            
                            const SizedBox(height: 12),
                            if (!_isLoading && _isLogin)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: _continueAsGuest,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.tealAccent,
                                    side: BorderSide(color: Colors.tealAccent.withValues(alpha: 0.5)),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text('TRY AS GUEST', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                HapticService.selection();
                                setState(() => _isLogin = !_isLogin);
                              },
                              child: Text(
                                _isLogin ? 'Need an account? Sign Up' : 'Already have an account? Sign In',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                              ),
                            ),
                          ],
                        ),
                      ),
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
        prefixIcon: Icon(icon, color: Colors.purpleAccent.withValues(alpha: 0.7)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.purpleAccent),
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.02),
      ),
    );
  }
}

