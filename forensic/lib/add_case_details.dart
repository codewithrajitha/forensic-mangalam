import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddCaseDetailsPage extends StatefulWidget {
  final String caseId;

  const AddCaseDetailsPage({
    super.key,
    required this.caseId,
  });

  @override
  State<AddCaseDetailsPage> createState() => _AddCaseDetailsPageState();
}

class _AddCaseDetailsPageState extends State<AddCaseDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  final _locationCtrl = TextEditingController();
  final _incidentCtrl = TextEditingController();
  final _individualCtrl = TextEditingController();
  final _witnessCtrl = TextEditingController();

  File? _image;
  bool _isSubmitting = false;

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        // You can also allow: maxWidth: 1200, maxHeight: 1200, imageQuality: 85
      );

      if (picked != null && mounted) {
        setState(() => _image = File(picked.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't pick image: $e")),
        );
      }
    }
  }

  void _removeImage() {
    setState(() => _image = null);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url') ?? 'http://your-default-url.com';

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/myapp/user_add_case_details/'),
      );

      request.fields.addAll({
        'case_id': widget.caseId,
        'location': _locationCtrl.text.trim(),
        'incident': _incidentCtrl.text.trim(),
        'individual': _individualCtrl.text.trim(),
        'witness': _witnessCtrl.text.trim(),
      });

      if (_image != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', _image!.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;

      if (response.statusCode == 200 && response.body.contains("success")) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Case details added successfully"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to submit • ${response.statusCode}\n${response.body.substring(0, 120)}...",
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: ${e.toString().split('\n').first}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _incidentCtrl.dispose();
    _individualCtrl.dispose();
    _witnessCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Case Details"),
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─── Card-like section ───────────────────────────────
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Incident Information",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          label: "Location",
                          controller: _locationCtrl,
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          label: "Incident Details",
                          controller: _incidentCtrl,
                          maxLines: 4,
                          icon: Icons.description_outlined,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "People Involved",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          label: "Individual Details",
                          controller: _individualCtrl,
                          maxLines: 3,
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          label: "Witness(es)",
                          controller: _witnessCtrl,
                          maxLines: 3,
                          icon: Icons.groups_outlined,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ─── Image Picker Section ─────────────────────────────
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Evidence Photo",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _isSubmitting ? null : _pickImage,
                                icon: const Icon(Icons.add_photo_alternate_outlined),
                                label: const Text("Choose Photo"),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (_image != null) ...[
                          const SizedBox(height: 16),
                          Stack(
                            alignment: Alignment.topRight,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _image!,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: IconButton.filled(
                                  onPressed: _isSubmitting ? null : _removeImage,
                                  icon: const Icon(Icons.close),
                                  color: Colors.white,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ─── Submit Button ────────────────────────────────────
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _isSubmitting ? "Submitting..." : "Submit Case Details",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      minLines: maxLines == 1 ? 1 : 3,
      textCapitalization:
      maxLines > 1 ? TextCapitalization.sentences : TextCapitalization.none,
      validator: (v) => (v?.trim().isEmpty ?? true) ? "This field is required" : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.secondaryContainer,
      ),
    );
  }
}