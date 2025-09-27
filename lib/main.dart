import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Kriptografi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF2F6FF),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, color: Colors.black87),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _plainCtrl = TextEditingController();
  final TextEditingController _keyCtrl = TextEditingController();
  final TextEditingController _cipherCtrl = TextEditingController();

  String _status = "Ready ✅";

  // ====== STREAM CIPHER SEDERHANA ======
  int _lcgNext(int state) {
    const int a = 1664525;
    const int c = 1013904223;
    return ((a * state + c) & 0xFFFFFFFF);
  }

  int _seedFromKey(String key) {
    if (key.isEmpty) return 123456;
    final bytes = utf8.encode(key);
    int seed = 0;
    for (var b in bytes) {
      seed = ((seed << 5) | (seed >> 27)) & 0xFFFFFFFF;
      seed = (seed + b) & 0xFFFFFFFF;
    }
    return seed == 0 ? 1 : seed;
  }

  Uint8List _generateKeystream(int length, int seed) {
    final out = Uint8List(length);
    int state = seed;
    for (int i = 0; i < length; i++) {
      state = _lcgNext(state);
      out[i] = (state >> 24) & 0xFF;
    }
    return out;
  }

  Uint8List _xorWithKeystream(Uint8List data, Uint8List keystream) {
    final out = Uint8List(data.length);
    for (int i = 0; i < data.length; i++) {
      out[i] = data[i] ^ keystream[i];
    }
    return out;
  }

  String encrypt(String plaintext, String key) {
    final data = utf8.encode(plaintext);
    final seed = _seedFromKey(key);
    final keystream = _generateKeystream(data.length, seed);
    final cipher = _xorWithKeystream(Uint8List.fromList(data), keystream);
    return base64.encode(cipher);
  }

  void _doEncrypt() {
    final plain = _plainCtrl.text;
    final key = _keyCtrl.text;
    if (plain.isEmpty) {
      setState(() => _status = "Masukkan plaintext dulu!");
      return;
    }
    final result = encrypt(plain, key);
    _cipherCtrl.text = result;
    setState(() => _status = "Enkripsi berhasil");
  }

  // ====== UI ======
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          "Aplikasi Kriptografi",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Stream Cipher",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Plaintext
                  TextField(
                    controller: _plainCtrl,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Plaintext",
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Key
                  TextField(
                    controller: _keyCtrl,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Key",
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Ciphertext (read-only)
                  TextField(
                    controller: _cipherCtrl,
                    maxLines: 2,
                    readOnly: true, 
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Ciphertext (Base64)",
                    ),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _doEncrypt,
                    child: const Text("Encrypt"),
                  ),

                  const SizedBox(height: 20),
                  Text("Status: $_status"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
