import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../providers/admin_product_provider.dart';
import '../customer/customer_home_screen.dart';
import '../admin/admin_home_screen.dart';

enum UserRole { customer, admin }

class AuthScreen extends StatefulWidget {
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  /// Replaces the home screen after sign-in. Used by tests.
  final Widget Function(UserRole role)? homeBuilder;

  const AuthScreen({super.key, this.auth, this.firestore, this.homeBuilder});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  UserRole _role = UserRole.customer;
  bool _isRegister = false;
  bool _obscure = true;
  bool _loading = false;

  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;

  FirebaseFirestore get _firestore =>
      widget.firestore ?? FirebaseFirestore.instance;

  bool get _showRegister => _role == UserRole.customer && _isRegister;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _setRole(UserRole role) {
    setState(() {
      _role = role;
      if (role == UserRole.admin) {
        _isRegister = false;
      }
      _formKey.currentState?.reset();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final auth = _auth;
      final email = _emailCtrl.text.trim();
      final password = _passCtrl.text;

      final credential = _showRegister
          ? await auth.createUserWithEmailAndPassword(
              email: email,
              password: password,
            )
          : await auth.signInWithEmailAndPassword(
              email: email,
              password: password,
            );

      final user = credential.user;

      if (user == null) {
        throw StateError('Authentication did not return a user account.');
      }

      if (_showRegister) {
        final displayName = _nameCtrl.text.trim();

        await user.updateDisplayName(displayName);

        await _firestore.collection('users').doc(user.uid).set({
          'email': email,
          'displayName': displayName,
          'role': UserRole.customer.name,
        });
      } else {
        final profile = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (!profile.exists && _role == UserRole.customer) {
          await _firestore.collection('users').doc(user.uid).set({
            'email': email,
            'displayName': user.displayName ?? '',
            'role': UserRole.customer.name,
          });
        } else if (profile.data()?['role'] != _role.name) {
          await auth.signOut();
          throw StateError('Unauthorized access.');
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _showRegister
                ? 'Account created successfully.'
                : 'Signed in successfully.',
          ),
          backgroundColor: AppColors.sage,
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => AdminProductProvider(),
            child:
                widget.homeBuilder?.call(_role) ??
                (_role == UserRole.admin
                    ? const AdminHomeScreen()
                    : const CustomerHomeScreen()),
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      final message =
          [
            'invalid-credential',
            'user-not-found',
            'wrong-password',
          ].contains(e.code)
          ? 'Invalid email or password'
          : 'Authentication failed. Please try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
    } on FirebaseException catch (e) {
      debugPrint('Profile error: ${e.code}');
      await _auth.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Could not load your account profile. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } on StateError catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _continueAsGuest() async {
    try {
      await _auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => AdminProductProvider(),
            child:
                widget.homeBuilder?.call(UserRole.customer) ??
                const CustomerHomeScreen(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to continue as guest. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _role == UserRole.admin;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.creamDeep),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.sageLight,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.diamond_outlined,
                            color: AppColors.sage,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'beadaries',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sage,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAdmin
                            ? 'Owner Studio • Inventory & Approvals'
                            : (_showRegister
                                  ? 'Create your account'
                                  : 'Welcome back'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _RoleSwitch(role: _role, onChanged: _setRole),
                      const SizedBox(height: 20),
                      if (_showRegister) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Full name',
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? 'Please enter your name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: isAdmin ? 'Admin email' : 'Email',
                        ),
                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'Please enter your email';
                          }

                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(email)) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.muted,
                            ),
                            onPressed: () {
                              setState(() => _obscure = !_obscure);
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }

                          if (_showRegister && value.length < 6) {
                            return 'At least 6 characters';
                          }

                          return null;
                        },
                      ),
                      if (_showRegister) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscure,
                          decoration: const InputDecoration(
                            hintText: 'Confirm password',
                          ),
                          validator: (value) => value != _passCtrl.text
                              ? 'Passwords do not match'
                              : null,
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.sage,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isAdmin
                                      ? 'Enter Studio'
                                      : (_showRegister
                                            ? 'Create Account'
                                            : 'Sign In'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!isAdmin)
                        TextButton(
                          onPressed: _loading ? null : _continueAsGuest,
                          child: const Text('Continue as Guest'),
                        ),
                      if (!isAdmin) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _showRegister
                                  ? 'Already have an account? '
                                  : "Don't have an account? ",
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isRegister = !_isRegister;
                                  _formKey.currentState?.reset();
                                });
                              },
                              child: Text(
                                _showRegister ? 'Sign In' : 'Register',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.purple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSwitch extends StatelessWidget {
  final UserRole role;
  final ValueChanged<UserRole> onChanged;

  const _RoleSwitch({required this.role, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.creamDeep,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildTab('Customer', UserRole.customer),
          _buildTab('Admin', UserRole.admin),
        ],
      ),
    );
  }

  Widget _buildTab(String label, UserRole target) {
    final active = role == target;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(target),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? AppColors.sage : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
