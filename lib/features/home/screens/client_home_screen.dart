import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_fundi/features/fundi/models/fundi_profile.dart';
import 'package:my_fundi/features/fundi/services/fundi_service.dart';
import 'package:my_fundi/shared/widgets/empty_state_widget.dart';
import 'package:my_fundi/core/theme/app_theme.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final fundiService = FundiService();
  String? _filterSkill;
  String _searchLocation = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MY',
              style: TextStyle(fontSize: 12, color: AppTheme.accentGreen),
            ),
            Text(
              'Home Hub',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => context.push('/chats'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppTheme.secondaryDark,
              ),
              onChanged: (v) => setState(() => _searchLocation = v),
            ),
          ),

          // Services Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Services',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ServiceIcon(
                      icon: Icons.plumbing_outlined,
                      label: 'Plumbing',
                      onTap: () => setState(() => _filterSkill = 'Plumbing'),
                      isSelected: _filterSkill == 'Plumbing',
                    ),
                    _ServiceIcon(
                      icon: Icons.electrical_services_outlined,
                      label: 'Electrical',
                      onTap: () => setState(() => _filterSkill = 'Electrical'),
                      isSelected: _filterSkill == 'Electrical',
                    ),
                    _ServiceIcon(
                      icon: Icons.construction_outlined,
                      label: 'Carpentry',
                      onTap: () => setState(() => _filterSkill = 'Carpentry'),
                      isSelected: _filterSkill == 'Carpentry',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Verified Fundis
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Verified Fundis',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Fundis Grid
          Expanded(
            child: FutureBuilder<List<FundiProfile>>(
              future: fundiService.getAllFundis(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var fundis = snapshot.data!;

                // Filter
                if (_filterSkill != null) {
                  fundis = fundis
                      .where((f) => f.skills.contains(_filterSkill))
                      .toList();
                }
                if (_searchLocation.isNotEmpty) {
                  fundis = fundis
                      .where(
                        (f) => f.location.toLowerCase().contains(
                          _searchLocation.toLowerCase(),
                        ),
                      )
                      .toList();
                }

                if (fundis.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.person_off_outlined,
                    title: 'No Fundis found',
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: fundis.length,
                  itemBuilder: (context, index) {
                    final fundi = fundis[index];
                    return GestureDetector(
                      onTap: () => context.push('/fundi/${fundi.uid}'),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryDark,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar with rating badge
                            Stack(
                              children: [
                                const CircleAvatar(
                                  radius: 40,
                                  backgroundColor: AppTheme.accentGreen,
                                  child: Icon(
                                    Icons.person,
                                    size: 40,
                                    color: AppTheme.lightText,
                                  ),
                                ),
                                if (fundi.reviewCount > 0)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentGreen,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            size: 12,
                                            color: Colors.yellow,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            fundi.rating.toStringAsFixed(1),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              fundi.skills.isNotEmpty
                                  ? fundi.skills.first
                                  : 'Professional',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              fundi.location,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  const _ServiceIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.accentGreen : AppTheme.secondaryDark,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.lightText, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? AppTheme.accentGreen : AppTheme.lightText,
            ),
          ),
        ],
      ),
    );
  }
}
