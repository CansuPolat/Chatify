import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/chatEkran.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class RegisterEkran extends StatefulWidget {
  static const String id = "/register_ekran";

  @override
  _RegisterEkranState createState() => _RegisterEkranState();
}

class _RegisterEkranState extends State<RegisterEkran>
    with SingleTickerProviderStateMixin {
  final auth = FirebaseAuth.instance;
  String email = '';
  String parola = '';
  bool yukleniyor = false;

  late AnimationController controller;
  late Animation<BorderRadius?> animationBorder;
  late Animation<Color?> animationColor;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
      value: 0.2,
    );

    animationColor = ColorTween(
      begin: Color(0xFFc44569),
      end: Color.fromARGB(255, 16, 105, 110),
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
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                    vertical: 10,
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
              SizedBox(height: 8),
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
                    vertical: 10,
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
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Material(
                  elevation: 5,
                  color: Color(0xFFe77f67),
                  borderRadius: BorderRadius.circular(30),
                  child: MaterialButton(
                    onPressed: () async {
                      setState(() {
                        yukleniyor = true;
                      });

                      try {
                        final kullanici = await auth
                            .createUserWithEmailAndPassword(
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
                    minWidth: 200,
                    height: 40,
                    child: Text(
                      'Üye Ol',
                      style: TextStyle(color: Colors.white),
                    ),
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
