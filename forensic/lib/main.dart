// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'login.dart';
//
// void main() {
//   runApp(const ForensicEvidenceApp());
// }
//
// class ForensicEvidenceApp extends StatelessWidget {
//   const ForensicEvidenceApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Forensic Evidence System',
//       theme: ThemeData(
//         primaryColor: const Color(0xFF1E3A5F),
//         scaffoldBackgroundColor: Colors.white,
//         useMaterial3: true,
//         fontFamily: 'Roboto',
//       ),
//       home: const ServerConfigPage(),
//     );
//   }
// }
//
// class ServerConfigPage extends StatefulWidget {
//   const ServerConfigPage({super.key});
//
//   @override
//   State<ServerConfigPage> createState() => _ServerConfigPageState();
// }
//
// class _ServerConfigPageState extends State<ServerConfigPage>
//     with TickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _ipController = TextEditingController();
//   bool _loading = false;
//
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//
//   static const Color forensicBlue = Color(0xFF1E3A5F);
//
//   @override
//   void initState() {
//     super.initState();
//     _loadSavedIp();
//
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1400),
//       vsync: this,
//     );
//
//     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeInOut,
//       ),
//     );
//
//     _animationController.forward();
//   }
//
//   Future<void> _loadSavedIp() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedUrl = prefs.getString('url');
//     if (savedUrl != null && savedUrl.isNotEmpty) {
//       _ipController.text = savedUrl
//           .replaceFirst(RegExp(r'^https?://'), '')
//           .replaceAll('/', '');
//     }
//   }
//
//   String? _validateIp(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return "Please enter forensic server address";
//     }
//
//     final trimmed = value.trim();
//     final ipRegex =
//     RegExp(r'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})(:\d+)?$');
//     final domainRegex =
//     RegExp(r'^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(:\d+)?$');
//
//     if (!ipRegex.hasMatch(trimmed) && !domainRegex.hasMatch(trimmed)) {
//       return "Invalid format (e.g., 192.168.1.10:8000)";
//     }
//     return null;
//   }
//
//   Future<void> _connect() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _loading = true);
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       String input = _ipController.text.trim();
//
//       if (!input.startsWith('http://') && !input.startsWith('https://')) {
//         input = 'http://$input';
//       }
//
//       if (input.endsWith('/')) {
//         input = input.substring(0, input.length - 1);
//       }
//
//       await prefs.setString('url', input);
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Row(
//             children: [
//               Icon(Icons.verified, color: Colors.white),
//               SizedBox(width: 10),
//               Text("Secure connection established"),
//             ],
//           ),
//           backgroundColor: forensicBlue,
//           behavior: SnackBarBehavior.floating,
//           shape:
//           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//       );
//
//       Navigator.pushReplacement(
//         context,
//         PageRouteBuilder(
//           transitionDuration: const Duration(milliseconds: 600),
//           pageBuilder: (_, __, ___) => const LoginPage(),
//           transitionsBuilder: (_, animation, __, child) =>
//               FadeTransition(opacity: animation, child: child),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Connection failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   @override
//   void dispose() {
//     _ipController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async{
//         Navigator.push(context, MaterialPageRoute(builder: (builder)=>ServerConfigPage()));
//         return false;
//       },
//       child: Scaffold(
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Color(0xFF1E3A5F),
//                   Color(0xFF2E5A88),
//                   Color(0xFF4A7FC1),
//                 ],
//               ),
//             ),
//             child: SafeArea(
//               child: SingleChildScrollView(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
//                 child: Column(
//                   children: [
//                     const SizedBox(height: 80),
//
//                     Container(
//                       padding: const EdgeInsets.all(24),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: forensicBlue.withOpacity(0.4),
//                             blurRadius: 30,
//                             offset: const Offset(0, 10),
//                           ),
//                         ],
//                       ),
//                       child: const Icon(
//                         Icons.fingerprint,
//                         size: 90,
//                         color: forensicBlue,
//                       ),
//                     ),
//
//                     const SizedBox(height: 40),
//
//                     const Text(
//                       "Forensic Evidence System",
//                       style: TextStyle(
//                         fontSize: 34,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                         letterSpacing: 1.2,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//
//                     const SizedBox(height: 12),
//
//                     Text(
//                       "Connect to Evidence Server",
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.white.withOpacity(0.95),
//                       ),
//                     ),
//
//                     const SizedBox(height: 70),
//
//                     Container(
//                       padding: const EdgeInsets.all(32),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(24),
//                         boxShadow: [
//                           BoxShadow(
//                             color: forensicBlue.withOpacity(0.3),
//                             blurRadius: 25,
//                             offset: const Offset(0, 15),
//                           ),
//                         ],
//                       ),
//                       child: Form(
//                         key: _formKey,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               "Forensic Server Address",
//                               style: TextStyle(
//                                 fontSize: 22,
//                                 fontWeight: FontWeight.w600,
//                                 color: forensicBlue,
//                               ),
//                             ),
//
//                             const SizedBox(height: 24),
//
//                             TextFormField(
//                               controller: _ipController,
//                               keyboardType: TextInputType.url,
//                               validator: _validateIp,
//                               decoration: InputDecoration(
//                                 labelText: "IP / Domain",
//                                 hintText: "192.168.1.10:8000",
//                                 prefixIcon: const Icon(Icons.dns,
//                                     color: forensicBlue),
//                                 filled: true,
//                                 fillColor: Color(0xFFF1F5FA),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(16),
//                                 ),
//                               ),
//                             ),
//
//                             const SizedBox(height: 35),
//
//                             SizedBox(
//                               width: double.infinity,
//                               height: 56,
//                               child: ElevatedButton(
//                                 onPressed: _loading ? null : _connect,
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: forensicBlue,
//                                   foregroundColor: Colors.white,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(16),
//                                   ),
//                                 ),
//                                 child: _loading
//                                     ? const CircularProgressIndicator(
//                                   color: Colors.white,
//                                 )
//                                     : const Text(
//                                   "Connect Securely",
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//
//                             const SizedBox(height: 20),
//
//                             Text(
//                               "Ensure you are connected to the authorized forensic network",
//                               textAlign: TextAlign.center,
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.grey[700],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';

void main() {
  runApp(const ForensicEvidenceApp());
}

class ForensicEvidenceApp extends StatelessWidget {
  const ForensicEvidenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Forensic Evidence System',
      theme: ThemeData(
        primaryColor: const Color(0xFF1E3A5F),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const ServerConfigPage(),
    );
  }
}

