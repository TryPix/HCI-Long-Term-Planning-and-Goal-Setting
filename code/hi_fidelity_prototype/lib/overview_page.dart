import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/custom_drawer.dart';
import 'package:hi_fidelity_prototype/custom_navbar.dart';
import 'package:hi_fidelity_prototype/globals.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/goal_creator.dart';
import 'package:hi_fidelity_prototype/util.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  Future<List<Goal>?>? goalsFuture;
  bool isLoading = true;
  String currentUserID = FirebaseAuth.instance.currentUser?.uid ?? '';

  int currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchGoals();
  }

  Future<void> fetchGoals() async {
    setState(() {
      goalsFuture =
          getAllGoals(currentUserID); // Re-fetch the data and update the future
    });
    return Future.delayed(const Duration(seconds: 0));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
        appBar: AppBar(
          title: const Text('Long Term Goals'),
        ),
        endDrawer: !testB ? const CustomDrawer() : null,
        bottomNavigationBar:
            testB ? const CustomNavbar(initialPageIndex: 0) : null,
        floatingActionButton: bigPlusButton ? FloatingActionButton.large(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GoalCreator()),
            );
          },
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: const CircleBorder(),
          splashColor: colorScheme.secondary,
          child: const Icon(Icons.add),
        ) : FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GoalCreator()),
            );
          },
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: const CircleBorder(),
          splashColor: colorScheme.secondary,
          child: const Icon(Icons.add),
        )
        
        ,
        body: FutureBuilder<List<Goal>?>(
          future: goalsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child:
                      CircularProgressIndicator()); // Show loading while fetching
            } else if (snapshot.hasError) {
              return const Center(child: Text('Error fetching goals'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return RefreshIndicator(
                onRefresh: fetchGoals,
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
              final goals = snapshot.data!;
              return RefreshIndicator(
                onRefresh: fetchGoals,
                child: ListView.builder(
                    padding: const EdgeInsets.only(
                        left: 5.0, right: 5.0, top: 16.0, bottom: 16.0),
                    itemCount: goals.length + 1,
                    itemBuilder: (context, index) {
                      if (index == goals.length) {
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

                      final goal = goals[index];
                      return Column(
                        children: [
                          goal.render(context, goal),
                          SizedBox(
                            height: showMentalLoad ? 32.0 : 0.0,
                          )
                        ],
                      );
                    }),
              );
            }
          },
        ));
  }
}
