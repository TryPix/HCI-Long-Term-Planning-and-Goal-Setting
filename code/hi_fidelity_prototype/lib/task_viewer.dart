import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/main.dart';
import 'package:hi_fidelity_prototype/task.dart';
import 'package:hi_fidelity_prototype/task_editor.dart';
import 'package:intl/intl.dart';

class TaskViewer extends StatelessWidget {
  final Goal goal;
  final Task task;
  final formKey = GlobalKey<FormBuilderState>();

  TaskViewer({super.key, required this.goal, required this.task});

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? '';

    // Helper function to build the info boxes with borders
    Widget buildInfoBox(String label, String value) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey), // Border color
          borderRadius: BorderRadius.circular(10.0), // Rounded corners
        ),
        padding: const EdgeInsets.all(12.0), // Inner padding
        margin:
            const EdgeInsets.symmetric(vertical: 8.0), // Margin between boxes
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4.0),
            Text(value),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
        backgroundColor: Theme.of(context).hoverColor.withOpacity(0.5),
        scrolledUnderElevation: 0.0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => Taskeditor(task: task, goal: goal)),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: null,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildInfoBox('Date:', DateFormat('dd/MM').format(task.date)),
              buildInfoBox('Mental Load:', '${task.perceivedMentalLoad}'),
              buildInfoBox('Priority:', task.priority),
              if (task.notes.isNotEmpty) buildInfoBox('Notes:', task.notes),
              const SizedBox(height: 24.0), // Spacing before buttons

              // When the task is in the taskpool
              if (goal.taskpool.tasks.contains(task)) ...[
                // Buttons side by side: Take Task from Taskpool and Delete Task
                Row(
                  children: [
                    // Take Task from Taskpool Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          goal.tasktrees.addTaskToTree(userEmail, task);
                          goal.taskpool.tasks.remove(task);

                          goal.updateGoal();

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => MyHomePage(
                                    initialPageIndex: 0, goal: goal)),
                            ModalRoute.withName('/overview'),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.blue.shade300, // Softer blue color
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                        ),
                        child: const Text(
                          'Take from Taskpool',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0), // Spacing between buttons

                    // Delete Task Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          goal.taskpool.tasks.remove(task);

                          goal.updateGoal();

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => MyHomePage(
                                    initialPageIndex: 0, goal: goal)),
                            ModalRoute.withName('/overview'),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.red.shade300, // Softer red color
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                        ),
                        child: const Text(
                          'Delete Task',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // When the task is in the user's tasktree
              if (goal.tasktrees.contains(userEmail, task)) ...[
                // Buttons side by side: Delete Task and Mark as Complete/Incomplete
                Row(
                  children: [
                    // Mark Task as Complete/Incomplete Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (task.isCompleted) {
                            goal.tasktrees.markAsIncomplete(userEmail, task);
                            goal.updateGoal();
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => MyHomePage(
                                      initialPageIndex: 0, goal: goal)),
                              ModalRoute.withName('/overview'),
                            );
                          } else {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text(
                                      'How mentally taxing was this task?'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'load-o-meter',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                          Tooltip(
                                            message:
                                                'This slider helps you choose how much mental load this task required: 0 = low, 10 = high',
                                            triggerMode: TooltipTriggerMode.tap,
                                            child: Icon(
                                                Icons.help_outline_sharp,
                                                color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                      FormBuilder(
                                        key: formKey,
                                        child: FormBuilderSlider(
                                          name: 'actual_mental_load',
                                          decoration: const InputDecoration(
                                            border: OutlineInputBorder(),
                                          ),
                                          initialValue: 5,
                                          min: 0,
                                          max: 10,
                                          divisions: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context)
                                            .pop(); // Close the dialog
                                      },
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        if (formKey.currentState
                                                ?.saveAndValidate() ??
                                            false) {
                                          var formValues =
                                              formKey.currentState?.value;

                                          debugPrint(formValues?['actual_mental_load'].toString());

                                          int actualMentalLoad = formValues?['actual_mental_load'].toInt();
                                          task.actualMentalLoad = actualMentalLoad;
                                        }

                                        goal.tasktrees
                                            .markAsComplete(userEmail, task);

                                        goal.updateGoal();

                                        Navigator.pushAndRemoveUntil(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => MyHomePage(
                                                  initialPageIndex: 0,
                                                  goal: goal)),
                                          ModalRoute.withName('/overview'),
                                        );
                                      },
                                      child: const Text(
                                        'Complete Task',
                                        style: TextStyle(color: Colors.green),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: task.isCompleted
                              ? Colors.orange.shade300
                              : Colors.green.shade300, // Softer colors
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                        ),
                        child: Text(
                          task.isCompleted
                              ? 'Mark as Incomplete'
                              : 'Mark as Complete',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0), // Spacing between buttons

                    // Delete Task Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          goal.tasktrees.removeTask(userEmail, task);

                          goal.updateGoal();

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => MyHomePage(
                                    initialPageIndex: 0, goal: goal)),
                            ModalRoute.withName('/overview'),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.red.shade300, // Softer red color
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                        ),
                        child: const Text(
                          'Delete Task',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