class ServerConfigPage extends StatefulWidget {
  const ServerConfigPage({super.key});

  @override
  State<ServerConfigPage> createState() => _ServerConfigPageState();
}

class _ServerConfigPageState extends State<ServerConfigPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _ipController = TextEditingController();
  bool _loading = false;

  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  static const Color primaryDark = Color(0xFF0A0E27);
  static const Color secondaryDark = Color(0xFF1A1F3A);
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentPurple = Color(0xFF8B5CF6);

  @override
  void initState() {
    super.initState();
    _loadSavedIp();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _pulseAnimation = Tween<double>(begin: 1, end: 1.08).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeController.forward();
  }

  Future<void> _loadSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString('url');
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _ipController.text = savedUrl
          .replaceFirst(RegExp(r'^https?://'), '')
          .replaceAll('/', '');
    }
  }

  String? _validateIp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter forensic server address";
    }

    final trimmed = value.trim();
    final ipRegex = RegExp(r'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})(:\d+)?$');
    final domainRegex = RegExp(r'^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(:\d+)?$');

    if (!ipRegex.hasMatch(trimmed) && !domainRegex.hasMatch(trimmed)) {
      return "Invalid format (e.g., 192.168.1.10:8000)";
    }
    return null;
  }

  Future<void> _connect() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      String input = _ipController.text.trim();

      if (!input.startsWith('http://') && !input.startsWith('https://')) {
        input = 'http://$input';
      }

      if (input.endsWith('/')) {
        input = input.substring(0, input.length - 1);
      }

      await prefs.setString('url', input);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.verified_outlined, color: Colors.white, size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Secure connection established",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: accentCyan,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const LoginPage(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text("Connection failed: $e")),
            ],
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async{
        return false;
      },
      child: Scaffold(
        backgroundColor: primaryDark,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryDark,
                secondaryDark,
                primaryDark,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // Logo with gradient and pulse animation
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [accentCyan, accentPurple],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: accentCyan.withOpacity(0.4),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.dns,
                            size: 70,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Title with gradient
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [accentCyan, accentPurple],
                        ).createShader(bounds),
                        child: const Text(
                          "SERVER",
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 4,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Configuration",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 16,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w300,
                        ),
                      ),

                      const SizedBox(height: 50),

                      // Server Config Form Container
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: secondaryDark,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: accentCyan.withOpacity(0.2),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accentCyan.withOpacity(0.1),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Center(
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.cable,
                                          color: accentCyan,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Connect to Server",
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      height: 3,
                                      width: 60,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [accentCyan, accentPurple],
                                        ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 30),

                              // Server Address Field
                              Text(
                                "Forensic Server Address",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.8),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: primaryDark,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: accentCyan.withOpacity(0.2),
                                    width: 1.5,
                                  ),
                                ),
                                child: TextFormField(
                                  controller: _ipController,
                                  keyboardType: TextInputType.url,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                  validator: _validateIp,
                                  decoration: InputDecoration(
                                    hintText: "e.g., 192.168.1.10:8000",
                                    hintStyle: TextStyle(
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    prefixIcon: Icon(
                                      Icons.cloud_outlined,
                                      color: accentCyan.withOpacity(0.7),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 18,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 32),

                              // Connect Button
                              Container(
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [accentCyan, accentPurple],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentCyan.withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _connect,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                      : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          "CONNECT SECURELY",
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.5,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 20),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Network Notice
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.orange.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.wifi_protected_setup,
                                        size: 16,
                                        color: Colors.orange.withOpacity(0.8),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          "Authorized Network Required",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.orange.withOpacity(0.9),
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Connection Info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accentCyan,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: accentCyan.withOpacity(0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Encrypted Connection Protocol",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.4),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}