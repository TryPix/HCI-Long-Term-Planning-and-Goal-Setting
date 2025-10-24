import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/globals.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/util.dart';

// Simply the page in which the tasktree is displayed
class TaskTreePage extends StatefulWidget {
  final Goal goal;

  const TaskTreePage({super.key, required this.goal});

  @override
  State<TaskTreePage> createState() => _TaskTreePageState();
}

class _TaskTreePageState extends State<TaskTreePage> {
  Future<Goal?>? goalsFuture;
  bool showCompletedtasks = showCompletedTaskByDefault;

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
    Goal goal = widget.goal;
    String currentEmail = FirebaseAuth.instance.currentUser?.email ?? '';
    return Stack(
      children: [
        Container(
            child: widget.goal.tasktrees.renderTree(context, widget.goal,
                FirebaseAuth.instance.currentUser?.email ?? '', showCompletedtasks)),
        Container(
          padding: const EdgeInsets.only(right: 5, top: 2),
          alignment: Alignment.topRight,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                showCompletedtasks = !showCompletedtasks;
              });
            }, 
            child: showCompletedtasks ? const Icon(Icons.visibility) : const Icon(Icons.visibility_off)
          ),
        ),
        if (goal.taskpool.tasks.isEmpty &&
            goal.tasktrees.isTreeComplete(currentEmail) && goal.usersWithAccess[0] == FirebaseAuth.instance.currentUser?.uid)
          Container(
              padding: const EdgeInsets.only(right: 5, top: 50),
              alignment: Alignment.topRight,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Confirm goal completion'),
                        content: const Text(
                            'Are you sure the goal is fully complete?'),
                        actions: [
                          TextButton(
                            onPressed: () {

                              goal.deleteGoal();
                              Navigator.pushNamedAndRemoveUntil(context, '/overview', (Route<dynamic> route) => false);
                            },
                            child: const Text(
                              'Yes',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          // Cancel Button
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Close the dialog
                            },
                            child: const Text('No'),
                          ),
                          // Delete Button
                        ],
                      );
                    },
                  );
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                      Theme.of(context).colorScheme.primary),
                ),
                child: Icon(
                  Icons.check, // This is the delete icon
                  color: Theme.of(context)
                      .colorScheme
                      .onPrimary, // Set icon color (optional)
                ),
              )),
        if (showDeleteTree) Container(
          padding: const EdgeInsets.only(left: 5, bottom: 2),
          alignment: Alignment.bottomLeft,
          child: ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirm Deletion'),
                    content: const Text(
                        'Are you sure you want to delete the entire tree? This action cannot be reverted!'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          widget.goal.tasktrees.emptyTree(
                              FirebaseAuth.instance.currentUser?.email ?? '');
                          Navigator.of(context).pop(); // Close the dialog
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tree deleted!')),
                          );
                          reload();
                        },
                        child: const Text(
                          'Yes',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      // Cancel Button
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Close the dialog
                        },
                        child: const Text('No'),
                      ),
                      // Delete Button
                    ],
                  );
                },
              );
            },
            child: const Icon(
              Icons.delete, // This is the delete icon
              color: Colors.black, // Set icon color (optional)
            ),
          ),
        )
      ],
    );
  }

  void reload() {
    setState(() {});
  }
}
