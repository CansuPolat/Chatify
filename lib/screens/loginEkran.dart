import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/chatEkran.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class LoginEkran extends StatefulWidget {
  static const String id = "/login_ekran";

  @override
  _LoginEkranState createState() => _LoginEkranState();
}

class _LoginEkranState extends State<LoginEkran>
    with SingleTickerProviderStateMixin {
  final auth = FirebaseAuth.instance;
  String email = '';
  String parola = '';
  bool yukleniyor = false;

  late AnimationController controller;
  late Animation<Color?> animationColor;
  late Animation<BorderRadius?> animationBorder;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
      value: 0.2,
    );

    animationColor = ColorTween(
      begin: Color.fromARGB(255, 118, 7, 81),
      end: Color(0xFF10696E),
    ).animate(controller);

    animationBorder = BorderRadiusTween(
      begin: BorderRadius.circular(0),
      end: BorderRadius.circular(32),
    ).animate(controller);

    controller.forward();
    controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: animationColor.value,
      body: ModalProgressHUD(
        inAsyncCall: yukleniyor,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Flexible(
                child: Hero(
                  tag: 'logo',
                  child: Container(
                    height: 200,
                    child: Image.asset('images/chat-bubble.png'),
                  ),
                ),
              ),
              SizedBox(height: 48),
              TextField(
                textAlign: TextAlign.center,
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) {
                  email = value;
                },
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Email Adresinizi Giriniz',
                  hintStyle: TextStyle(color: Colors.white70),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        animationBorder.value ?? BorderRadius.circular(0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 1, color: Colors.white70),
                    borderRadius:
                        animationBorder.value ?? BorderRadius.circular(0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 2, color: Colors.white),
                    borderRadius:
                        animationBorder.value ?? BorderRadius.circular(0),
                  ),
                ),
              ),
              SizedBox(height: 8.0),
              TextField(
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                textAlign: TextAlign.center,
                onChanged: (value) {
                  parola = value;
                },
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Parolanızı Giriniz',
                  hintStyle: TextStyle(color: Colors.white70),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        animationBorder.value ?? BorderRadius.circular(0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 1, color: Colors.white70),
                    borderRadius:
                        animationBorder.value ?? BorderRadius.circular(0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 2, color: Colors.white),
                    borderRadius:
                        animationBorder.value ?? BorderRadius.circular(0),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Material(
                  elevation: 5.0,
                  color: Color(0xFFc44569),
                  borderRadius: BorderRadius.circular(30),
                  child: MaterialButton(
                    onPressed: () async {
                      setState(() {
                        yukleniyor = true;
                      });

                      try {
                        final kullanici = await auth.signInWithEmailAndPassword(
                          email: email,
                          password: parola,
                        );

                        if (kullanici.user != null) {
                          setState(() {
                            yukleniyor = false;
                          });
                          Navigator.pushNamed(context, ChatEkran.id);
                        } else {
                          setState(() {
                            yukleniyor = false;
                          });
                        }
                      } catch (e) {
                        setState(() {
                          yukleniyor = false;
                        });

                        if (e is FirebaseAuthException) {
                          print("Firebase Hatası: ${e.message}");
                          // Gerekirse kullanıcıya SnackBar ile göster:
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.message ?? "Bir hata oluştu"),
                            ),
                          );
                        } else {
                          print("Bilinmeyen Hata: $e");
                        }
                      }
                    },

                    minWidth: 200.0,
                    height: 40.0,
                    child: Text('Giriş', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
