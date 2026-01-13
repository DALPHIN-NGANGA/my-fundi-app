import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_fundi/features/auth/providers/auth_provider.dart';
import 'package:my_fundi/features/fundi/services/fundi_service.dart';
import 'package:my_fundi/features/fundi/models/fundi_profile.dart';
import 'package:my_fundi/core/services/storage_service.dart';
import 'package:my_fundi/shared/utils/ui_helpers.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fundiService = FundiService();
  final _storageService = StorageService();
  final _picker = ImagePicker();
  
  // Controllers
  final _locationController = TextEditingController();
  final _skillController = TextEditingController();
  final _phoneController = TextEditingController();
  final _instagramController = TextEditingController();
  final _facebookController = TextEditingController();
  final _linkedinController = TextEditingController();
  
  // State
  List<String> _skills = [];
  List<String> _portfolioUrls = [];
  List<String> _videoUrls = [];
  List<String> _certificateUrls = [];
  FundiProfile? _existingProfile;
  String _selectedCategory = 'General';
  
  final List<String> _categories = [
    'General',
    'Plumbing',
    'Electrical',
    'Carpentry',
    'Painting',
    'Cleaning',
    'Gardening',
    'Masonry',
    'Welding',
    'Mechanic',
    'Other'
  ];
  bool _isAvailable = true;
  bool _isLoading = false;
  bool _isInitialLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _pickAndUploadMedia({required bool isVideo}) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    try {
      final XFile? file = isVideo 
          ? await _picker.pickVideo(source: ImageSource.gallery)
          : await _picker.pickImage(source: ImageSource.gallery);
      
      if (file == null) return;

      setState(() => _isUploading = true);
      
      final url = await _storageService.uploadPortfolioMedia(
        userId: user.uid,
        file: File(file.path),
        isVideo: isVideo,
      );

      setState(() {
        if (isVideo) {
          _videoUrls.add(url);
        } else {
          _portfolioUrls.add(url);
        }
      });
      
      UIHelpers.showSuccess(context, isVideo ? 'Video uploaded!' : 'Image uploaded!');
    } catch (e) {
      UIHelpers.showError(context, 'Upload failed: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _removeImage(String url) async {
     setState(() {
       _portfolioUrls.remove(url);
     });
     // Optional: Delete from storage? For MVP keeping it simple.
  }

  Future<void> _loadProfile() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final profile = await _fundiService.getProfile(user.uid);
    if (profile != null) {
      if (mounted) {
        setState(() {
          _existingProfile = profile; // Store for preservation
          _locationController.text = profile.location;
          _skills = List.from(profile.skills);
          _portfolioUrls = List.from(profile.portfolioUrls);
          _videoUrls = List.from(profile.videoUrls);
          _isAvailable = profile.isAvailable;
          _selectedCategory = profile.category;
          _phoneController.text = profile.phoneNumber ?? '';
          _instagramController.text = profile.socialLinks['instagram'] ?? '';
          _facebookController.text = profile.socialLinks['facebook'] ?? '';
          _linkedinController.text = profile.socialLinks['linkedin'] ?? '';
          _certificateUrls = List.from(profile.certificateUrls);
        });
      }
    }
    if (mounted) {
      setState(() => _isInitialLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final profile = FundiProfile(
        uid: user.uid,
        skills: _skills,
        location: _locationController.text.trim(),
        category: _selectedCategory, // New field
        isAvailable: _isAvailable,
        // Preserve existing fields if loaded, else defaults
        rating: _existingProfile?.rating ?? 0.0, 
        reviewCount: _existingProfile?.reviewCount ?? 0,
        portfolioUrls: _portfolioUrls,
        videoUrls: _videoUrls,
        isVerified: _existingProfile?.isVerified ?? false,
        phoneNumber: _phoneController.text.trim(),
        socialLinks: {
          'instagram': _instagramController.text.trim(),
          'facebook': _facebookController.text.trim(),
          'linkedin': _linkedinController.text.trim(),
        },
        certificateUrls: _certificateUrls,
      );

      await _fundiService.createOrUpdateProfile(profile);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _addSkill() {
    final skill = _skillController.text.trim();
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _skillController.clear();
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  Future<void> _uploadCertificate() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    try {
      // Allow image picking for certificates for now
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() => _isUploading = true);
      
      final url = await _storageService.uploadPortfolioMedia(
        userId: user.uid,
        file: File(image.path),
        isVideo: false,
      );

      setState(() {
        _certificateUrls.add(url);
      });
      
      UIHelpers.showSuccess(context, 'Certificate uploaded!');
    } catch (e) {
      UIHelpers.showError(context, 'Upload failed: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Fundi Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Availability Switch
              SwitchListTile(
                title: const Text('Available for Jobs'),
                value: _isAvailable,
                onChanged: (val) => setState(() => _isAvailable = val),
              ),
              const Divider(),
              
              // Location
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Service Location',
                  hintText: 'e.g., Nairobi, Westlands',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) => v!.isEmpty ? 'Location required' : null,
              ),
              const SizedBox(height: 16),
              
              // Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Business Phone',
                  hintText: '+254...',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Skills Input
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _skillController,
                      decoration: const InputDecoration(
                        labelText: 'Add Skill',
                        hintText: 'e.g., Plumbing',
                      ),
                      onFieldSubmitted: (_) => _addSkill(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _addSkill,
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Skills Chips
              Wrap(
                spacing: 8,
                children: _skills.map((skill) {
                  return Chip(
                    label: Text(skill),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () => _removeSkill(skill),
                  );
                }).toList(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Portfolio Photos', style: TextStyle(fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: _isUploading ? null : () => _pickAndUploadMedia(isVideo: false),
                    icon: _isUploading 
                      ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)) 
                      : const Icon(Icons.add_a_photo),
                    label: const Text('Add Photo'),
                  ),
                ],
              ),
              if (_portfolioUrls.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _portfolioUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final url = _portfolioUrls[index];
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(url, width: 100, height: 100, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => _removeImage(url),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Videos Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Video Portfolio', style: TextStyle(fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: _isUploading ? null : () => _pickAndUploadMedia(isVideo: true),
                    icon: _isUploading 
                      ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)) 
                      : const Icon(Icons.videocam),
                    label: const Text('Add Video'),
                  ),
                ],
              ),
               if (_videoUrls.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _videoUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final url = _videoUrls[index];
                      return Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.black12,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(child: Icon(Icons.play_circle_fill, size: 40, color: Colors.white)),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => setState(() => _videoUrls.remove(url)),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 32),

              // Social Media Links
              const Text('Social Media (Optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _instagramController,
                decoration: const InputDecoration(
                  labelText: 'Instagram Username',
                  prefixIcon: Icon(Icons.baby_changing_station), // Placeholder icon
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _facebookController,
                decoration: const InputDecoration(
                  labelText: 'Facebook Username',
                  prefixIcon: Icon(Icons.facebook),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _linkedinController,
                decoration: const InputDecoration(
                  labelText: 'LinkedIn Profile URL',
                  prefixIcon: Icon(Icons.business),
                ),
              ),
              const SizedBox(height: 24),

              // Certificates Section (Verification)
               Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Verification Documents', style: TextStyle(fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: _isUploading ? null : _uploadCertificate,
                    icon: _isUploading 
                      ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)) 
                      : const Icon(Icons.upload_file),
                    label: const Text('Add Certificate'),
                  ),
                ],
              ),
               if (_certificateUrls.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _certificateUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final url = _certificateUrls[index];
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(url, width: 100, height: 100, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => setState(() => _certificateUrls.remove(url)),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text('SAVE PROFILE'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
