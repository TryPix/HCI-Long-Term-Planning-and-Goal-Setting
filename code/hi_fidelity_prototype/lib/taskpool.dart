import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/task.dart';

class Taskpool {
  List<Task> tasks;

  Taskpool({
    required this.tasks,
  });

  // Convert Taskpool to Map (for Firestore)
  Map<String, dynamic> toMap() {
    // Convert each Task object in the tasks list to a map
    return {
      'tasks': tasks.map((task) => task.toMap()).toList(),
    };
  }

  // Create Taskpool from Map (Firestore will use this to deserialize)
  factory Taskpool.fromMap(Map<String, dynamic> map) {
    // Convert the list of maps back to a list of Task objects
    return Taskpool(
      tasks: List<Task>.from(
        map['tasks']?.map((taskMap) => Task.fromMap(taskMap)) ?? [],
      ),
    );
  }

  addTask(Task newTask) {
    tasks.add(newTask);
    sortTasks(tasks);
    printTasklist(tasks);
  }

  void printTasklist(List<Task> tasks) {
    debugPrint('PK: Printing Tasklist:');
    for (var task in tasks) {
      debugPrint(
          '\tTask: ${task.title}\tDate: ${task.date}\tPriority: ${task.priority}');
    }
  }

  void sortTasks(List<Task> tasks) {
    tasks.sort((a, b) {
      int dateComparison = a.date.compareTo(b.date);
      if (dateComparison != 0) {
        return dateComparison;
      } else {
        return a.priority.compareTo(b.priority);
      }
    });
  }

  Widget render(BuildContext context, Goal goal) {
    return ListView.builder(
        padding: const EdgeInsets.only(
            left: 5.0, right: 5.0, top: 16.0, bottom: 16.0),
        itemCount: tasks.length + 1,
        itemBuilder: (context, index) {
          if (index == tasks.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize:
                    MainAxisSize.min, // Ensures the column takes minimal space
                children: [
                  Text(
                    "Swipe down to refresh",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16), // Optional: Add styling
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

          final task = tasks[index];
          return task.renderTaskForTaskpool(context, goal);
        });
  }
}
