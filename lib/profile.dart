import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  String? userEmail;
  String? userImageUrl; // URL for CircleAvatar
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  /// Fetch current user's data from users table
  Future<void> fetchUserData() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      final data = await supabase
          .from('users')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (data != null && data is Map<String, dynamic>) {
        setState(() {
          userEmail = data['email'] as String?;
          userImageUrl = data['image_url'] as String?;
        });
      }
    } catch (e) {
      debugPrint("Error fetching user data: $e");
    }
  }

  /// Pick image from gallery or camera and upload
  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();

    // Let user choose gallery or camera
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;

    setState(() => isLoading = true);

    try {
      final file = File(pickedFile.path);
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      final ext = pickedFile.path.split('.').last;
      final fileName = '$userId.$ext';

      // Upload file to Storage (replace if exists)
      await supabase.storage
          .from('avatars')
          .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

      // Generate a signed URL for private bucket (or use getPublicUrl for public)
      final bucket = supabase.storage.from('avatars');
      final imageUrl = await bucket.createSignedUrl(fileName, 60 * 60); // 1 hour

      // Update users table with image URL
      await supabase
          .from('users')
          .update({'image_url': imageUrl})
          .eq('user_id', userId);

      // Refresh UI immediately
      setState(() => userImageUrl = imageUrl);
    } catch (e) {
      debugPrint("Error uploading image: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: (userImageUrl != null && userImageUrl!.isNotEmpty)
                        ? NetworkImage(userImageUrl!)
                        : null,
                    child: (userImageUrl == null || userImageUrl!.isEmpty)
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  Positioned(
                    child: GestureDetector(
                      onTap: pickAndUploadImage,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.blue,
                        child: isLoading
                            ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.edit, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                userEmail ?? "Loading...",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text("Tap the edit icon to change profile picture")
            ],
          ),
        ),
      ),
    );
  }
}
