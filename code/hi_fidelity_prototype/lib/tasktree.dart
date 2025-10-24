import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/task.dart';
import 'package:hi_fidelity_prototype/globals.dart';

class Tasktree {
  List<Task> tasks;
  String owner;

  // some variables that change the look of interface.
  double borderWidthMonths = 0.5;
  double borderWidthYears = 1.5;


  double maxHeight =
      100.0; // height of rectangle or radius of circle depending on what is chosen
  double maxWidthSquare = 150.0; //width of rectangle

  Tasktree({required this.tasks, required this.owner});

  // No tasks in tree
  Widget treeWithNoTasks = Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Padding(
        padding: const EdgeInsets.only(top: 175),
        child: RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(fontSize: 20, color: Colors.black), // Base style
            children: [
              TextSpan(
                text: "Add your first task below!", // Regular part
                style: TextStyle(fontWeight: FontWeight.normal),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  String toString() {
    return "Owner: $owner Tasks: $tasks";
  }

  //empties tree (oh noooo)
  emptyTree() {
    tasks.clear();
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

  bool contains(Task task) {
    return tasks.contains(task);
  }

  void sortTasks(List<Task> tasks) {
    tasks.sort((a, b) {
      int dateComparison = a.date.compareTo(b.date);
      if (dateComparison != 0) {
        return dateComparison;
      } else {
        int aPriority = 0;
        int bPriority = 0;
        if (a.priority == "high priority") {
          aPriority = 3;
        } else if (a.priority == "mid priority") {
          aPriority = 2;
        } else if (a.priority == "low priority") {
          aPriority = 1;
        }
        if (b.priority == "high priority") {
          bPriority = 3;
        } else if (b.priority == "mid priority") {
          bPriority = 2;
        } else if (b.priority == "low priority") {
          bPriority = 1;
        }
        return bPriority - aPriority;
      }
    });
  }

  bool removeTask(Task task) {
    return tasks.remove(task);
  }

  bool markTaskAsComplete(Task task) {
    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i] == task) {
        return task.complete();
      }
    }
    return false;
  }

  bool markTaskAsIncomplete(Task task) {
    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i] == task) {
        return task.incomplete();
      }
    }
    return false;
  }

  DateTime getSmallestDateOfAllTasks() {
    return tasks[0].date;
  }

  DateTime getBiggestDateOfAllTasks() {
    return tasks[tasks.length - 1].date;
  }

  Widget renderTree(BuildContext context, Goal goal, bool showCompletedtasks) {
    debugPrint('Rendering tasktree');

    if (tasks.isEmpty) {
      debugPrint('Nothing to print since tasktree is empty');
      return treeWithNoTasks;
    }

    return SingleChildScrollView(
        padding: const EdgeInsets.only(top: 5, bottom: 75, right: 5, left: 5),
        child: Column(
            children: generateYearColumns(context, goal, showCompletedtasks)));
  }

  // Convert Tasktree to Map (for Firestore)
  Map<String, dynamic> toMap() {
    // Convert each Task object in the tasks list to a map
    return {
      'owner': owner,
      'tasks': tasks.map((task) => task.toMap()).toList(),
    };
  }

  factory Tasktree.fromMap(Map<String, dynamic> map) {
    // Convert the list of maps back to a list of Task objects
    try {
      return Tasktree(
        owner: map['owner'] ?? '',
        tasks: List<Task>.from(
          map['tasks']?.map((taskMap) => Task.fromMap(taskMap)) ?? [],
        ),
      );
    } catch (e) {
      debugPrint("tasktree_list: $e");
      rethrow;
    }
  }

  List<SizedBox> generateYearColumns(
      BuildContext context, Goal goal, bool showCompletedtasks) {
    int smallestYear = getSmallestDateOfAllTasks().year;
    int biggestYear = getBiggestDateOfAllTasks().year;

    List<int> listOfAllYears = [];

    for (int i = biggestYear; i >= smallestYear; i--) {
      listOfAllYears.add(i);
    }

    if (reverseTasktree) {
      List<int> listOfAllYearsreversed = [];
      for (int i = 0; i < listOfAllYears.length; i++) {
        listOfAllYearsreversed
            .add(listOfAllYears[listOfAllYears.length - 1 - i]);
      }
      listOfAllYears = listOfAllYearsreversed;
    }

    return listOfAllYears
        .map(
          (year) => SizedBox(
            width: double.infinity,
            child: Stack(
              alignment:
                  reverseTasktree ? Alignment.topLeft : Alignment.bottomLeft,
              children: [
                Column(
                  children: generateMonthColumns(
                      context, year, goal, showCompletedtasks),
                ),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      border: reverseTasktree
                          ? Border(top: BorderSide(width: borderWidthYears))
                          : Border(
                              bottom: BorderSide(width: borderWidthYears))),
                  padding: const EdgeInsets.all(5),
                  child: RichText(
                    text: TextSpan(
                      text: (year.toString()),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                          color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  List<Container> generateMonthColumns(
      BuildContext context, int year, Goal goal, bool showCompletedtasks) {
    List<String> listOfAllMonths = [
      "December",
      "November",
      "October",
      "September",
      "August",
      "July",
      "June",
      "May",
      "April",
      "March",
      "February",
      "January"
    ]; //lul

    if (year == getSmallestDateOfAllTasks().year) {
      int smallestMonth = getSmallestDateOfAllTasks().month;
      for (int i = 1; i < smallestMonth; i++) {
        listOfAllMonths.removeAt(listOfAllMonths.length - 1);
      }
    }
    if (year == getBiggestDateOfAllTasks().year) {
      int biggestMonth = getBiggestDateOfAllTasks().month;
      for (int i = 12; i > biggestMonth; i--) {
        listOfAllMonths.removeAt(0);
      }
    }

    if (reverseTasktree) {
      List<String> listOfAllMonthsreversed = [];
      for (int i = 0; i < listOfAllMonths.length; i++) {
        listOfAllMonthsreversed
            .add(listOfAllMonths[listOfAllMonths.length - 1 - i]);
      }
      listOfAllMonths = listOfAllMonthsreversed;
    }

    return listOfAllMonths
        .map(
          (monthString) => Container(
            padding: const EdgeInsets.only(bottom: 10, top: 10),
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        color: Colors.black, width: borderWidthMonths))),
            child: Stack(
              alignment:
                  reverseTasktree ? Alignment.topRight : Alignment.bottomRight,
              children: [
                Column(
                    children: generateTaskColumns(
                        context, year, monthString, goal, showCompletedtasks)),
                Container(
                  padding: const EdgeInsets.all(5),
                  child: RichText(
                    text: TextSpan(
                      text: (monthString),
                      style: const TextStyle(
                          fontWeight: FontWeight.w200,
                          fontSize: 15,
                          color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  List<Container> generateTaskColumns(BuildContext context, int year,
      String month, Goal goal, bool showCompletedtasks) {
    int monthInt = extractMonth(month);

    List<List<Task>> allToBeRenderedTasks = [];

    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i].getMonth() == monthInt && tasks[i].getYear() == year) {
        if (allToBeRenderedTasks.isNotEmpty &&
            allToBeRenderedTasks[0].isNotEmpty &&
            allToBeRenderedTasks[0][0].date == tasks[i].date) {
          allToBeRenderedTasks[0].add(tasks[i]);
        } else {
          allToBeRenderedTasks.insert(0, []);
          allToBeRenderedTasks[0].add(tasks[i]);
        }
      }
    }

    if (allToBeRenderedTasks.isEmpty) {
      return [Container()];
    }

    if (!showCompletedtasks) {
      allToBeRenderedTasks = allToBeRenderedTasks
          .map((taskList) => taskList.where((t) => !t.isCompleted).toList())
          .toList();
    }

    if (reverseTasktree) {
      List<List<Task>> allToBeRenderedTasksReversed = [];
      for (int i = 0; i < allToBeRenderedTasks.length; i++) {
        allToBeRenderedTasksReversed
            .add(allToBeRenderedTasks[allToBeRenderedTasks.length - 1 - i]);
      }
      allToBeRenderedTasks = allToBeRenderedTasksReversed;
    }

    return allToBeRenderedTasks
        .map((sameDateTasks) => Container(
            width: double.infinity,
            alignment: Alignment.center,
            child: SingleChildScrollView(
                padding: const EdgeInsets.only(left: 40, right: 40),
                scrollDirection: Axis.horizontal,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: generateTasks(context, sameDateTasks, goal)))))
        .toList();
  }

  List<Container> generateTasks(
      BuildContext context, List<Task> tasksToRender, Goal goal) {
    return tasksToRender
        .map((task) => Container(
            alignment: Alignment.center,
            child: task.renderTask(
                context, maxWidthSquare, maxHeight, goal, shapeOfTasks, resizeTasks)))
        .toList();
  }

  //I dont even care anymore
  int extractMonth(String month) {
    if (month == "January") {
      return 1;
    }
    if (month == "February") {
      return 2;
    }
    if (month == "March") {
      return 3;
    }
    if (month == "April") {
      return 4;
    }
    if (month == "May") {
      return 5;
    }
    if (month == "June") {
      return 6;
    }
    if (month == "July") {
      return 7;
    }
    if (month == "August") {
      return 8;
    }
    if (month == "September") {
      return 9;
    }
    if (month == "October") {
      return 10;
    }
    if (month == "November") {
      return 11;
    }
    if (month == "December") {
      return 12;
    }
    return 0;
  }
}
