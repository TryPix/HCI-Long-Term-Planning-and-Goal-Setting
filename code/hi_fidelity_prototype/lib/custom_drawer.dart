import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
        // This is the hamburger menu
        backgroundColor: colorScheme.primaryContainer,
        child: ListView(
          children: [
            SizedBox(
              height: 80,
              child: DrawerHeader(
                decoration: BoxDecoration(color: colorScheme.onPrimary),
                padding: const EdgeInsets.fromLTRB(16, 0, 0, 0),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Menu",
                    style: TextStyle(fontSize: 24),
                  ),
                ),
              ),
            ),
            ListTile(
                title: const Text("Overview"),
                onTap: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/overview', (Route<dynamic> route) => false);
                }),
            ListTile(
              title: const Text("Invites"),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/invites');
              },
            ),
            ListTile(
              title: const Text('Help'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/help');
              },
            ),
            ListTile(
                title: const Text("Sign Out"),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  // ignore: use_build_context_synchronously
                  Navigator.pushReplacementNamed(context, '/sign-in');
                }),
          ],
        ));
  }
}
