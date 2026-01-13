import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:myalbum/app/provider/album_provider.dart';
import 'package:myalbum/app/root_page.dart';
import 'package:myalbum/authentication/view/login_page.dart';
import 'package:myalbum/authentication/view/signup_page.dart';
import 'package:myalbum/authentication/view_model/authentication_provider.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthenticationProvider()),
        ChangeNotifierProvider(create: (_) => AlbumProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/root': (context) => const RootPage(),
      },
    );
  }
}
