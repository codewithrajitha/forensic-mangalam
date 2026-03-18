import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'view_assigned_staff.dart';
import 'view_case_details.dart';
import 'view_evidence.dart';
import 'add_case_details.dart';
import 'edit_case.dart';

class ViewCasesPage extends StatefulWidget {
  const ViewCasesPage({super.key});

  @override
  State<ViewCasesPage> createState() => _ViewCasesPageState();
}

class _ViewCasesPageState extends State<ViewCasesPage> {
  List<Map<String, dynamic>> cases = [];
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
    _fetchCases();
  }

  Future<void> _fetchCases() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();
      final userId = prefs.getString('lid');

      if (baseUrl == null || userId == null) {
        throw Exception("Session expired - please login again");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_view_cases/'),
        body: {'user': userId},
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final List rawList = data['data'] ?? [];
        setState(() {
          cases = rawList.cast<Map<String, dynamic>>();
          isLoading = false;
        });
      } else {
        throw Exception(data['message'] ?? "Failed to load cases");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().split('\n').first;
        isLoading = false;
      });
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'closed':
        return Colors.green.shade700;
      case 'open':
        return Colors.orange.shade700;
      case 'pending':
        return violetPrimary;
      default:
        return Colors.blueGrey.shade600;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'closed':
        return Icons.check_circle_rounded;
      case 'open':
        return Icons.hourglass_empty_rounded;
      case 'pending':
        return Icons.pending_actions_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool small = false,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: small ? 16 : 18, color: color),
      label: Text(
        label,
        style: TextStyle(
          fontSize: small ? 13 : 14,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      backgroundColor: color.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      onPressed: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 14,
        vertical: small ? 6 : 8,
      ),
    );
  }

  Widget _buildCaseCard(Map<String, dynamic> c) {
    final status = c['status']?.toString() ?? 'Unknown';
    final statusColor = _getStatusColor(status);

    return Card(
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: violetSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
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
                        c['title']?.toString() ?? 'Untitled Case',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(status),
                              size: 16,
                              color: statusColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1, color: violetSoft),

            const SizedBox(height: 16),

            // Police Station
            Row(
              children: [
                Icon(Icons.local_police_outlined,
                    color: violetLight, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Police Station",
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c['police_station']?.toString() ?? '—',
                        style: const TextStyle(
                          fontSize: 15,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (c['description']?.toString().isNotEmpty == true) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.description_outlined,
                      color: violetLight, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      c['description'].toString().trim(),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: textPrimary,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 24),
            const Divider(height: 1, color: violetSoft),
            const SizedBox(height: 16),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildActionChip(
                  icon: Icons.visibility_outlined,
                  label: "View Details",
                  color: violetPrimary,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ViewCaseDetailsPage(
                          caseId: c['id'].toString(),
                        ),
                      ),
                    );
                  },
                ),
                _buildActionChip(
                  icon: Icons.edit_outlined,
                  label: "Edit Case",
                  color: Colors.blue.shade700,
                  onTap: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditCasePage(caseData: c),
                      ),
                    );
                    if (updated == true && mounted) _fetchCases();
                  },
                ),
                _buildActionChip(
                  icon: Icons.add_circle_outline_rounded,
                  label: "Add Details",
                  color: Colors.green.shade700,
                  onTap: () async {
                    final added = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddCaseDetailsPage(
                          caseId: c['id'].toString(),
                        ),
                      ),
                    );
                    if (added == true && mounted) _fetchCases();
                  },
                ),
                _buildActionChip(
                  icon: Icons.science_outlined,
                  label: "Evidence",
                  color: Colors.orange.shade700,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ViewEvidencePage(
                          caseId: c['id'].toString(),
                        ),
                      ),
                    );
                  },
                ),
                _buildActionChip(
                  icon: Icons.group_outlined,
                  label: "Assigned Staff",
                  color: Colors.teal.shade700,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ViewAssignedStaffPage(
                          crimeId: c['id'].toString(),
                        ),
                      ),
                    );
                  },
                ),
                _buildActionChip(
                  icon: Icons.delete_outline_rounded,
                  label: "Delete",
                  color: Colors.red.shade700,
                  onTap: () => _confirmDelete(c['id']),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(dynamic caseId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Case"),
        content: const Text(
          "This action cannot be undone.\nAre you sure you want to delete this case?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteCase(caseId);
            },
            child: Text(
              "Delete",
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCase(dynamic caseId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_delete_case/'),
        body: {'case_id': caseId.toString()},
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Case deleted successfully"),
            backgroundColor: Colors.green.shade700,
          ),
        );
        _fetchCases();
      } else {
        throw Exception(data['message'] ?? "Delete failed");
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text("My Cases"),
        backgroundColor: surface,
        foregroundColor: violetPrimary,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: isLoading ? null : _fetchCases,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: violetPrimary,
        onRefresh: _fetchCases,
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
                  onPressed: _fetchCases,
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
            : cases.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.folder_open_outlined,
                size: 80,
                color: violetSoft,
              ),
              const SizedBox(height: 16),
              Text(
                "No cases found",
                style: TextStyle(
                  fontSize: 18,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Create a new case to get started",
                style: TextStyle(color: textSecondary),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: cases.length,
          itemBuilder: (context, index) {
            return _buildCaseCard(cases[index]);
          },
        ),
      ),
    );
  }
}