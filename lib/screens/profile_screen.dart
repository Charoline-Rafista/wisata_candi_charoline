import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi_charoline/providers/auth_provider.dart';
import 'package:wisata_candi_charoline/providers/favorite_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String username = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;
    final String encryptedUsername = prefs.getString('username') ?? '';
    final String encryptedFullName = prefs.getString('fulname') ?? '';
    final String keyString = prefs.getString('key') ?? '';
    final String ivString = prefs.getString('iv') ?? '';

    String decryptedUsername = '';
    String decryptedFullName = '';

    if (signedIn &&
        encryptedUsername.isNotEmpty &&
        keyString.isNotEmpty &&
        ivString.isNotEmpty) {
      final encrypt.Key key = encrypt.Key.fromBase64(keyString);
      final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
      if (encryptedFullName.isNotEmpty) {
        decryptedFullName = encrypter.decrypt64(encryptedFullName, iv: iv);
      }
    }

    setState(() {
      isSignedIn = signedIn;
      username = decryptedUsername;
      fullName = decryptedFullName;
    });

    if (signedIn && decryptedUsername.isNotEmpty && mounted) {
      context.read<AuthProvider>().signIn(decryptedUsername);
    }
  }

  void signIn() {
    Navigator.pushNamed(context, '/signin').then((_) {
      _loadUserData();
    });
  }

  Future<void> signOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);

    if (mounted) {
      context.read<AuthProvider>().signOut();
    }

    setState(() {
      isSignedIn = false;
      username = '';
      fullName = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<FavoriteProvider>().count;
    final auth = context.watch<AuthProvider>();
    final bool activeSignIn = isSignedIn || auth.isSignedIn;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // ProfileHeader (foto profil)
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 200 - 50),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage(
                              'images/placeholder_image.png',
                            ),
                          ),
                        ),
                        if (activeSignIn)
                          IconButton(
                            onPressed: () {},
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                // ProfileInfo (info pengguna)
                ProfileInfoItem(
                  icon: Icons.lock,
                  label: 'Pengguna',
                  value: activeSignIn ? username : '',
                  iconColor: Colors.amber,
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.person,
                  label: 'Nama',
                  value: activeSignIn ? fullName : '',
                  showEditIcon: activeSignIn,
                  onEditPressed: () => debugPrint('Icon edit ditekan'),
                  iconColor: Colors.blue,
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.favorite,
                  label: 'Favorit',
                  value: favoriteCount > 0 ? '$favoriteCount' : '',
                  iconColor: Colors.red,
                ),

                // ProfileActions (tombol sign in/out)
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 20),
                activeSignIn
                    ? TextButton(
                  onPressed: signOut,
                  child: const Text('Sign Out'),
                )
                    : TextButton(
                  onPressed: signIn,
                  child: const Text('Sign In'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileInfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showEditIcon;
  final VoidCallback? onEditPressed;
  final Color iconColor;

  const ProfileInfoItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.showEditIcon = false,
    this.onEditPressed,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width / 3,
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            ': $value',
            style: const TextStyle(fontSize: 18),
          ),
        ),
        if (showEditIcon)
          InkWell(
            onTap: onEditPressed,
            child: const Icon(Icons.edit),
          ),
      ],
    );
  }
}