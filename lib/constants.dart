import 'package:flutter/material.dart';

const kGonderButtonTextStyle = TextStyle(
  color: Color.fromARGB(255, 239, 90, 10),
  fontWeight: FontWeight.bold,
  fontSize: 18.0,
);
const kMesajTextFieldDecoration = InputDecoration(
  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
  hintText: 'Mesajınızı yazınız...',
  border: InputBorder.none,
);

const kMesajContainerDecoration = BoxDecoration(
  border: Border(
    top: BorderSide(color: Color.fromARGB(255, 246, 245, 246), width: 2.0),
  ),
);
