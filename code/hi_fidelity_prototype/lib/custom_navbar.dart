import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CustomNavbar extends StatefulWidget {
  final int
      initialPageIndex; 

  const CustomNavbar({super.key, required this.initialPageIndex});

  @override
  State<CustomNavbar> createState() => _CustomNavbarState();
}

class _CustomNavbarState extends State<CustomNavbar> {
  @override
  Widget build(BuildContext context) {
    int currentPageIndex = widget.initialPageIndex;
    ColorScheme colorScheme = Theme.of(context).colorScheme;

    return NavigationBar(
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.person_add), label: 'Invites'),
        NavigationDestination(icon: Icon(Icons.question_mark), label: 'Help'),
        NavigationDestination(icon: Icon(Icons.logout), label: 'Sign out')
      ],
      selectedIndex: currentPageIndex,
      onDestinationSelected: (int index) async {
        if (index == currentPageIndex) return;

        setState(() {
          currentPageIndex = index;
        });

        if (index == 0) {
          Navigator.pushNamedAndRemoveUntil(
              context, '/overview', (Route<dynamic> route) => false);
        } else if (index == 1) {
          Navigator.pushNamedAndRemoveUntil(
              context, '/invites', (Route<dynamic> route) => false);
        } else if (index == 2) {
          Navigator.pushNamedAndRemoveUntil(
              context, '/help', (Route<dynamic> route) => false);
        } else if (index == 3) {
          await FirebaseAuth.instance.signOut();
          // ignore: use_build_context_synchronously
          Navigator.pushNamedAndRemoveUntil(
              context, '/sign-in', (Route<dynamic> route) => false);
        }
      },
      backgroundColor: colorScheme.onPrimary,
      indicatorColor: colorScheme.secondary.withOpacity(0.2),
    );
  }
}
