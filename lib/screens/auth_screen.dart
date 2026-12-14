import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'home_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool get _isConfigured {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConfigured) return const AuthScreen();

    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) return const AuthenticatedApp();
        return const AuthScreen();
      },
    );
  }
}

class AuthenticatedApp extends StatelessWidget {
  const AuthenticatedApp({super.key});

  @override
  Widget build(BuildContext context) => const HomeShell();
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _dobController = TextEditingController();
  final _imagePicker = ImagePicker();
  XFile? _profileImage;
  Uint8List? _profileImageBytes;
  DateTime? _dateOfBirth;
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  bool get _isConfigured {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _pickProfileImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (image != null && mounted) {
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _profileImage = image;
        _profileImageBytes = bytes;
      });
    }
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1950),
      lastDate: now,
      helpText: 'Select date of birth',
    );
    if (selected != null && mounted) {
      setState(() {
        _dateOfBirth = selected;
        _dobController.text = '${selected.day.toString().padLeft(2, '0')}/'
            '${selected.month.toString().padLeft(2, '0')}/${selected.year}';
      });
    }
  }

  Future<void> _submit() async {
    if (!_isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supabase credentials not configured')),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final userData = <String, dynamic>{
        'full_name': _nameController.text.trim(),
        'address': _addressController.text.trim(),
        'date_of_birth': _dateOfBirth?.toIso8601String().split('T').first,
      };

      if (_isLogin) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } else {
        final response = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
          data: userData,
        );

        final user = response.user;
        if (user != null && response.session != null && _profileImage != null) {
          final bytes = await _profileImage!.readAsBytes();
          final extension = _profileImage!.name.split('.').last.toLowerCase();
          final safeExtension = extension.length <= 5 ? extension : 'jpg';
          final path = '${user.id}/profile.$safeExtension';

          await Supabase.instance.client.storage.from('avatars').upload(
            path,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
          final avatarUrl = Supabase.instance.client.storage
              .from('avatars')
              .getPublicUrl(path);

          userData['avatar_url'] = avatarUrl;
          await Supabase.instance.client.auth.updateUser(
            UserAttributes(data: userData),
          );
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created. Check email to confirm if required.'),
            ),
          );
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } catch (error) {
      if (mounted) {
        final text = error.toString().toLowerCase();
        if (text.contains('404') || text.contains('empty response')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Supabase 404: check SUPABASE_URL, restore the project, and enable Email authentication.'),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong. Please try again.')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.bolt_rounded,
                        size: 62, color: Color(0xFF34D399)),
                    const SizedBox(height: 10),
                    const Text('PartTime.lk',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(_isLogin ? 'Sign in to continue' : 'Create your account',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF94A3B8))),
                    const SizedBox(height: 28),
                    if (!_isLogin) ...[
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 52,
                              backgroundColor: const Color(0xFF1E293B),
                              backgroundImage: _profileImageBytes == null
                                  ? null
                                  : MemoryImage(_profileImageBytes!),
                              child: _profileImage == null
                                  ? const Icon(Icons.person_rounded,
                                      size: 52, color: Color(0xFF94A3B8))
                                  : ClipOval(
                                      child: Image.memory(
                                        _profileImageBytes!,
                                        width: 104,
                                        height: 104,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.person_rounded,
                                                size: 52,
                                                color: Color(0xFF94A3B8)),
                                      ),
                                    ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: IconButton.filled(
                                onPressed: _pickProfileImage,
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                ),
                                icon: const Icon(Icons.camera_alt_rounded, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration(
                            'Full name', Icons.person_outline_rounded),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        readOnly: true,
                        onTap: _pickDateOfBirth,
                        controller: _dobController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration(
                            'Date of birth', Icons.calendar_month_rounded),
                        validator: (_) =>
                            _dateOfBirth == null ? 'Select your date of birth' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _addressController,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration(
                            'Address', Icons.location_on_outlined),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Enter your address'
                                : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Email', Icons.email_outlined),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Enter your email';
                        if (!email.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Password', Icons.lock_outline_rounded).copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              color: const Color(0xFF94A3B8)),
                        ),
                      ),
                      validator: (value) => value == null || value.length < 6
                          ? 'Password must be at least 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: _loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(_isLogin ? 'Sign In' : 'Create Account'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => setState(() {
                                _isLogin = !_isLogin;
                                _formKey.currentState?.reset();
                              }),
                      child: Text(_isLogin
                          ? 'New here? Create an account'
                          : 'Already have an account? Sign in'),
                    ),
                    if (!_isConfigured)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text(
                          'Run with --dart-define SUPABASE_URL and SUPABASE_ANON_KEY to enable accounts.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFF59E0B), fontSize: 12),
                        ),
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

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, color: const Color(0xFF34D399)),
      filled: true,
      fillColor: const Color(0xFF1E293B),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    );
  }
}
