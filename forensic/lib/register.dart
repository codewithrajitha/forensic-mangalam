import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';

final RegExp nameRegex = RegExp(r'^[a-zA-Z ]+$');
final RegExp emailRegex =
RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
final RegExp phoneRegex = RegExp(r'^[6-9]\d{9}$');
final RegExp pinRegex = RegExp(r'^\d{6}$');
final RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9]+$');
final RegExp passwordRegex =
RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&]).{6,}$');

class UserRegisterPage extends StatefulWidget {
  const UserRegisterPage({super.key});

  @override
  State<UserRegisterPage> createState() => _UserRegisterPageState();
}

class _UserRegisterPageState extends State<UserRegisterPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final placeController = TextEditingController();
  final pinController = TextEditingController();
  final districtController = TextEditingController();
  final stateController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  String gender = "Male";
  File? imageFile;

  bool loading = false;

  static const Color primaryDark = Color(0xFF0A0E27);
  static const Color secondaryDark = Color(0xFF1A1F3A);
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentPurple = Color(0xFF8B5CF6);

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  /// DOB picker → minimum 18 years
  Future<void> pickDOB() async {
    DateTime today = DateTime.now();
    DateTime lastDate =
    DateTime(today.year - 18, today.month, today.day);

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: lastDate,
      firstDate: DateTime(1900),
      lastDate: lastDate,
    );

    if (picked != null) {
      dobController.text =
      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    if (imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');
      if (baseUrl == null) throw "Server URL not configured";

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/myapp/user_register_POST/'),
      );

      request.fields.addAll({
        'name': nameController.text,
        'email': emailController.text,
        'phone': phoneController.text,
        'gender': gender,
        'dob': dobController.text,
        'place': placeController.text,
        'pin': pinController.text,
        'district': districtController.text,
        'state': stateController.text,
        'username': usernameController.text,
        'password': passwordController.text,
      });

      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile!.path),
      );

      var response = await request.send();
      var res = await response.stream.bytesToString();
      var data = jsonDecode(res);

      if (data['status'] == 'success') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      } else {
        throw data['message'];
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Widget buildField(
      String label,
      TextEditingController controller, {
        bool obscureText = false,
        String? type,
        VoidCallback? onTap,
        bool readOnly = false,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: primaryDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accentCyan.withOpacity(0.2)),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            readOnly: readOnly,
            onTap: onTap,
            style: const TextStyle(color: Colors.white),
            validator: (v) {
              if (v == null || v.isEmpty) return "Required";

              switch (type) {
                case "name":
                  if (!nameRegex.hasMatch(v)) {
                    return "Only letters and spaces allowed";
                  }
                  break;
                case "email":
                  if (!emailRegex.hasMatch(v)) {
                    return "Enter valid email";
                  }
                  break;
                case "phone":
                  if (!phoneRegex.hasMatch(v)) {
                    return "Enter valid 10-digit phone";
                  }
                  break;
                case "pin":
                  if (!pinRegex.hasMatch(v)) {
                    return "PIN must be exactly 6 digits";
                  }
                  break;
                case "username":
                  if (!usernameRegex.hasMatch(v)) {
                    return "Letters & numbers only";
                  }
                  break;
                case "password":
                  if (!passwordRegex.hasMatch(v)) {
                    return "Must include letter, number & special character";
                  }
                  break;
              }
              return null;
            },
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(18),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: secondaryDark,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          const LinearGradient(
                            colors: [accentCyan, accentPurple],
                          ).createShader(bounds),
                      child: const Text(
                        "USER REGISTRATION",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    buildField("Name", nameController, type: "name"),
                    buildField("Email", emailController, type: "email"),
                    buildField("Phone", phoneController, type: "phone"),
                    buildField("Date of Birth", dobController,
                        readOnly: true, onTap: pickDOB),
                    buildField("Place", placeController),
                    buildField("Pin", pinController, type: "pin"), // ✅ PIN validation
                    buildField("District", districtController),
                    buildField("State", stateController),
                    buildField("Username", usernameController, type: "username"),
                    buildField("Password", passwordController,
                        obscureText: true, type: "password"),

                    const SizedBox(height: 10),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Gender",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: primaryDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: accentCyan.withOpacity(0.2)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child:SegmentedButton<String>(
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
                                return accentCyan;
                              }),
                              backgroundColor: MaterialStateProperty.resolveWith((states) {
                                if (states.contains(MaterialState.selected)) {
                                  return accentCyan;
                                }
                                return primaryDark;
                              }),
                              side: MaterialStateProperty.all(
                                BorderSide(color: accentCyan.withOpacity(0.3)),
                              ),
                              shape: MaterialStateProperty.all(
                                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              padding: MaterialStateProperty.all(
                                const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                              ),
                              textStyle: MaterialStateProperty.all(
                                const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    OutlinedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.image),
                      label: Text(
                        imageFile == null ? "Select Image" : "Image Selected",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: loading ? null : register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentCyan,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: loading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                          "REGISTER",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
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
}
