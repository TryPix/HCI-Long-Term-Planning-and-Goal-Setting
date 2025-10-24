import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/globals.dart';
import 'package:hi_fidelity_prototype/main.dart';
import 'package:hi_fidelity_prototype/taskpool.dart';
import 'package:hi_fidelity_prototype/tasktree_list.dart';
import 'package:hi_fidelity_prototype/util.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class Goal {
  String goalID; // this is required for Firestore!
  String title;
  TasktreeList tasktrees;
  Taskpool taskpool;
  List<String> usersWithAccess;
  List<String> invitedUsers;

  Goal({
    required this.goalID,
    required this.title,
    required this.tasktrees,
    required this.taskpool,
    required this.usersWithAccess,
    required this.invitedUsers,
  });

  Future<String?> saveGoal() async {
    try {
      final goalCollection = FirebaseFirestore.instance.collection('goals');

      // Save the goal and get the document reference
      final docRef = await goalCollection.add(toMap());
      debugPrint("Goal added with ID: ${docRef.id}");
      return docRef.id; // Return the document ID
    } catch (e) {
      debugPrint("Error adding goal: $e");
      return null; // Return null if an error occurs
    }
  }

  // PK: added this method to update the goal in Firestore
  // This function should be called after the goal has been updated
  Future<void> updateGoal() async {
    try {
      await FirebaseFirestore.instance
          .collection('goals')
          .doc(goalID)
          .update(toMap());
      debugPrint("Goal updated successfully");
    } catch (e) {
      debugPrint("Error updating goal: $e");
    }
  }

  Future<void> deleteGoal() async {
    try {
      final goalsCollection = FirebaseFirestore.instance.collection('goals');
      await goalsCollection.doc(goalID).delete();
      debugPrint('Goal with ID $goalID successfully deleted.');
    } catch (e) {
      debugPrint('Error deleting goal: $e');
    }
  }

  // Convert Goal to Map (for Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'tasktreelist': tasktrees.toMap(),
      'taskpool': taskpool.toMap(),
      'usersWithAccess': usersWithAccess,
      'invitedUsers': invitedUsers,
    };
  }

  // Create Goal from Map (Firestore will use this to deserialize)
  // IMPORTANT: observe the goalID parameter. This is an ID that firestore generates, and you must fetch it to
  // create the goal object!
  factory Goal.fromMap(Map<String, dynamic> map, String goalID) {
    return Goal(
      goalID: goalID,
      title: map['title'] ?? '',
      tasktrees: TasktreeList.fromMap(map['tasktreelist'] ?? {}),
      taskpool: Taskpool.fromMap(map['taskpool'] ?? {}),
      usersWithAccess: List<String>.from(map['usersWithAccess'] ?? []),
      invitedUsers: List<String>.from(map['invitedUsers'] ?? []),
    );
  }

  MaterialButton render(BuildContext context, Goal goal) {
    String currentEmail = FirebaseAuth.instance.currentUser?.email ?? '';
    var tasks = tasktrees.getTreeOfOwner(currentEmail)?.tasks;

    var completeTasks = tasks!.where((task) => task.isCompleted).toList();

    double totalActualMentalLoad = completeTasks.isEmpty
        ? 0
        : completeTasks.fold(0.0, (s, task) => s + task.actualMentalLoad) /
            completeTasks.length /
            10;

    double totalPerceivedMentalLoad = tasks.isEmpty
        ? 0
        : tasks.fold(0.0, (s, task) => s + task.perceivedMentalLoad) /
            tasks.length /
            10;

    return MaterialButton(
      child: compactGoalInterface
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 80.0),
              child: Stack(
                children: [
                  Container(
                    //margin: const EdgeInsets.only(bottom: 10),
                    width: double.infinity,
                    height: 80.0,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.blue.shade300.withOpacity(0.5),
                    ),
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.only(left: 10),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7.0, bottom: 16.0, left: 0.0, right: 16.0),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              fontSize: 20, color: Colors.black), // Base style
                          children: [
                            TextSpan(
                              text: goal.title, // Regular part
                              style: const TextStyle(
                                  fontWeight: FontWeight.normal),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: double.infinity,
                    alignment: Alignment.bottomLeft,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.only(top: 2),
                          width: double.infinity,
                          child: LinearPercentIndicator(
                            animation: true,
                            animationDuration: 1000,
                            lineHeight: 20.0,
                            percent: totalPerceivedMentalLoad,
                            center: const Text("perceived load"),
                            progressColor: totalPerceivedMentalLoad < 0.3
                                ? priorityColors['low priority']
                                : (totalPerceivedMentalLoad < 0.8
                                    ? priorityColors['mid priority']
                                    : priorityColors['high priority']),
                            barRadius: const Radius.circular(20),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(top: 2, bottom: 5),
                          width: double.infinity,
                          child: LinearPercentIndicator(
                            animation: true,
                            animationDuration: 1000,
                            lineHeight: 20.0,
                            percent: totalActualMentalLoad,
                            center: const Text("actual load"),
                            progressColor: totalActualMentalLoad < 0.3
                                ? priorityColors['low priority']
                                : (totalActualMentalLoad < 0.8
                                    ? priorityColors['mid priority']
                                    : priorityColors['high priority']),
                            barRadius: const Radius.circular(20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  width: double.infinity,
                  height: 80.0,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.blue.shade300.withOpacity(0.5),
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
                          const TextSpan(
                            text: "Goal: ", // Bold part
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: goal.title, // Regular part
                            style:
                                const TextStyle(fontWeight: FontWeight.normal),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: LinearPercentIndicator(
                    animation: true,
                    animationDuration: 1000,
                    lineHeight: 20.0,
                    percent: totalPerceivedMentalLoad,
                    center: const Text("perceived load"),
                    progressColor: totalPerceivedMentalLoad < 0.3
                        ? priorityColors['low priority']
                        : (totalPerceivedMentalLoad < 0.8
                            ? priorityColors['mid priority']
                            : priorityColors['high priority']),
                    barRadius: const Radius.circular(20),
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                SizedBox(
                  width: double.infinity,
                  child: LinearPercentIndicator(
                    animation: true,
                    animationDuration: 1000,
                    lineHeight: 20.0,
                    percent: totalActualMentalLoad,
                    center: const Text("actual load"),
                    progressColor: totalActualMentalLoad < 0.3
                        ? priorityColors['low priority']
                        : (totalActualMentalLoad < 0.8
                            ? priorityColors['mid priority']
                            : priorityColors['high priority']),
                    barRadius: const Radius.circular(20),
                  ),
                ),
              ],
            ),
      onPressed: () async {
        goal = (await getGoalById(goal
            .goalID))!; // Have to do this, as sometimes the passed goal is incorrect...
        Navigator.push(
          // ignore: use_build_context_synchronously
          context,
          MaterialPageRoute(
            builder: (context) => MyHomePage(
              initialPageIndex: 0,
              goal: goal,
            ), // Replace with your HomePage widget
          ),
        );
      },
    );
  }
}
