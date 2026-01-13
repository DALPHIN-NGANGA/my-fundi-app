import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:my_fundi/features/auth/providers/auth_provider.dart';
import 'package:my_fundi/features/fundi/models/fundi_profile.dart';
import 'package:my_fundi/features/fundi/services/fundi_service.dart';
import 'package:my_fundi/core/services/user_service.dart';
import 'package:my_fundi/core/theme/app_theme.dart';
import 'package:my_fundi/shared/widgets/empty_state_widget.dart';

class SavedFundisScreen extends StatefulWidget {
  const SavedFundisScreen({super.key});

  @override
  State<SavedFundisScreen> createState() => _SavedFundisScreenState();
}

class _SavedFundisScreenState extends State<SavedFundisScreen> {
  final _fundiService = FundiService();
  final _userService = UserService();
  bool _isLoading = true;
  List<FundiProfile> _savedFundis = [];

  @override
  void initState() {
    super.initState();
    _loadSavedFundis();
  }

  Future<void> _loadSavedFundis() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final ids = await _userService.getFavoriteFundiIds(user.uid);
    if (ids.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final List<FundiProfile> profiles = [];
    for (final id in ids) {
      final p = await _fundiService.getProfile(id);
      if (p != null) profiles.add(p);
    }

    if (mounted) {
      setState(() {
        _savedFundis = profiles;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Fundis')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savedFundis.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.favorite_border,
              title: 'No saved fundis yet',
              subtitle: 'Heart your favorite professionals to see them here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _savedFundis.length,
              itemBuilder: (context, index) {
                final fundi = _savedFundis[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: const CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.accentGreen,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      fundi.skills.isNotEmpty
                          ? fundi.skills.first
                          : 'Professional',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fundi.location),
                        if (fundi.rating > 0)
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(fundi.rating.toStringAsFixed(1)),
                            ],
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => context.push('/fundi/${fundi.uid}'),
                  ),
                );
              },
            ),
    );
  }
}
