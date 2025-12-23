import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  final AuthService _authService = AuthService();
  bool isLogin = true;
  bool isPhoneAuth = false;
  bool isLoading = false;
  String? _verificationId;

  // Helper to show errors
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // Email/Password Auth
  Future<void> _submitEmailAuth() async {
    setState(() => isLoading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Google Auth
  Future<void> _signInWithGoogle() async {
    setState(() => isLoading = true);
    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      _showError("Google Sign-In failed: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Anonymous Auth
  Future<void> _signInAnonymously() async {
    setState(() => isLoading = true);
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      _showError(e.toString());
      setState(() => isLoading = false);
    }
  }

  // Phone Auth: Step 1 - Send Code
  Future<void> _verifyPhoneNumber() async {
    setState(() => isLoading = true);
    try {
      await _authService.verifyPhoneNumber(
        phoneNumber: _phoneController.text.trim(),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _authService.signInWithCredential(credential);
          } catch (e) {
            if (mounted) {
              setState(() => isLoading = false);
              _showError("Auto-verification failed: $e");
            }
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (mounted) {
            setState(() => isLoading = false);
            _showError(e.message ?? "Verification failed");
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (mounted) {
            setState(() {
              _verificationId = verificationId;
              isLoading = false;
            });
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        _showError(e.toString());
      }
    }
  }

  // Phone Auth: Step 2 - Verify OTP
  Future<void> _signInWithOTP() async {
    if (_verificationId == null) return;
    setState(() => isLoading = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      );
      await _authService.signInWithCredential(credential);
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        _showError("Invalid OTP: ${e.toString()}");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colorScheme.primaryContainer, colorScheme.surface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.movie_filter_rounded,
                            size: 64,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isPhoneAuth
                                ? "Phone Sign In"
                                : (isLogin ? "Welcome Back" : "Join Us"),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Access your favorite movies",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 32),
                          if (!isPhoneAuth) ...[
                            // Email & Password UI
                            TextField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: "Email",
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _passwordController,
                              decoration: const InputDecoration(
                                labelText: "Password",
                                prefixIcon: Icon(Icons.lock_outline),
                              ),
                              obscureText: true,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _submitEmailAuth,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: colorScheme.onPrimary,
                              ),
                              child: Text(isLogin ? "Login" : "Create Account"),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () =>
                                  setState(() => isLogin = !isLogin),
                              child: Text(
                                isLogin
                                    ? "Don't have an account? Sign Up"
                                    : "Already have an account? Login",
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: colorScheme.outlineVariant,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    "OR",
                                    style: TextStyle(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: colorScheme.outlineVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // Google Button
                                _SocialButton(
                                  icon: Icons.g_mobiledata,
                                  label: "Google",
                                  onTap: _signInWithGoogle,
                                  color: Colors.red.shade700,
                                ),
                                // Phone Button
                                _SocialButton(
                                  icon: Icons.phone,
                                  label: "Phone",
                                  onTap: () =>
                                      setState(() => isPhoneAuth = true),
                                  color: Colors.green.shade700,
                                ),
                                // Anonymous Button
                                _SocialButton(
                                  icon: Icons.person_outline,
                                  label: "Guest",
                                  onTap: _signInAnonymously,
                                  color: Colors.grey.shade700,
                                ),
                              ],
                            ),
                          ] else ...[
                            // Phone Auth UI
                            if (_verificationId == null)
                              TextField(
                                controller: _phoneController,
                                decoration: const InputDecoration(
                                  labelText: "Phone Number (e.g., +1234567890)",
                                  prefixIcon: Icon(Icons.phone_android),
                                ),
                                keyboardType: TextInputType.phone,
                              )
                            else
                              TextField(
                                controller: _otpController,
                                decoration: const InputDecoration(
                                  labelText: "Enter OTP",
                                  prefixIcon: Icon(Icons.password),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _verificationId == null
                                  ? _verifyPhoneNumber
                                  : _signInWithOTP,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: colorScheme.onPrimary,
                              ),
                              child: Text(
                                _verificationId == null
                                    ? "Send Code"
                                    : "Verify",
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () =>
                                  setState(() => isPhoneAuth = false),
                              child: const Text("Back to Email Login"),
                            ),
                          ],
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

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 32, color: color),
      ),
    );
  }
}
