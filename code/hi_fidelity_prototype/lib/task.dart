import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/task_viewer.dart';
import 'package:hi_fidelity_prototype/util.dart';
import 'package:intl/intl.dart';
import 'package:hi_fidelity_prototype/task_editor.dart';
import 'package:hi_fidelity_prototype/globals.dart';

class Task {
  String title;
  DateTime date;
  int perceivedMentalLoad;
  int actualMentalLoad;
  String priority;
  String notes;

  String creator;

  bool isCompleted;

  Task({
    required this.title,
    required this.date,
    required this.perceivedMentalLoad,
    required this.actualMentalLoad,
    required this.priority,
    required this.notes,
    required this.creator,
    this.isCompleted = false,
  });

  bool complete() {
    if (isCompleted) {
      return false;
    } else {
      isCompleted = true;
      return true;
    }
  }

  bool incomplete() {
    if (!isCompleted) {
      return false;
    } else {
      isCompleted = false;
      return true;
    }
  }

  Widget openTaskEditingWindow(BuildContext context, Goal goal) {
    return Taskeditor(task: this, goal: goal).build(context);
  }

  Widget renderTaskForTaskpool(BuildContext context, Goal goal) {
    return MaterialButton(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        width: double.infinity,
        height: 90.0,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: priorityColors[priority],
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                  fontSize: 20, color: Colors.black), // Base style
              children: [
                TextSpan(
                  text: '$title\n', // Regular part
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '$creator\n', // Bold part
                  style: const TextStyle(
                      fontWeight: FontWeight.normal, fontSize: 14),
                ),
                TextSpan(
                  text: '${DateFormat('dd/MM').format(date)}\n', // Bold part
                  style: const TextStyle(
                      fontWeight: FontWeight.normal, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => TaskViewer(goal: goal, task: this)),
          // builder: (context) => Taskeditor(task: this, goal: goal)),
        );
      },
    );
  }

  // function should take a shape, like circle and rectangle
  Widget renderTask(BuildContext context, double maxWidth, double maxHeight,
      Goal goal, ShapeOfTasks shape, bool resize) {
    return MaterialButton(
      padding: const EdgeInsets.only(bottom: 5, top: 5, left: 5, right: 5),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: Container(
                width: (shape == ShapeOfTasks.Circle)
                    ? maxHeight
                    : resize
                        ? null
                        : maxWidth,
                height: (shape == ShapeOfTasks.Circle)
                    ? maxHeight
                    : resize
                        ? null
                        : maxHeight,
                alignment: Alignment.center,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.only(
                          top: 10, bottom: 5, left: 15, right: 15),
                      alignment: Alignment.center,
                      decoration: (shape == ShapeOfTasks.Circle)
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              color: priorityColors[priority],
                            )
                          : BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: priorityColors[priority],
                            ), // Makes it a square with rounded edges
                      child: Container(
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              alignment: Alignment.center,
                              //padding: const EdgeInsets.only(top: 4),
                              child: ConstrainedBox(
                                constraints:
                                    BoxConstraints(maxHeight: maxHeight - 32),
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 4,
                                  text: TextSpan(
                                    text: title,
                                    style: TextStyle(
                                        decoration: isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.black),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              alignment: Alignment.center,
                              //padding: const EdgeInsets.only(top: 4, bottom: 3),
                              child: RichText(
                                text: TextSpan(
                                  text: (DateFormat('dd/MM').format(date)),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      color: Colors.black),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: isCompleted
                            ? (shape == ShapeOfTasks.Circle)
                                ? const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color.fromARGB(180, 123, 117, 117),
                                  )
                                : BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color.fromARGB(180, 123, 117, 117),
                                  )
                            : null),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      onPressed: () async {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => TaskViewer(goal: goal, task: this)),
          // builder: (context) => Taskeditor(task: this, goal: goal)),
        );
      },
    );
  }

  void printTask() {
    debugPrint('Task: $title');
    debugPrint('Date: $date');
    debugPrint('Perceived Mental load: $perceivedMentalLoad');
    debugPrint('Actual Mental load: $actualMentalLoad');
    debugPrint('Priority: $priority');
    debugPrint('Notes: $notes');
    debugPrint('Completed: $isCompleted');
  }

  // Convert Task to Map (for Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date.toIso8601String(),
      'perceivedMentalLoad': perceivedMentalLoad,
      'actualMentalLoad': actualMentalLoad,
      'priority': priority,
      'notes': notes,
      'creator': creator,
      'isCompleted': isCompleted,
    };
  }

  // Create Task from Map (Firestore will use this to deserialize)
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map['title'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      perceivedMentalLoad: map['perceivedMentalLoad'] ?? 0,
      actualMentalLoad: map['actualMentalLoad'] ?? 0,
      priority: map['priority'] ?? '',
      notes: map['notes'] ?? '',
      creator: map['creator'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  int getMonth() {
    return date.month;
  }

  int getYear() {
    return date.year;
  }
}
