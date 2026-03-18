import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatWithStaffPage extends StatefulWidget {
  final String staffId;
  final String staffName;
  const ChatWithStaffPage({super.key, required this.staffId, required this.staffName});

  @override
  State<ChatWithStaffPage> createState() => _ChatWithStaffPageState();
}

class _ChatWithStaffPageState extends State<ChatWithStaffPage> {
  List messages = [];
  bool loading = true;
  TextEditingController msgController = TextEditingController();
  ScrollController scrollController = ScrollController();
  Timer? _timer; // Timer for auto-refresh

  @override
  void initState() {
    super.initState();
    fetchMessages();
    // Start polling every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => fetchMessages());
  }

  @override
  void dispose() {
    _timer?.cancel(); // cancel the timer when page is closed
    scrollController.dispose();
    msgController.dispose();
    super.dispose();
  }

  // ================= Fetch Messages =================
  Future<void> fetchMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');
      final uid = prefs.getString('lid');

      if (baseUrl == null || uid == null) return;

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_view_chat_with_staff/'),
        body: {
          'staff_id': widget.staffId,
          'userid': uid,
        },
      );

      final data = jsonDecode(response.body);

      if (data['status'] == "success") {
        setState(() {
          messages = data['messages'] ?? [];
          loading = false;
        });

        // Scroll to bottom automatically
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scrollController.hasClients) {
            scrollController.jumpTo(scrollController.position.maxScrollExtent);
          }
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
      print(e);
    }
  }

  // ================= Send Message =================
  Future<void> sendMessage() async {
    final text = msgController.text.trim();
    if (text.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');
      final uid = prefs.getString('lid');
      if (baseUrl == null || uid == null) return;

      final response = await http.post(
        Uri.parse('$baseUrl/myapp/user_send_chat_with_staff/'),
        body: {
          'staff_id': widget.staffId,
          'message': text,
          'userid': uid,
        },
      );

      final data = jsonDecode(response.body);

      if (data['status'] == "success") {
        msgController.clear();
        fetchMessages(); // Refresh instantly
      } else {
        print(data['message']);
      }
    } catch (e) {
      print(e);
    }
  }

  // ================= Build Each Message Bubble =================
  Widget buildMessage(Map msg) {
    bool isMe = msg['sender'] == 'user';
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue : Colors.grey.shade300,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(isMe ? 12 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 12),
          ),
        ),
        child: Column(
          crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg['message'] ?? '',
              style: TextStyle(color: isMe ? Colors.white : Colors.black),
            ),
            const SizedBox(height: 4),
            Text(
              msg['date'] ?? '',
              style: TextStyle(
                  color: isMe ? Colors.white70 : Colors.black54, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.staffName),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : messages.isEmpty
                ? const Center(child: Text("No messages yet"))
                : ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(8),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return buildMessage(messages[index]);
              },
            ),
          ),
          // ================= Message Input =================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: Colors.grey.shade200,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: msgController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send, color: Colors.blue),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
