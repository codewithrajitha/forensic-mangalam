import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'chat_with_staff.dart';

class ViewAssignedStaffPage extends StatefulWidget {
  final String crimeId;

  const ViewAssignedStaffPage({
    super.key,
    required this.crimeId,
  });

  @override
  State<ViewAssignedStaffPage> createState() => _ViewAssignedStaffPageState();
}

class _ViewAssignedStaffPageState extends State<ViewAssignedStaffPage> {
  List<Map<String, dynamic>> staffList = [];
  bool isLoading = true;
  String? errorMessage;

  // ─── White + Violet Theme Colors ─────────────────────────────────
  static const Color violetPrimary = Color(0xFF6A1B9A);     // Deep violet
  static const Color violetLight = Color(0xFFAB47BC);       // Lighter violet for accents
  static const Color violetSoft = Color(0xFFE1BEE7);        // Very light violet
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF8F5FA);   // Slightly violet-tinted white
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Color(0xFF616161);

  @override
  void initState() {
    super.initState();
    _fetchAssignedStaff();
  }

  Future<void> _fetchAssignedStaff() async {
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
        Uri.parse('$baseUrl/myapp/user_view_assigned_staff/'),
        body: {'crime_id': widget.crimeId},
      );

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception("Server error • ${response.statusCode}");
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (data['status'] == 'success') {
        final List rawList = data['data'] ?? [];
        setState(() {
          staffList = rawList.cast<Map<String, dynamic>>();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = data['message']?.toString() ?? "Failed to load staff";
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().split('\n').first;
        isLoading = false;
      });
    }
  }

  void _openChat(String staffId, String staffName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatWithStaffPage(
          staffId: staffId,
          staffName: staffName,
        ),
      ),
    );
  }

  Widget _buildStaffCard(Map<String, dynamic> staff) {
    final name = staff['name']?.toString().trim() ?? 'Unknown';
    final email = staff['email']?.toString().trim() ?? '—';
    final phone = staff['phone']?.toString().trim() ?? '—';
    final type = staff['type']?.toString().trim() ?? '—';
    final date = staff['date']?.toString().trim() ?? '—';
    final staffId = staff['staff_id']?.toString();

    return Card(
      elevation: 2,
      shadowColor: violetPrimary.withOpacity(0.12),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: violetSoft,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: violetPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: violetSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          type,
                          style: const TextStyle(
                            color: violetPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: violetSoft, thickness: 1, height: 1),

            const SizedBox(height: 16),
            _infoRow(Icons.email_outlined, "Email", email),
            const SizedBox(height: 12),
            _infoRow(Icons.phone_outlined, "Phone", phone),
            const SizedBox(height: 12),
            _infoRow(Icons.calendar_today_outlined, "Assigned on", date),

            const SizedBox(height: 24),

            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: staffId != null
                    ? () => _openChat(staffId!, name)
                    : null,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                label: const Text("Message Staff"),
                style: FilledButton.styleFrom(
                  backgroundColor: violetPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: violetLight),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: textGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundLight,
      appBar: AppBar(
        title: const Text("Assigned Staff"),
        backgroundColor: surfaceWhite,
        foregroundColor: violetPrimary,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            color: violetPrimary,
            onPressed: isLoading ? null : _fetchAssignedStaff,
            tooltip: "Refresh list",
          ),
        ],
      ),
      body: RefreshIndicator(
        color: violetPrimary,
        backgroundColor: surfaceWhite,
        onRefresh: _fetchAssignedStaff,
        child: isLoading
            ? Center(child: CircularProgressIndicator(color: violetPrimary))
            : errorMessage != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 64, color: Colors.red.shade400),
                const SizedBox(height: 16),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: textDark),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: _fetchAssignedStaff,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Try Again"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: violetPrimary,
                    side: BorderSide(color: violetPrimary),
                  ),
                ),
              ],
            ),
          ),
        )
            : staffList.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.people_alt_outlined,
                  size: 80, color: violetSoft),
              const SizedBox(height: 16),
              Text(
                "No staff assigned yet",
                style: TextStyle(
                  fontSize: 18,
                  color: textGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: staffList.length,
          itemBuilder: (context, index) {
            return _buildStaffCard(staffList[index]);
          },
        ),
      ),
    );
  }
}