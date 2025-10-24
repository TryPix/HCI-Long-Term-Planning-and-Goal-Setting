import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/custom_drawer.dart';
import 'package:hi_fidelity_prototype/custom_navbar.dart';
import 'package:hi_fidelity_prototype/globals.dart';
import 'package:hi_fidelity_prototype/invite.dart';

import 'util.dart';

class InvitesPage extends StatefulWidget {
  const InvitesPage({super.key});

  @override
  State<InvitesPage> createState() => _InvitesPageState();
}

class _InvitesPageState extends State<InvitesPage> {
  Future<List<Invite>?>? invitesFuture;
  bool isLoading = true;
  String currentEmail = FirebaseAuth.instance.currentUser?.email ?? '';
  String currentId = FirebaseAuth.instance.currentUser?.uid ?? '';



  @override
  void initState() {
    super.initState();
    fetchInvites();
  }

  Future<void> fetchInvites() async {
    setState(() {
      invitesFuture =
          getAllInvites(currentEmail); // Re-fetch the data and update the future
    });
    return Future.delayed(const Duration(seconds: 0));
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
        appBar: AppBar(
          title: const Text('Goal invites'),
        ),
        endDrawer: !testB ? const CustomDrawer() : null,
        bottomNavigationBar: testB ? const CustomNavbar(initialPageIndex: 1) : null,
        body: FutureBuilder<List<Invite>?>(
          future: invitesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child:
                      CircularProgressIndicator()); // Show loading while fetching
            } else if (snapshot.hasError) {
              return const Center(child: Text('Error fetching invites'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return RefreshIndicator(
                onRefresh: fetchInvites,
                child: SingleChildScrollView(
                  physics:
                      const AlwaysScrollableScrollPhysics(), // Ensures the scroll view is always scrollable
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context)
                          .size
                          .height, // Ensure it fills the screen
                    ),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 16.0),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Column(
                          children: [
                            Text(
                              "Swipe down to refresh",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 16), // Optional: Add styling
                            ),
                            SizedBox(
                                height:
                                    8), // Add some spacing between the text and the icon
                            Icon(
                              Icons.arrow_downward, // Downward arrow icon
                              size: 24, // Icon size
                              color: Colors.grey, // Icon color
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            } else {
              final invites = snapshot.data!;
              return RefreshIndicator(
                onRefresh: fetchInvites,
                child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: invites.length + 1,
                    itemBuilder: (context, index) {
                      if (index == invites.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize
                                .min, // Ensures the column takes minimal space
                            children: [
                              Text(
                                "Swipe down to refresh",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 16), // Optional: Add styling
                              ),
                              SizedBox(
                                  height:
                                      8), // Add some spacing between the text and the icon
                              Icon(
                                Icons.arrow_downward, // Downward arrow icon
                                size: 24, // Icon size
                                color: Colors.grey, // Icon color
                              ),
                            ],
                          ),
                        );
                      }

                      final invite = invites[index];
                      return invite.render(context, currentId, fetchInvites);
                    }),
              );
            }
          },
        ));
  }
}
