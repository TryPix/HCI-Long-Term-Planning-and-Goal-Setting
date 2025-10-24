import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/task.dart';
import 'package:hi_fidelity_prototype/tasktree.dart';

class TasktreeList {
  List<Tasktree> tasktrees = [];

  TasktreeList(List<String> invitedUsers) {
    for (int i = 0; i < invitedUsers.length; i++) {
      tasktrees.add(Tasktree(tasks: [], owner: invitedUsers[i]));
    }
  }

  Tasktree? getTreeOfOwner(String email) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == email) {
        return tasktrees[i];
      }
    }
    return null;
  }

  void addTaskToTree(String user, Task task) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        tasktrees[i].addTask(task);
        return;
      }
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'tasktrees': tasktrees.map((entry) => entry.toMap()).toList(),
    };
  }

  factory TasktreeList.fromMap(Map<String, dynamic> map) {
    try {
      List<Tasktree> tasktreesUnmapped = List<Tasktree>.from(
        map['tasktrees']?.map((tasktreeMap) => Tasktree.fromMap(tasktreeMap)) ??
            [],
      );
      List<String> users = [];
      for (int i = 0; i < tasktreesUnmapped.length; i++) {
        users.add(tasktreesUnmapped[i].owner);
      }
      debugPrint(users.toString());
      TasktreeList newTaskTreeList = TasktreeList(users);
      newTaskTreeList.tasktrees = tasktreesUnmapped;
      debugPrint(tasktreesUnmapped.toString());
      return newTaskTreeList;
    } catch (e) {
      debugPrint("tasktree_list: $e");
      rethrow;
    }
  }

  Widget renderTree(
      BuildContext context, Goal goal, String user, bool showCompletedtasks) {
    for (int i = 0; i < tasktrees.length; i++) {
      debugPrint(tasktrees[i].owner);
      if (tasktrees[i].owner == user) {
        return tasktrees[i].renderTree(context, goal, showCompletedtasks);
      }
    }
    debugPrint("users tasktree not found: $user");
    return InkWell(
        child: Container(
            alignment: Alignment.center,
            child: const Text("Tasktree not found to render :(")));
  }

  void emptyTree(String user) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        tasktrees[i].emptyTree();
        return;
      }
    }
  }

  bool contains(String user, Task task) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        return tasktrees[i].contains(task);
      }
    }
    return false;
  }

  bool removeTask(String user, Task task) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        return tasktrees[i].removeTask(task);
      }
    }
    return false;
  }

  bool markAsComplete(String user, Task task) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        return tasktrees[i].markTaskAsComplete(task);
      }
    }
    return false;
  }

  bool markAsIncomplete(String user, Task task) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        return tasktrees[i].markTaskAsIncomplete(task);
      }
    }
    return false;
  }

  bool isTreeEmpty(String user) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        return tasktrees[i].tasks.isEmpty;
      }
    }
    return false;
  }

  bool isTreeComplete(String user) {
    for (int i = 0; i < tasktrees.length; i++) {
      if (tasktrees[i].owner == user) {
        final tasks = tasktrees[i].tasks;
        for (int j = 0; j < tasks.length; j++) {
          if (tasks[j].isCompleted == false) return false;
        }
        return !isTreeEmpty(user) && true;
      }
    }
    return false;
  }
}
