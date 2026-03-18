import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'edit_profile.dart';

class ViewProfilePage extends StatefulWidget {
  const ViewProfilePage({super.key});

  @override
  State<ViewProfilePage> createState() => _ViewProfilePageState();
}

class _ViewProfilePageState extends State<ViewProfilePage> {
  Map<String, dynamic>? profile;
  bool isLoading = true;
  String? errorMessage;

  // ─── White + Violet Theme ────────────────────────────────────────
  static const Color violetPrimary = Color(0xFF6A1B9A);
  static const Color violetLight = Color(0xFFAB47BC);
  static const Color violetSoft = Color(0xFFE1BEE7);
  static const Color background = Color(0xFFF9F6FC);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF555555);

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();
      final uid = prefs.getString('lid');

      if (baseUrl == null || uid == null) {
        throw Exception("Session expired - please login again");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_view_profile/'),
        body: {'uid': uid},
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final userData = data['data'] as Map<String, dynamic>? ?? {};

        if (userData['image'] != null && userData['image'].toString().isNotEmpty) {
          userData['image_url'] = "$baseUrl${userData['image']}";
        } else {
          userData['image_url'] = null;
        }

        setState(() {
          profile = userData;
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load profile");
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString().split('\n').first;
          isLoading = false;
        });
      }
    }
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String? value,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: violetSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: iconColor ?? violetLight,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? '—',
                  style: const TextStyle(
                    fontSize: 15,
                    color: textPrimary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: surface,
        foregroundColor: violetPrimary,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: isLoading ? null : _fetchProfile,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: violetPrimary,
        onRefresh: _fetchProfile,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: _fetchProfile,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: violetPrimary,
                    side: BorderSide(color: violetPrimary),
                  ),
                ),
              ],
            ),
          ),
        )
            : profile == null || profile!.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_off_outlined,
                size: 80,
                color: violetSoft,
              ),
              const SizedBox(height: 16),
              Text(
                "No profile data available",
                style: TextStyle(
                  fontSize: 18,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          child: Column(
            children: [
              // Profile Header Card
              Card(
                elevation: 3,
                shadowColor: violetPrimary.withOpacity(0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [violetPrimary, violetLight],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                          CircleAvatar(
                            radius: 64,
                            backgroundColor: surface,
                            backgroundImage: profile!['image_url'] != null
                                ? NetworkImage(profile!['image_url'])
                                : null,
                            child: profile!['image_url'] == null
                                ? Icon(
                              Icons.person_rounded,
                              size: 64,
                              color: violetPrimary,
                            )
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        profile!['name']?.toString() ?? "User",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 18,
                            color: violetLight,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              profile!['email']?.toString() ?? "—",
                              style: TextStyle(
                                fontSize: 15,
                                color: textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Personal Information
              Card(
                elevation: 2,
                shadowColor: violetPrimary.withOpacity(0.12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Personal Information",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.wc_rounded,
                        label: "Gender",
                        value: profile!['gender']?.toString(),
                        iconColor: Colors.pink.shade600,
                      ),
                      _buildInfoRow(
                        icon: Icons.cake_outlined,
                        label: "Date of Birth",
                        value: profile!['dob']?.toString(),
                        iconColor: Colors.orange.shade700,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Contact Information
              Card(
                elevation: 2,
                shadowColor: violetPrimary.withOpacity(0.12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Contact Information",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.phone_outlined,
                        label: "Mobile Number",
                        value: profile!['phone']?.toString(),
                        iconColor: Colors.blue.shade700,
                      ),
                      _buildInfoRow(
                        icon: Icons.email_outlined,
                        label: "Email Address",
                        value: profile!['email']?.toString(),
                        iconColor: violetPrimary,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Address Information
              Card(
                elevation: 2,
                shadowColor: violetPrimary.withOpacity(0.12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Address Details",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.home_outlined,
                        label: "Place / City",
                        value: profile!['place']?.toString(),
                        iconColor: Colors.teal.shade600,
                      ),
                      _buildInfoRow(
                        icon: Icons.pin_drop_outlined,
                        label: "PIN Code",
                        value: profile!['pin']?.toString(),
                        iconColor: violetPrimary,
                      ),
                      _buildInfoRow(
                        icon: Icons.location_city_outlined,
                        label: "District",
                        value: profile!['district']?.toString(),
                        iconColor: Colors.indigo.shade600,
                      ),
                      _buildInfoRow(
                        icon: Icons.map_outlined,
                        label: "State",
                        value: profile!['state']?.toString(),
                        iconColor: Colors.deepPurple.shade600,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Edit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfilePage(profile: profile!),
                      ),
                    );
                    if (updated == true && mounted) {
                      _fetchProfile();
                    }
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text(
                    "Edit Profile",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: violetPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}