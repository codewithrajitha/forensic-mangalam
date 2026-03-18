import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'add_case.dart';

class ViewPolicePage extends StatefulWidget {
  const ViewPolicePage({super.key});

  @override
  State<ViewPolicePage> createState() => _ViewPolicePageState();
}

class _ViewPolicePageState extends State<ViewPolicePage> {
  List<Map<String, dynamic>> policeStations = [];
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
    _fetchPoliceStations();
  }

  Future<void> _fetchPoliceStations() async {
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

      final response = await http.get(
        Uri.parse('$baseUrl/myapp/view_police_stations/'),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final List rawList = data['data'] ?? [];
        setState(() {
          policeStations = rawList.cast<Map<String, dynamic>>();
          isLoading = false;
        });
      } else {
        throw Exception(data['message'] ?? "Failed to load police stations");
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
      padding: const EdgeInsets.only(bottom: 12),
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
                const SizedBox(height: 2),
                Text(
                  value ?? '—',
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
    );
  }

  Widget _buildPoliceCard(Map<String, dynamic> station) {
    final stationName = station['Station_name']?.toString() ?? 'Police Station';
    final post = station['Post']?.toString() ?? '—';
    final place = station['Place']?.toString() ?? '—';
    final pin = station['Pin']?.toString() ?? '—';
    final phone = station['Phone']?.toString() ?? '—';
    final email = station['Email']?.toString() ?? '—';
    final id = station['id']?.toString();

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
                    Icons.local_police_rounded,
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
                        stationName,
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
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              "Active",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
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

            _buildInfoRow(
              icon: Icons.work_outline_rounded,
              label: "Post",
              value: post,
              iconColor: Colors.deepPurple.shade600,
            ),
            _buildInfoRow(
              icon: Icons.location_on_outlined,
              label: "Location",
              value: "$place • PIN: $pin",
              iconColor: Colors.orange.shade700,
            ),
            _buildInfoRow(
              icon: Icons.phone_outlined,
              label: "Phone",
              value: phone,
              iconColor: Colors.blue.shade700,
            ),
            _buildInfoRow(
              icon: Icons.email_outlined,
              label: "Email",
              value: email,
              iconColor: violetPrimary,
            ),

            const SizedBox(height: 24),
            const Divider(height: 1, color: violetSoft),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddCasePage(
                        policeId: id ?? '',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: const Text(
                  "Add Case to This Station",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
        title: const Text("Police Stations"),
        backgroundColor: surface,
        foregroundColor: violetPrimary,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: isLoading ? null : _fetchPoliceStations,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: violetPrimary,
        onRefresh: _fetchPoliceStations,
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
                  onPressed: _fetchPoliceStations,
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
            : policeStations.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_off_outlined,
                size: 80,
                color: violetSoft,
              ),
              const SizedBox(height: 16),
              Text(
                "No police stations found",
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: policeStations.length,
          itemBuilder: (context, index) {
            return _buildPoliceCard(policeStations[index]);
          },
        ),
      ),
    );
  }
}