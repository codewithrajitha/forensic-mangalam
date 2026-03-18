// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'edit_case.dart';
// import 'edit_case_details.dart';
//
// class ViewCaseDetailsPage extends StatefulWidget {
//   final String caseId;
//   const ViewCaseDetailsPage({super.key, required this.caseId});
//
//   @override
//   State<ViewCaseDetailsPage> createState() => _ViewCaseDetailsPageState();
// }
//
// class _ViewCaseDetailsPageState extends State<ViewCaseDetailsPage> {
//   List details = [];
//   bool loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchDetails();
//   }
//
//   Future<void> fetchDetails() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final baseUrl = prefs.getString('url');
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/myapp/user_view_case_details/'),
//         body: {
//           'case_id': widget.caseId,
//         },
//       );
//
//       final data = jsonDecode(response.body);
//
//       setState(() {
//         details = data['data'] ?? [];
//         loading = false;
//       });
//     } catch (e) {
//       setState(() => loading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(e.toString()),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   Future<void> deleteCase(String id) async {
//     final prefs = await SharedPreferences.getInstance();
//     final baseUrl = prefs.getString('url');
//
//     await http.post(
//       Uri.parse('$baseUrl/myapp/user_delete_casedetails/'),
//       body: {'case_id': id},
//     );
//
//     fetchDetails(); // refresh list
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Case Details"),
//       ),
//       body: loading
//           ? const Center(child: CircularProgressIndicator())
//           : details.isEmpty
//           ? const Center(
//         child: Text(
//           "No case details found",
//           style: TextStyle(fontSize: 16),
//         ),
//       )
//           : ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: details.length,
//         itemBuilder: (context, index) {
//           final d = details[index];
//
//           return Card(
//             elevation: 4,
//             margin: const EdgeInsets.only(bottom: 12),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(14),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Location: ${d['location']}",
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text("Incident: ${d['incident']}"),
//                   Text("Individual: ${d['individual']}"),
//                   Text("Witness: ${d['witness']}"),
//                   Text("Date: ${d['date']}"),
//
//                   const SizedBox(height: 10),
//
//                   if (d['image'] != null && d['image'] != "")
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(10),
//                       child: Image.network(
//                         d['image'],
//                         height: 180,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//
//                   const SizedBox(height: 12),
//
//                   /// 🔹 ACTION BUTTONS (NO OVERFLOW)
//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           icon: const Icon(Icons.edit, size: 18),
//                           label: const Text("Edit"),
//                           onPressed: () async {
//                             final updated = await Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => EditCaseDetails(caseData: d),
//                               ),
//                             );
//
//                             if (updated == true) {
//                               fetchDetails();
//                             }
//                           },
//
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           icon: const Icon(Icons.delete, size: 18),
//                           label: const Text("Delete"),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.red,
//                           ),
//                           onPressed: () {
//                             showDialog(
//                               context: context,
//                               builder: (_) => AlertDialog(
//                                 title: const Text("Confirm Delete"),
//                                 content: const Text(
//                                     "Are you sure you want to delete this case?"),
//                                 actions: [
//                                   TextButton(
//                                     onPressed: () =>
//                                         Navigator.pop(context),
//                                     child: const Text("Cancel"),
//                                   ),
//                                   TextButton(
//                                     onPressed: () {
//                                       Navigator.pop(context);
//                                       deleteCase(d['id'].toString());
//                                     },
//                                     child: const Text(
//                                       "Delete",
//                                       style:
//                                       TextStyle(color: Colors.red),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'edit_case_details.dart';

class ViewCaseDetailsPage extends StatefulWidget {
  final String caseId;

  const ViewCaseDetailsPage({super.key, required this.caseId});

  @override
  State<ViewCaseDetailsPage> createState() => _ViewCaseDetailsPageState();
}

