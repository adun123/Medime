import 'package:flutter/material.dart';
import 'package:medimeowner/features/owner/NavigationsOwner.dart'
    show NavigationBarOwner;
import 'package:medimeowner/features/owner/screens/dashboardscreen.dart';
import 'package:medimeowner/features/owner/screens/profile-owner.dart';
import 'package:medimeowner/login.dart';
import 'package:medimeowner/splash.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home:
          LoginPage(), // Ganti dengan widget yang ingin ditampilkan pertama kali
      debugShowCheckedModeBanner: false,
    );
  }
}
