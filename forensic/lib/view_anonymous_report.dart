import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'add_anonymous_report.dart';
import 'edit_anonymous_repot.dart';

class ViewReportsPage extends StatefulWidget {
  const ViewReportsPage({super.key});

  @override
  State<ViewReportsPage> createState() => _ViewReportsPageState();
}

class _ViewReportsPageState extends State<ViewReportsPage> {
  List<Map<String, dynamic>> reports = [];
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
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();

      if (baseUrl == null || baseUrl.isEmpty) {
        throw Exception("Server URL not configured");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_view_anonymous_reports/'),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      setState(() {
        final List rawList = data['data'] ?? [];
        reports = rawList.cast<Map<String, dynamic>>();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().split('\n').first;
        isLoading = false;
      });
    }
  }

  Future<void> _deleteReport(String? reportId) async {
    if (reportId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();

      final res = await http.post(
        Uri.parse('$baseUrl/myapp/user_delete_anonymous_report/'),
        body: {'report_id': reportId},
      );

      final data = jsonDecode(res.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Report deleted successfully"),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchReports();
      } else {
        throw Exception(data['message'] ?? "Delete failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to delete: $e"),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _confirmDelete(String reportId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Report"),
        content: const Text(
          "This action cannot be undone.\nAre you sure you want to delete this anonymous report?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteReport(reportId);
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

  Widget _buildReportCard(Map<String, dynamic> report) {
    final id = report['id']?.toString();
    final title = report['Title']?.toString().trim() ?? 'Untitled Report';
    final description = report['Description']?.toString().trim() ?? 'No description';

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
                    Icons.report_problem_outlined,
                    color: violetPrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: violetSoft),
            const SizedBox(height: 16),

            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: textPrimary,
              ),
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 24),
            const Divider(height: 1, color: violetSoft),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final edited = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditReportPage(reportData: report),
                      ),
                    );
                    if (edited == true && mounted) {
                      _fetchReports();
                    }
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text("Edit"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: violetPrimary,
                    side: BorderSide(color: violetPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  onPressed: () => _confirmDelete(id!),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text("Anonymous Reports"),
        backgroundColor: surface,
        foregroundColor: violetPrimary,
        elevation: 1,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddReportPage()),
          );
          if (added == true && mounted) {
            _fetchReports();
          }
        },
        backgroundColor: violetPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("New Report"),
      ),
      body: RefreshIndicator(
        color: violetPrimary,
        onRefresh: _fetchReports,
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
                  onPressed: _fetchReports,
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
            : reports.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.report_off_outlined,
                size: 80,
                color: violetSoft,
              ),
              const SizedBox(height: 16),
              Text(
                "No anonymous reports yet",
                style: TextStyle(
                  fontSize: 18,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: reports.length,
          itemBuilder: (context, index) {
            return _buildReportCard(reports[index]);
          },
        ),
      ),
    );
  }
}