class _ViewCaseDetailsPageState extends State<ViewCaseDetailsPage>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> details = [];
  bool isLoading = true;
  String? errorMessage;

  // ─── White + Violet Theme ────────────────────────────────────────
  static const Color violetPrimary = Color(0xFF6A1B9A);     // Main violet
  static const Color violetLight = Color(0xFFAB47BC);       // Lighter accent
  static const Color violetSoft = Color(0xFFE1BEE7);        // Very light bg
  static const Color surfaceWhite = Colors.white;
  static const Color background = Color(0xFFF9F6FC);        // Slight violet tint
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF555555);

  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fetchDetails();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();

      if (baseUrl == null || baseUrl.isEmpty) {
        throw Exception("Server URL not set");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_view_case_details/'),
        body: {'case_id': widget.caseId},
      );

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception("Server error • ${response.statusCode}");
      }

      final data = jsonDecode(response.body);
      setState(() {
        details = (data['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        isLoading = false;
      });

      _fadeController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().split('\n').first;
        isLoading = false;
      });
    }
  }

  Future<void> _deleteDetail(String? detailId) async {
    if (detailId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();

      final res = await http.post(
        Uri.parse('$baseUrl/myapp/user_delete_casedetails/'),
        body: {'case_id': detailId}, // assuming backend uses case_id or detail id
      );

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Detail deleted successfully"),
            backgroundColor: Colors.green.shade700,
          ),
        );
        _fetchDetails();
      } else {
        throw Exception("Delete failed • ${res.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to delete: $e"),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String? value,
    required Color accentColor,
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
            child: Icon(icon, size: 20, color: accentColor),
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

  Widget _buildDetailCard(Map<String, dynamic> detail, int index) {
    final hasImage = detail['image']?.toString().isNotEmpty == true;
    final id = detail['id']?.toString();

    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _fadeController,
        curve: Interval(
          0.1 * index / details.length.clamp(1, 5),
          1.0,
          curve: Curves.easeOut,
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shadowColor: violetPrimary.withOpacity(0.12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: violetSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.description_rounded,
                      color: violetPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Case Detail #${index + 1}",
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          detail['date']?.toString() ?? '—',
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
              const SizedBox(height: 20),
              const Divider(height: 1, color: violetSoft),

              const SizedBox(height: 20),

              _buildInfoRow(
                icon: Icons.location_on_outlined,
                label: "Location",
                value: detail['location']?.toString(),
                accentColor: Colors.orange.shade700,
              ),
              _buildInfoRow(
                icon: Icons.warning_amber_rounded,
                label: "Incident Details",
                value: detail['incident']?.toString(),
                accentColor: Colors.red.shade700,
              ),
              _buildInfoRow(
                icon: Icons.person_outline_rounded,
                label: "Individual Involved",
                value: detail['individual']?.toString(),
                accentColor: Colors.pink.shade600,
              ),
              _buildInfoRow(
                icon: Icons.groups_outlined,
                label: "Witness",
                value: detail['witness']?.toString(),
                accentColor: Colors.green.shade700,
              ),

              if (hasImage) ...[
                const SizedBox(height: 24),
                Text(
                  "Attached Evidence Photo",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    detail['image'],
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 180,
                        color: violetSoft.withOpacity(0.4),
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 180,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const Divider(height: 1, color: violetSoft),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditCaseDetails(caseData: detail),
                          ),
                        );
                        if (updated == true && mounted) {
                          _fetchDetails();
                        }
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text("Edit"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: violetPrimary,
                        side: BorderSide(color: violetPrimary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: const Text("Delete Detail"),
                          content: const Text(
                            "This action cannot be undone. Delete this case detail?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _deleteDetail(id);
                              },
                              child: Text(
                                "Delete",
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ],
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
        title: const Text("Case Details"),
        backgroundColor: surfaceWhite,
        foregroundColor: violetPrimary,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: isLoading ? null : _fetchDetails,
          ),
        ],
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: violetPrimary),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _fetchDetails,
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
          : details.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 80,
              color: violetSoft,
            ),
            const SizedBox(height: 16),
            Text(
              "No case details found",
              style: TextStyle(
                fontSize: 18,
                color: textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        color: violetPrimary,
        onRefresh: _fetchDetails,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: details.length,
          itemBuilder: (context, index) {
            return _buildDetailCard(details[index], index);
          },
        ),
      ),
    );
  }
}