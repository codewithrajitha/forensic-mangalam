import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

final RegExp nameRegex = RegExp(r'^[a-zA-Z ]+$');
final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
final RegExp phoneRegex = RegExp(r'^[6-9]\d{9}$');
final RegExp pinRegex = RegExp(r'^\d{6}$');

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> profile;

  const EditProfilePage({super.key, required this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController dobController;
  late TextEditingController placeController;
  late TextEditingController pinController;
  late TextEditingController districtController;
  late TextEditingController stateController;

  String gender = "Male";
  File? imageFile;
  bool isLoading = false;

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
    final p = widget.profile;

    nameController = TextEditingController(text: p['name']?.toString() ?? '');
    emailController = TextEditingController(text: p['email']?.toString() ?? '');
    phoneController = TextEditingController(text: p['phone']?.toString() ?? '');
    dobController = TextEditingController(text: p['dob']?.toString() ?? '');
    placeController = TextEditingController(text: p['place']?.toString() ?? '');
    pinController = TextEditingController(text: p['pin']?.toString() ?? '');
    districtController = TextEditingController(text: p['district']?.toString() ?? '');
    stateController = TextEditingController(text: p['state']?.toString() ?? '');

    gender = p['gender']?.toString() ?? "Male";
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    placeController.dispose();
    pinController.dispose();
    districtController.dispose();
    stateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked != null && mounted) {
        setState(() => imageFile = File(picked.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to pick image: $e")),
        );
      }
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();
      final uid = prefs.getString('lid');

      if (baseUrl == null || uid == null) {
        throw Exception("Session expired - please login again");
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/myapp/user_edit_profile/'),
      );

      request.fields.addAll({
        'uid': uid,
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'dob': dobController.text.trim(),
        'place': placeController.text.trim(),
        'pin': pinController.text.trim(),
        'district': districtController.text.trim(),
        'state': stateController.text.trim(),
        'gender': gender,
      });

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile!.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Profile updated successfully"),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception(data['message'] ?? "Update failed");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to update profile: $e"),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? validatorType,
    bool isDate = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        readOnly: isDate,
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required';
          }
          switch (validatorType) {
            case 'name':
              if (!nameRegex.hasMatch(value)) {
                return 'Only letters and spaces allowed';
              }
              break;
            case 'email':
              if (!emailRegex.hasMatch(value)) {
                return 'Enter a valid email address';
              }
              break;
            case 'phone':
              if (!phoneRegex.hasMatch(value)) {
                return 'Enter a valid 10-digit mobile number';
              }
              break;
            case 'pin':
              if (!pinRegex.hasMatch(value)) {
                return 'PIN must be exactly 6 digits';
              }
              break;
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: textSecondary),
          prefixIcon: Icon(icon, color: violetLight),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: violetSoft),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: violetSoft),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: violetPrimary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red.shade400),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: surface,
        foregroundColor: violetPrimary,
        elevation: 1,
        actions: [
          if (isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: violetPrimary,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Picture
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: violetSoft,
                      backgroundImage: imageFile != null
                          ? FileImage(imageFile!)
                          : (widget.profile['image_url'] != null
                          ? NetworkImage(widget.profile['image_url'])
                          : null) as ImageProvider?,
                      child: imageFile == null && widget.profile['image_url'] == null
                          ? Icon(Icons.person_rounded, size: 60, color: violetPrimary)
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: violetPrimary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Form Fields
              _buildTextField(
                label: "Full Name",
                controller: nameController,
                icon: Icons.person_outline_rounded,
                validatorType: 'name',
              ),
              _buildTextField(
                label: "Email Address",
                controller: emailController,
                icon: Icons.email_outlined,
                validatorType: 'email',
              ),
              _buildTextField(
                label: "Mobile Number",
                controller: phoneController,
                icon: Icons.phone_outlined,
                validatorType: 'phone',
              ),
              _buildTextField(
                label: "Date of Birth",
                controller: dobController,
                icon: Icons.calendar_today_outlined,
                isDate: true, // you can add date picker later
              ),
              _buildTextField(
                label: "Place / City",
                controller: placeController,
                icon: Icons.location_city_rounded,
              ),
              _buildTextField(
                label: "PIN Code",
                controller: pinController,
                icon: Icons.pin_rounded,
                validatorType: 'pin',
              ),
              _buildTextField(
                label: "District",
                controller: districtController,
                icon: Icons.map_outlined,
              ),
              _buildTextField(
                label: "State",
                controller: stateController,
                icon: Icons.public_rounded,
              ),

              const SizedBox(height: 24),

              // Gender Selection
              Text(
                "Gender",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: "Male", label: Text("Male")),
                  ButtonSegment(value: "Female", label: Text("Female")),
                  ButtonSegment(value: "Other", label: Text("Other")),
                ],
                selected: {gender},
                onSelectionChanged: (newSelection) {
                  setState(() => gender = newSelection.first);
                },
                style: ButtonStyle(
                  foregroundColor: MaterialStateProperty.resolveWith((states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.white;
                    }
                    return violetPrimary;
                  }),
                  backgroundColor: MaterialStateProperty.resolveWith((states) {
                    if (states.contains(MaterialState.selected)) {
                      return violetPrimary;
                    }
                    return violetSoft.withOpacity(0.3);
                  }),
                  side: MaterialStateProperty.all(
                    BorderSide(color: violetSoft),
                  ),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Update Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: isLoading ? null : _updateProfile,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(
                    isLoading ? "Updating..." : "Update Profile",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: violetPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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