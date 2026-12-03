import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final Logger _logger = Logger(); // Untuk logging

  String _errorText = '';
  bool _isSignedIn = false;
  bool _obscurePassword = true;

  // Fungsi untuk mengambil dan mendekripsi data dari SharedPreferences
  Future _retrieveAndDecryptDataFromPrefs(SharedPreferences prefs,) async {
    final encryptedUsername = prefs.getString('username') ?? '';
    final encryptedPassword = prefs.getString('password') ?? '';
    final encryptedFullName = prefs.getString('fulname') ?? '';
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';

    if (encryptedUsername.isEmpty ||
        encryptedPassword.isEmpty ||
        keyString.isEmpty ||
        ivString.isEmpty) {
      return {};
    }

    final encrypt.Key key = encrypt.Key.fromBase64(keyString);
    final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
    final decryptedPassword = encrypter.decrypt64(encryptedPassword, iv: iv);
    final decryptedFullName = encryptedFullName.isNotEmpty
        ? encrypter.decrypt64(encryptedFullName, iv: iv)
        : '';

    // Mengembalikan data terdekripsi
    return {
      'username': decryptedUsername,
      'password': decryptedPassword,
      'fulname': decryptedFullName,
    };
  }

  void _signIn() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String enteredUsername = _usernameController.text.trim();
      final String enteredPassword = _passwordController.text.trim();

      _logger.d('Sign in attempt');

      if (enteredUsername.isEmpty || enteredPassword.isEmpty) {
        setState(() {
          _errorText = 'Nama pengguna dan kata sandi harus diisi.';
        });
        _logger.e('Username and password cannot be empty');
        return;
      }

      final Map<String, String> data =
      await _retrieveAndDecryptDataFromPrefs(prefs);

      if (data.isEmpty) {
        setState(() {
          _errorText =
          'Pengguna belum terdaftar. Silakan daftar terlebih dahulu.';
        });
        _logger.e('No stored credentials found');
        return;
      }

      final String savedUsername = data['username'] ?? '';
      final String savedPassword = data['password'] ?? '';

      if (enteredUsername == savedUsername &&
          enteredPassword == savedPassword) {
        await prefs.setBool('isSignedIn', true);

        setState(() {
          _errorText = '';
          _isSignedIn = true;
        });

        _logger.d('Sign in succeeded');

        // Memperbarui status login di AuthProvider agar ProfileScreen ikut berubah
        if (mounted) {
          context.read<AuthProvider>().signIn(savedUsername);
        }

        // Pemanggilan untuk menghapus semua halaman dalam tumpukan navigasi
        // Sign in berhasil, navigasikan ke layar utama
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
          });
        }
      } else {
        setState(() {
          _errorText = 'Nama pengguna atau kata sandi salah.';
        });
        _logger.e('Username or password is incorrect');
      }
    } catch (e) {
      _logger.e('An error occurred: $e');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      errorText: _errorText.isNotEmpty ? _errorText : null,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    obscureText: _obscurePassword,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/signup');
                    },
                    child: const Text("Belum punya akun? Daftar di sini."),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}