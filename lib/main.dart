import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart'; // ✅ quan trọng cho Web

import 'services/local_storage.dart';
import 'state/session_manager.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/product_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap()); // ✅ chạy app ngay để không trắng
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  bool _ready = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _initAll();
  }

  Future<void> _initAll() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform, // ✅
      );
      await LocalStorage.init();
      await SessionManager.instance.loadFromPrefs();
      setState(() => _ready = true);
    } catch (e) {
      setState(() {
        _error = e;
        _ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Loading
    if (!_ready) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // ✅ Show error instead of blank
    if (_error != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Lỗi khởi tạo:\n$_error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final isLoggedIn = SessionManager.instance.isLoggedIn;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Online Store - 2251172543',
      theme: ThemeData(useMaterial3: true),
      home: isLoggedIn ? const ProductListScreen() : const LoginScreen(),
    );
  }
}
