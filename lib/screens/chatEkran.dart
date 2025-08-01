import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/constants.dart';
import 'package:flutter_application_1/screens/girisEkran.dart';
import 'package:image_picker/image_picker.dart';

class ChatEkran extends StatefulWidget {
  static const String id = '/chat_ekran';

  @override
  _ChatEkranState createState() => _ChatEkranState();
}

class _ChatEkranState extends State<ChatEkran> {
  final mesajTextFieldController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  User? kullanici;
  String? mesaj;
  String? duzenlenecekMesajId;
  String? cevaplananMesaj;

  @override
  void initState() {
    super.initState();
    kullaniciBilgiGetir();
  }

  void kullaniciBilgiGetir() async {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        kullanici = user;
      });
    }
  }

  Future<void> _fotoSecVePaylas(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? secilenGorsel = await picker.pickImage(source: source);

    if (secilenGorsel != null && kullanici != null) {
      final dosya = File(secilenGorsel.path);
      final uzanti = secilenGorsel.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$uzanti';
      final ref = FirebaseStorage.instance
          .ref()
          .child('chat_fotograflar')
          .child(fileName);

      await ref.putFile(dosya);
      final url = await ref.getDownloadURL();

      await firestore.collection('mesajlar').add({
        'text': '[gorsel]',
        'imageUrl': url,
        'gonderen': kullanici!.email,
        'olusturulmaTarih': DateTime.now(),
        'tepkiler': {},
        'isPinned': false,
        'isStarred': false,
        'repliedTo': cevaplananMesaj,
      });

      if (!mounted) return;
      setState(() {
        cevaplananMesaj = null;
      });
    }
  }

  void _mesajSecenekleri(
    BuildContext context,
    String mesajId,
    String mesajText,
    bool isStarred,
    bool isPinned,
    bool simdikiKullaniciMi,
    String? gonderen,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.reply),
                title: Text('Cevapla'),
                onTap: () {
                  setState(() {
                    cevaplananMesaj = mesajText;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.copy),
                title: Text('Kopyala'),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: mesajText));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(isStarred ? Icons.star : Icons.star_border),
                title: Text(isStarred ? 'Yıldızlamayı Kaldır' : 'Yıldızla'),
                onTap: () async {
                  final docRef = firestore.collection('mesajlar').doc(mesajId);
                  await docRef.update({'isStarred': !isStarred});
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(
                  isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                ),
                title: Text(isPinned ? 'Sabitlemeyi Kaldır' : 'Sabitle'),
                onTap: () async {
                  final docRef = firestore.collection('mesajlar').doc(mesajId);
                  if (isPinned) {
                    await docRef.update({'isPinned': false});
                  } else {
                    final snapshot = await firestore
                        .collection('mesajlar')
                        .where('isPinned', isEqualTo: true)
                        .get();
                    for (var doc in snapshot.docs) {
                      await doc.reference.update({'isPinned': false});
                    }
                    await docRef.update({'isPinned': true});
                  }
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.send),
                title: Text('İlet'),
                onTap: () async {
                  String hedefEmail = await _hedefEmailSec(context);
                  if (hedefEmail.isNotEmpty) {
                    await firestore.collection('mesajlar').add({
                      'text': mesajText,
                      'gonderen': kullanici!.email,
                      'alici': hedefEmail,
                      'olusturulmaTarih': DateTime.now(),
                      'tepkiler': {},
                      'isPinned': false,
                      'isStarred': false,
                      'repliedTo': null,
                    });
                  }
                  Navigator.pop(context);
                },
              ),
              Divider(),
              if (simdikiKullaniciMi) ...[
                ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Düzenle'),
                  onTap: () {
                    setState(() {
                      mesajTextFieldController.text = mesajText;
                      duzenlenecekMesajId = mesajId;
                    });
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete),
                  title: Text('Sil'),
                  onTap: () async {
                    try {
                      await firestore
                          .collection('mesajlar')
                          .doc(mesajId)
                          .delete();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Mesaj silme işlemi başarısız!'),
                        ),
                      );
                    }
                    Navigator.pop(context);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<String> _hedefEmailSec(BuildContext context) async {
    TextEditingController emailController = TextEditingController();
    String secilenEmail = '';
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('E-posta ile ilet'),
        content: TextField(
          controller: emailController,
          decoration: InputDecoration(hintText: 'E-posta adresi girin'),
        ),
        actions: [
          TextButton(
            child: Text('İptal'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text('İlet'),
            onPressed: () {
              secilenEmail = emailController.text.trim();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
    return secilenEmail;
  }

  void _emojiTepkiEkle(BuildContext context, String mesajId) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SingleChildScrollView(
          child: Column(
            children: ['❤️', '😂', '👍', '😮', '😢', '🔥'].map((emoji) {
              return ListTile(
                leading: Text(emoji, style: TextStyle(fontSize: 24)),
                title: Text('Tepki: $emoji'),
                onTap: () async {
                  await _tepkiGuncelle(mesajId, emoji);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _tepkiGuncelle(String mesajId, String emoji) async {
    final docRef = firestore.collection('mesajlar').doc(mesajId);
    final doc = await docRef.get();
    if (doc.exists && kullanici != null) {
      Map<String, dynamic> mevcutTepkiler = {};
      try {
        final raw = doc['tepkiler'];
        if (raw is Map<String, dynamic>) {
          mevcutTepkiler = Map<String, dynamic>.from(raw);
        }
      } catch (e) {
        mevcutTepkiler = {};
      }

      final userEmail = kullanici!.email!;
      if (mevcutTepkiler.containsKey(userEmail) &&
          mevcutTepkiler[userEmail] == emoji) {
        mevcutTepkiler.remove(userEmail);
      } else {
        mevcutTepkiler[userEmail] = emoji;
      }

      await docRef.update({'tepkiler': mevcutTepkiler});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat'),
        centerTitle: true,
        backgroundColor: Color(0xFF10696E),
        actions: [
          IconButton(
            icon: Icon(Icons.camera_alt),
            tooltip: 'Fotoğraf Çek',
            onPressed: () => _fotoSecVePaylas(ImageSource.camera),
          ),
          IconButton(
            icon: Icon(Icons.photo_library),
            tooltip: 'Galeriden Seç',
            onPressed: () => _fotoSecVePaylas(ImageSource.gallery),
          ),
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushReplacementNamed(context, GirisEkran.id);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Pinned message gösterimi
            StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection('mesajlar')
                  .where('isPinned', isEqualTo: true)
                  .limit(1)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return SizedBox();
                }
                final data =
                    snapshot.data!.docs.first.data() as Map<String, dynamic>;
                return Container(
                  color: Colors.teal.withOpacity(0.2),
                  padding: EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Icon(Icons.push_pin, color: Colors.grey),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          data['text'],
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('mesajlar')
                    .orderBy('olusturulmaTarih', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return Center(child: CircularProgressIndicator());
                  final mesajlar = snapshot.data!.docs;
                  List<Widget> mesajWidgetlar = [];

                  for (var mesaj in mesajlar) {
                    final data = mesaj.data() as Map<String, dynamic>;
                    final text = data['text'] ?? '';
                    final gonderen = (data['gonderen'] ?? '').toString();
                    final isStarred = data['isStarred'] == true;
                    final isPinned = data['isPinned'] == true;
                    final imageUrl = data['imageUrl'];
                    final audioUrl = data['audioUrl'];
                    final rawTepkiler = data['tepkiler'];
                    final Map<String, dynamic> tepkiler = (rawTepkiler is Map)
                        ? Map<String, dynamic>.from(rawTepkiler)
                        : {};

                    final benimMesajimMi =
                        (kullanici?.email?.toLowerCase().trim() ?? '') ==
                        gonderen.toLowerCase().trim();

                    final widgetMesaj = GestureDetector(
                      onTap: () => _emojiTepkiEkle(context, mesaj.id),
                      onLongPress: () => _mesajSecenekleri(
                        context,
                        mesaj.id,
                        text,
                        isStarred,
                        isPinned,
                        benimMesajimMi,
                        gonderen,
                      ),
                      child: Column(
                        crossAxisAlignment: benimMesajimMi
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          MesajBaloncuk(
                            text: text,
                            gonderen: gonderen,
                            simdikiKullaniciMi: benimMesajimMi,
                            isStarred: isStarred,
                            imageUrl: imageUrl,
                            audioUrl: audioUrl,
                            repliedTo: data['repliedTo'], // <-- Buraya eklendi
                          ),
                          if (tepkiler.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(left: 20),
                              child: Wrap(
                                spacing: 4,
                                children: tepkiler.values
                                    .map<Widget>(
                                      (e) => Text(
                                        e.toString(),
                                        style: TextStyle(fontSize: 20),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    );
                    mesajWidgetlar.add(widgetMesaj);
                  }

                  return ListView(
                    reverse: true,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    children: mesajWidgetlar,
                  );
                },
              ),
            ),
            if (cevaplananMesaj != null)
              Container(
                color: Colors.grey[300],
                padding: EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(child: Text('Cevaplanan: $cevaplananMesaj')),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => setState(() => cevaplananMesaj = null),
                    ),
                  ],
                ),
              ),
            Container(
              decoration: kMesajContainerDecoration,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: mesajTextFieldController,
                      onChanged: (value) => mesaj = value,
                      decoration: kMesajTextFieldDecoration,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (mesajTextFieldController.text.trim().isNotEmpty &&
                          kullanici != null) {
                        if (duzenlenecekMesajId != null) {
                          await firestore
                              .collection('mesajlar')
                              .doc(duzenlenecekMesajId!)
                              .update({
                                'text': mesajTextFieldController.text.trim(),
                              });
                          duzenlenecekMesajId = null;
                        } else {
                          await firestore.collection('mesajlar').add({
                            'text': mesajTextFieldController.text.trim(),
                            'gonderen': kullanici!.email,
                            'olusturulmaTarih': DateTime.now(),
                            'tepkiler': {},
                            'isPinned': false,
                            'isStarred': false,
                            'repliedTo': cevaplananMesaj,
                          });
                        }
                        mesajTextFieldController.clear();
                        mesaj = '';
                        cevaplananMesaj = null;
                      }
                    },
                    child: Text('Gönder', style: kGonderButtonTextStyle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MesajBaloncuk extends StatefulWidget {
  final String text;
  final String gonderen;
  final bool simdikiKullaniciMi;
  final bool isStarred;
  final String? imageUrl;
  final String? audioUrl;
  final String? repliedTo; // Cevaplanan mesaj metni

  MesajBaloncuk({
    required this.text,
    required this.gonderen,
    required this.simdikiKullaniciMi,
    this.isStarred = false,
    this.imageUrl,
    this.audioUrl,
    this.repliedTo, // Eklendi
  });

  @override
  _MesajBaloncukState createState() => _MesajBaloncukState();
}

class _MesajBaloncukState extends State<MesajBaloncuk> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playPause() async {
    if (_playing) {
      await _audioPlayer.pause();
      setState(() {
        _playing = false;
      });
    } else {
      if (widget.audioUrl != null) {
        await _audioPlayer.play(UrlSource(widget.audioUrl!));
        setState(() {
          _playing = true;
        });
        _audioPlayer.onPlayerComplete.listen((event) {
          setState(() {
            _playing = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> baloncukIci = [];

    if (widget.repliedTo != null && widget.repliedTo!.isNotEmpty) {
      baloncukIci.add(
        Container(
          padding: EdgeInsets.all(6),
          margin: EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.repliedTo!,
            style: TextStyle(
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    if (widget.imageUrl != null) {
      baloncukIci.add(Image.network(widget.imageUrl!, width: 200));
    } else if (widget.audioUrl != null) {
      baloncukIci.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                _playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                color: Colors.white,
              ),
              onPressed: _playPause,
            ),
            Text('Ses Mesajı', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    } else {
      baloncukIci.add(
        Text(widget.text, style: TextStyle(color: Colors.white, fontSize: 16)),
      );
    }

    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: widget.simdikiKullaniciMi
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.gonderen,
                style: TextStyle(fontSize: 12, color: Colors.grey[300]),
              ),
              if (widget.isStarred) ...[
                SizedBox(width: 4),
                Icon(Icons.star, color: Colors.yellowAccent, size: 16),
              ],
            ],
          ),
          SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: widget.simdikiKullaniciMi
                  ? Color(0xFF10696E)
                  : Color.fromARGB(255, 139, 71, 142),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: widget.simdikiKullaniciMi
                    ? Radius.circular(16)
                    : Radius.circular(0),
                bottomRight: widget.simdikiKullaniciMi
                    ? Radius.circular(0)
                    : Radius.circular(16),
              ),
            ),
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: baloncukIci,
            ),
          ),
        ],
      ),
    );
  }
}
