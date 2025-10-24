import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/util.dart';

class TaskpoolPage extends StatefulWidget {
  final Goal goal;
  const TaskpoolPage({super.key, required this.goal});

  @override
  State<TaskpoolPage> createState() => _TaskpoolPageState();
}

class _TaskpoolPageState extends State<TaskpoolPage> {
  Future<Goal?>? goalsFuture;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGoal();
  }

  Future<void> fetchGoal() async {
    setState(() {
      goalsFuture = getGoalById(
          widget.goal.goalID); // Re-fetch the data and update the future
    });
    return Future.delayed(const Duration(seconds: 0));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Goal?>(
      future: goalsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child:
                  CircularProgressIndicator()); // Show loading while fetching
        } else if (snapshot.hasError) {
          return const Center(child: Text('Error fetching goals'));
        } else if (!snapshot.hasData) {
          return RefreshIndicator(
            onRefresh: fetchGoal,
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
                          style:
                              TextStyle(fontSize: 16), // Optional: Add styling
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
          final goal = snapshot.data!;
          return RefreshIndicator(
            onRefresh: fetchGoal,
            child: goal.taskpool.render(context, goal),
          );
        }
      },
    );
  }
}
