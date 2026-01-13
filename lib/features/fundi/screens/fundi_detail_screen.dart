import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:my_fundi/features/auth/providers/auth_provider.dart';
import 'package:my_fundi/features/fundi/models/fundi_profile.dart';
import 'package:my_fundi/features/fundi/services/fundi_service.dart';
import 'package:my_fundi/features/chat/services/chat_service.dart';
import 'package:my_fundi/features/reviews/widgets/review_list_widget.dart';
import 'package:my_fundi/core/theme/app_theme.dart';
import 'package:my_fundi/core/services/user_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FundiDetailScreen extends StatefulWidget {
  final String fundiId;
  const FundiDetailScreen({super.key, required this.fundiId});

  @override
  State<FundiDetailScreen> createState() => _FundiDetailScreenState();
}

class _FundiDetailScreenState extends State<FundiDetailScreen> {
  FundiProfile? _profile;
  bool _isLoading = true;
  bool _isFavorite = false;
  final _userService = UserService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      final isFav = await _userService.isFavorite(user.uid, widget.fundiId);
      if (mounted) setState(() => _isFavorite = isFav);
    }
  }

  Future<void> _toggleFavorite() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _isFavorite = !_isFavorite);
    try {
      await _userService.toggleFavorite(user.uid, widget.fundiId);
    } catch (e) {
      // Revert if failed
      if (mounted) setState(() => _isFavorite = !_isFavorite);
    }
  }

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final uri = Uri.parse(urlString.startsWith('http') ? urlString : 'https://$urlString');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _makeCall() async {
    if (_profile?.phoneNumber != null && _profile!.phoneNumber!.isNotEmpty) {
      final uri = Uri.parse('tel:${_profile!.phoneNumber}');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } else {
       if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No phone number available')));
    }
  }

  Future<void> _loadProfile() async {
    final profile = await FundiService().getProfile(widget.fundiId);
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Fundi not found')),
      );
    }

    final p = _profile!;

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('Fundi Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Section
            Container(
              color: AppTheme.secondaryDark,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Avatar
                  const CircleAvatar(
                    radius: 60,
                    backgroundColor: AppTheme.accentGreen,
                    child: Icon(Icons.person, size: 60, color: AppTheme.lightText),
                  ),
                  const SizedBox(height: 16),
                  
                  // Name / Primary Skill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        p.skills.isNotEmpty ? '${p.skills.first} Professional' : 'Professional',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (p.isVerified)
                        const Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Icon(Icons.verified, color: Colors.blue, size: 24),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  // Location
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey, size: 16),
                      const SizedBox(width: 4),
                      Text(p.location, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stats row
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(p.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.lightText)),
                            ],
                          ),
                          Text('${p.reviewCount} Reviews', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      Container(height: 30, width: 1, color: Colors.grey),
                      Column(
                        children: [
                          Text(p.isAvailable ? 'Available' : 'Busy', 
                            style: TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.bold, 
                              color: p.isAvailable ? Colors.green : Colors.red
                            )
                          ),
                          const Text('Status', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  
                  // Social Icons
                   Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (p.socialLinks['instagram']?.isNotEmpty ?? false)
                          IconButton(
                            icon: const FaIcon(FontAwesomeIcons.instagram, color: Colors.pinkAccent),
                            onPressed: () => _launchUrl('https://instagram.com/${p.socialLinks['instagram']}'),
                          ),
                        if (p.socialLinks['facebook']?.isNotEmpty ?? false)
                          IconButton(
                            icon: const FaIcon(FontAwesomeIcons.facebook, color: Colors.blue),
                            onPressed: () => _launchUrl('https://facebook.com/${p.socialLinks['facebook']}'),
                          ),
                         if (p.socialLinks['linkedin']?.isNotEmpty ?? false)
                          IconButton(
                            icon: const FaIcon(FontAwesomeIcons.linkedin, color: Colors.blueAccent),
                            onPressed: () => _launchUrl(p.socialLinks['linkedin']!),
                          ),
                      ],
                    ),
                ],
              ),
            ),

            // Skills Section
            if (p.skills.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Skills',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: p.skills.map((skill) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryDark,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.accentGreen),
                          ),
                          child: Text(skill),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

            // Portfolio Section
              if (p.portfolioUrls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Portfolio',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: p.portfolioUrls.length,
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            p.portfolioUrls[index],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppTheme.secondaryDark,
                              child: const Icon(Icons.broken_image, color: Colors.grey),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

            // Video Portfolio Section
            if (p.videoUrls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Video Portfolio',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: p.videoUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          // Placeholder thumbnail for video
                          return Container(
                            width: 160,
                            decoration: BoxDecoration(
                              color: Colors.black12,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(Icons.play_circle_fill, size: 48, color: Colors.white),
                                Positioned(
                                  bottom: 8,
                                  child: Text('Video ${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            // Certificates Section
            if (p.certificateUrls.isNotEmpty)
               Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     const Row(
                      children: [
                        Icon(Icons.workspace_premium, color: AppTheme.accentGreen),
                        SizedBox(width: 8),
                        Text(
                          'Verified Certificates',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 150,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: p.certificateUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(p.certificateUrls[index], width: 120, fit: BoxFit.cover),
                          );
                        },
                      ),
                    ),
                  ],
                ),
               ),

            // Reviews Section
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reviews',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                ],
              ),
            ),
            ReviewListWidget(fundiId: widget.fundiId),

            const SizedBox(height: 90), // Space for bottom buttons
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppTheme.secondaryDark,
          border: Border(top: BorderSide(color: Colors.grey, width: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _makeCall,
                icon: const Icon(Icons.phone, color: Colors.green),
                label: const Text('CALL', style: TextStyle(color: Colors.green)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.green),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final user = context.read<AuthProvider>().user;
                  if (user != null) {
                    final chatId = await ChatService().startChat(user.uid, widget.fundiId);
                    if (context.mounted) context.push('/chat/$chatId');
                  }
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('CHAT'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () => context.push('/book/${widget.fundiId}'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('REQUEST BOOKING'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
