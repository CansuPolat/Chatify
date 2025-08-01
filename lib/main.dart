import 'package:firebase_core/firebase_core.dart'; // Ekle
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/chatEkran.dart';
import 'package:flutter_application_1/screens/girisEkran.dart';
import 'package:flutter_application_1/screens/loginEkran.dart';
import 'package:flutter_application_1/screens/registerEkran.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Flutter'ı başlat
  await Firebase.initializeApp(); // Firebase'i başlat
  runApp(ChatApp());
}

class ChatApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        textTheme: TextTheme(bodyMedium: TextStyle(color: Colors.black54)),
      ),
      initialRoute: GirisEkran.id,
      routes: {
        GirisEkran.id: (context) => GirisEkran(),
        ChatEkran.id: (context) => ChatEkran(),
        LoginEkran.id: (context) => LoginEkran(),
        RegisterEkran.id: (context) => RegisterEkran(),
      },
    );
  }
}
