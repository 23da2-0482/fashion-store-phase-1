import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/fashion_store_button.dart';
import '../../widgets/common/fashion_store_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;

  String? _currentUid;
  String _snapshotSignature = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _syncControllers({
    required String uid,
    required Map<String, dynamic> data,
    required String fallbackEmail,
  }) {
    final String name = (data['name'] as String?)?.trim() ?? '';
    final String email = (data['email'] as String?)?.trim().isNotEmpty == true
        ? (data['email'] as String).trim()
        : fallbackEmail;
    final String phone = (data['phone'] as String?)?.trim() ?? '';
    final String address = (data['address'] as String?)?.trim() ?? '';

    final String nextSignature = '$name|$email|$phone|$address';
    final bool userChanged = _currentUid != uid;
    final bool dataChanged = _snapshotSignature != nextSignature;

    if (_isEditing && !userChanged) {
      return;
    }

    if (!userChanged && !dataChanged) {
      return;
    }

    _currentUid = uid;
    _snapshotSignature = nextSignature;

    _nameController.text = name;
    _emailController.text = email;
    _phoneController.text = phone;
    _addressController.text = address;
  }

  Future<void> _saveProfile(String uid) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final AuthProvider authProvider = context.read<AuthProvider>();

    try {
      final bool updated = await authProvider.updateProfile(
        uid: uid,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      if (!updated) {
        throw Exception(authProvider.errorMessage ?? 'Failed to update profile.');
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _isEditing = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Profile updated.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = context.watch<AuthProvider>();
    final String? uid = authProvider.currentUser?.uid;
    final String fallbackEmail = authProvider.currentUser?.email ?? '';

    if (uid == null || uid.trim().isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: AppErrorWidget(
          message: 'Please sign in to view your profile.',
          onRetry: () => context.go(AppRoutes.login),
          retryLabel: 'Go to Login',
        ),
      );
    }

    final Map<String, dynamic> data = <String, dynamic>{
      'name': authProvider.currentUser?.name ?? '',
      'email': authProvider.currentUser?.email ?? fallbackEmail,
      'phone': authProvider.currentUser?.phone ?? '',
      'address': authProvider.currentUser?.address ?? '',
    };

    _syncControllers(
      uid: uid,
      data: data,
      fallbackEmail: fallbackEmail,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: _isSaving
                ? null
                : () {
                    setState(() {
                      _isEditing = !_isEditing;
                    });
                  },
            icon: Icon(
              _isEditing ? Icons.close : Icons.edit_outlined,
              size: 18,
            ),
            label: Text(_isEditing ? 'Cancel' : 'Edit'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                        _CardSection(
                          child: IgnorePointer(
                            ignoring: !_isEditing,
                            child: Column(
                              children: <Widget>[
                                FashionStoreTextField(
                                  controller: _nameController,
                                  label: 'Name',
                                  validator: (String? value) =>
                                      Validators.requiredField(
                                        value,
                                        fieldName: 'Name',
                                      ),
                                  textInputAction: TextInputAction.next,
                                  keyboardType: TextInputType.name,
                                  onFieldSubmitted: (_) {},
                                ),
                                const SizedBox(height: 12),
                                IgnorePointer(
                                  ignoring: true,
                                  child: Opacity(
                                    opacity: 0.8,
                                    child: FashionStoreTextField(
                                      controller: _emailController,
                                      label: 'Email',
                                      validator: Validators.email,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FashionStoreTextField(
                                  controller: _phoneController,
                                  label: 'Phone',
                                  validator: (String? value) =>
                                      Validators.requiredField(
                                        value,
                                        fieldName: 'Phone',
                                      ),
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 12),
                                FashionStoreTextField(
                                  controller: _addressController,
                                  label: 'Address',
                                  validator: (String? value) =>
                                      Validators.requiredField(
                                        value,
                                        fieldName: 'Address',
                                      ),
                                  textInputAction: TextInputAction.done,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _CardSection(
                          child: Column(
                            children: <Widget>[
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.receipt_long_outlined,
                                ),
                                title: const Text('My Orders'),
                                subtitle: const Text('View your order history'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.push(AppRoutes.orders),
                              ),
                              const Divider(color: AppColors.border),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.logout,
                                  color: AppColors.error,
                                ),
                                title: const Text('Logout'),
                                subtitle: const Text(
                                  'Sign out of your account',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () async {
                                  await context.read<AuthProvider>().signOut();
                                  if (!context.mounted) {
                                    return;
                                  }
                                  context.go(AppRoutes.login);
                                },
                              ),
                            ],
                          ),
                        ),
                        if (_isEditing) ...<Widget>[
                          const SizedBox(height: 16),
                          FashionStoreButton(
                            label: 'Save Profile',
                            icon: Icons.save_outlined,
                            isLoading: _isSaving,
                            onPressed: _isSaving
                                ? null
                                : () => _saveProfile(uid),
                          ),
                        ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardSection extends StatelessWidget {
  const _CardSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
