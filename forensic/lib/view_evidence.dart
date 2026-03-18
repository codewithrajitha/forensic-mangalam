import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ViewEvidencePage extends StatefulWidget {
  final String caseId;

  const ViewEvidencePage({
    super.key,
    required this.caseId,
  });

  @override
  State<ViewEvidencePage> createState() => _ViewEvidencePageState();
}

class _ViewEvidencePageState extends State<ViewEvidencePage> {
  List<Map<String, dynamic>> evidences = [];
  bool isLoading = true;
  String? baseUrl;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      baseUrl = prefs.getString('url')?.trim();

      if (baseUrl == null || baseUrl!.isEmpty) {
        throw Exception("Server URL not configured");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_View_evidence/'),
        body: {'cid': widget.caseId},
      );

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception("Server error ${response.statusCode}");
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (data['status'] == "success") {
        final List evidencesRaw = data['evidences'] ?? [];
        setState(() {
          evidences = evidencesRaw.cast<Map<String, dynamic>>();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = data['message']?.toString() ?? "Request failed";
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = "Failed to load evidences\n${e.toString().split('\n').first}";
        isLoading = false;
      });
    }
  }

  Future<void> _openEvidenceFile(String? ipfsHash) async {
    if (ipfsHash == null || ipfsHash.trim().isEmpty || baseUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Evidence file not available")),
      );
      return;
    }

    try {
      final uri = Uri.parse(baseUrl!);
      final host = uri.host;

      // Assuming your IPFS gateway runs on port 8080
      final fileUrl = "http://$host:8080/ipfs/${ipfsHash.trim()}";

      final launchUri = Uri.parse(fileUrl);

      await launchUrl(
        launchUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error opening file: $e")),
        );
      }
    }
  }

  Widget _buildEvidenceCard(Map<String, dynamic> evidence) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasFile = evidence['reportFile']?.toString().trim().isNotEmpty == true;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: hasFile ? () => _openEvidenceFile(evidence['reportFile']) : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Staff: ${evidence['staffName']?.toString().trim() ?? 'Unknown'}",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              _infoRow(
                icon: Icons.notes_outlined,
                label: "Description",
                value: evidence['description']?.toString().trim() ?? '-',
              ),
              const SizedBox(height: 12),

              _infoRow(
                icon: Icons.calendar_today_outlined,
                label: "Collected",
                value: evidence['collectedDate']?.toString().trim() ?? '-',
              ),

              if (hasFile) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: FilledButton.icon(
                    onPressed: () => _openEvidenceFile(evidence['reportFile']),
                    icon: const Icon(Icons.visibility_outlined, size: 20),
                    label: const Text("View Evidence File"),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 15),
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
      appBar: AppBar(
        title: const Text("Case Evidence"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: isLoading ? null : _loadData,
            tooltip: "Refresh",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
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
                    size: 64, color: Colors.red.shade400),
                const SizedBox(height: 16),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: _loadData,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Try Again"),
                ),
              ],
            ),
          ),
        )
            : evidences.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.folder_open_rounded,
                  size: 72, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                "No evidence found for this case",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: evidences.length,
          itemBuilder: (context, index) {
            return _buildEvidenceCard(evidences[index]);
          },
        ),
      ),
    );
  }
}