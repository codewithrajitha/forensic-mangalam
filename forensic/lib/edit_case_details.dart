// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class EditCaseDetails extends StatefulWidget {
//   final Map caseData;
//   const EditCaseDetails({super.key, required this.caseData});
//
//   @override
//   State<EditCaseDetails> createState() => _EditCaseDetailsState();
// }
//
// class _EditCaseDetailsState extends State<EditCaseDetails> {
//   final _formKey = GlobalKey<FormState>();
//
//   late TextEditingController locationCtrl;
//   late TextEditingController incidentCtrl;
//   late TextEditingController individualCtrl;
//   late TextEditingController witnessCtrl;
//   late TextEditingController requestCtrl;
//   bool loading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     locationCtrl = TextEditingController(text: widget.caseData['location']);
//     incidentCtrl = TextEditingController(text: widget.caseData['incident']);
//     individualCtrl = TextEditingController(text: widget.caseData['individual']);
//     witnessCtrl = TextEditingController(text: widget.caseData['witness']);
//   }
//
//   Future<void> updateCase() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => loading = true);
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final baseUrl = prefs.getString('url');
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/myapp/user_edit_casedetails/'),
//         body: {
//           'case_id': widget.caseData['id'].toString(),
//           'location': locationCtrl.text,
//           'incident': incidentCtrl.text,
//           'individual': individualCtrl.text,
//           'witness': witnessCtrl.text,
//         },
//       );
//
//       final data = jsonDecode(response.body);
//
//       if (data['status'] == 'success') {
//         Navigator.pop(context, true);
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Case updated successfully"),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         throw data['message'];
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
//       );
//     } finally {
//       setState(() => loading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Edit Case")),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _field("Location", locationCtrl),
//               _field("Incident", incidentCtrl),
//               _field("Individual", individualCtrl),
//               _field("Witness", witnessCtrl),
//
//               const SizedBox(height: 20),
//
//               SizedBox(
//                 width: double.infinity,
//                 height: 45,
//                 child: ElevatedButton(
//                   onPressed: loading ? null : updateCase,
//                   child: loading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : const Text("Update Case"),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _field(String label, TextEditingController ctrl) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextFormField(
//         controller: ctrl,
//         validator: (v) => v!.isEmpty ? "Required" : null,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EditCaseDetails extends StatefulWidget {
  final Map caseData;

  const EditCaseDetails({super.key, required this.caseData});

  @override
  State<EditCaseDetails> createState() => _EditCaseDetailsState();
}

class _EditCaseDetailsState extends State<EditCaseDetails>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController locationCtrl;
  late TextEditingController incidentCtrl;
  late TextEditingController individualCtrl;
  late TextEditingController witnessCtrl;

  bool isLoading = false;

  // ─── White + Violet Theme ────────────────────────────────────────
  static const Color violetPrimary = Color(0xFF6A1B9A);
  static const Color violetLight = Color(0xFFAB47BC);
  static const Color violetSoft = Color(0xFFE1BEE7);
  static const Color background = Color(0xFFF9F6FC);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF555555);

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    locationCtrl = TextEditingController(text: widget.caseData['location']?.toString() ?? '');
    incidentCtrl = TextEditingController(text: widget.caseData['incident']?.toString() ?? '');
    individualCtrl = TextEditingController(text: widget.caseData['individual']?.toString() ?? '');
    witnessCtrl = TextEditingController(text: widget.caseData['witness']?.toString() ?? '');

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    locationCtrl.dispose();
    incidentCtrl.dispose();
    individualCtrl.dispose();
    witnessCtrl.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _updateCase() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();

      if (baseUrl == null || baseUrl.isEmpty) {
        throw Exception("Server URL not configured");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_edit_casedetails/'),
        body: {
          'case_id': widget.caseData['id']?.toString() ?? '',
          'location': locationCtrl.text.trim(),
          'incident': incidentCtrl.text.trim(),
          'individual': individualCtrl.text.trim(),
          'witness': witnessCtrl.text.trim(),
        },
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Case details updated successfully"),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception(data['message'] ?? "Update failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update: ${e.toString().split('\n').first}"),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        minLines: maxLines > 1 ? 3 : 1,
        textCapitalization: TextCapitalization.sentences,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'This field is required';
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text("Edit Case Details"),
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
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header / Info card
                Card(
                  elevation: 2,
                  shadowColor: violetPrimary.withOpacity(0.12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: violetSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.edit_note_rounded,
                            color: violetPrimary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Update Case Information",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Modify the details below and save changes",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Form fields
                _buildFormField(
                  label: "Location",
                  controller: locationCtrl,
                  icon: Icons.location_on_outlined,
                ),
                _buildFormField(
                  label: "Incident Details",
                  controller: incidentCtrl,
                  icon: Icons.warning_amber_outlined,
                  maxLines: 4,
                ),
                _buildFormField(
                  label: "Individual Involved",
                  controller: individualCtrl,
                  icon: Icons.person_outline_rounded,
                  maxLines: 3,
                ),
                _buildFormField(
                  label: "Witness(es)",
                  controller: witnessCtrl,
                  icon: Icons.groups_outlined,
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                // Info note
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: violetSoft.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: violetPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Please review all fields carefully before saving. All fields are required.",
                          style: TextStyle(
                            fontSize: 13,
                            color: textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: isLoading ? null : _updateCase,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      isLoading ? "Saving..." : "Save Changes",
                      style: const TextStyle(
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
      ),
    );
  }
}