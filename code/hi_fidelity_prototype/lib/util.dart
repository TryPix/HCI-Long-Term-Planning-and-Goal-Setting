
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/invite.dart';


Future<Goal?> getGoalById(String goalId) async {
  try {
    final goalCollection = FirebaseFirestore.instance.collection('goals');
    final docSnapshot = await goalCollection.doc(goalId).get();

    if (docSnapshot.exists) {
      // Convert the document data to a Goal object
      final data = docSnapshot.data();
      if (data != null) {
        return Goal.fromMap(data, goalId); // Assuming you have a fromMap constructor in Goal
      }
    } else {
      debugPrint("Goal with ID $goalId does not exist.");
    }
  } catch (e) {
    debugPrint("Error retrieving goal: $e");
  }

  return null; // Return null if the goal is not found or an error occurs
}

Future<List<Goal>?>? getAllGoals(String userID) async {

  try {
    final goalCollection = FirebaseFirestore.instance.collection('goals');
    final snapshot = await goalCollection
      .where('usersWithAccess', arrayContains: userID)
      .get();

      return snapshot.docs.map((doc) {
        debugPrint('Data: ${doc.data()}');
        return Goal.fromMap(doc.data(), doc.id);
      }).toList();
  } catch (e) {
    debugPrint('Error fetching goals: $e');
    return null;
  }
}


Future<List<Invite>?> getAllInvites(String email) async {
  try {
    String currentEmail = FirebaseAuth.instance.currentUser?.email ?? '';
    if (currentEmail.isEmpty) {
      debugPrint('Current user email is not available.');
      return null;
    }

    final inviteCollection = FirebaseFirestore.instance.collection('invites');
    final inviteSnapshot = await inviteCollection
        .where('receiverEmail', isEqualTo: currentEmail)
        .get();

    return inviteSnapshot.docs
      .map((doc) => Invite.fromMap(doc.data()))
      .toList();
  
  } catch (e) {
    debugPrint('Error fetching invited goals: $e');
    return null;
  }
}

Future<List<Goal>?> getAllInvitedGoals(String email) async {
  try {
    String currentEmail = FirebaseAuth.instance.currentUser?.email ?? '';

    if (currentEmail.isEmpty) {
      debugPrint('Current user email is not available.');
      return null;
    }

    // Fetch invites where the user is the receiver
    final inviteCollection = FirebaseFirestore.instance.collection('invites');
    final inviteSnapshot = await inviteCollection
        .where('receiverEmail', isEqualTo: currentEmail)
        .get();

    if (inviteSnapshot.docs.isEmpty) {
      debugPrint('No invites found for $currentEmail.');
      return [];
    }

    // Extract all goal IDs from the invites
    final goalIds = inviteSnapshot.docs.map((doc) => doc['goalId'] as String).toList();

    // Fetch all goals using the goal IDs
    final goalCollection = FirebaseFirestore.instance.collection('goals');
    final goals = <Goal>[];

    for (var goalId in goalIds) {
      final goalDoc = await goalCollection.doc(goalId).get();
      if (goalDoc.exists) {
        final goalData = goalDoc.data();
        if (goalData != null) {
          goals.add(Goal.fromMap(goalData, goalId)); // Assuming Goal has a fromMap factory constructor
        }
      }
    }

    return goals;
  } catch (e) {
    debugPrint('Error fetching invited goals: $e');
    return null;
  }
}

void listenForInvites(String userEmail) {
  FirebaseFirestore.instance
      .collection('invites')
      .where('receiverEmail', isEqualTo: userEmail)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .listen((querySnapshot) {
    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          channelKey: 'invites_channel',
          title: 'You have a new invite!',
          body: '${data['senderEmail']} invited you to collaborate on a goal.',
          payload: {
            'goalId': data['goalId'],
            'senderEmail': data['senderEmail'],
          },
        ),
      );
    }
  });
}

Future<bool> doesUserHaveUsername() async {
  User? user = FirebaseAuth.instance.currentUser; // Get the currently signed-in user

  if (user != null) {
    // Retrieve the document for the current user from Firestore
    DocumentSnapshot userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    // Check if the document exists and contains a 'username' field
    if (userDoc.exists && userDoc.data() != null) {
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      return userData.containsKey('username') && userData['username'] != null && userData['username'].isNotEmpty;
    }
  }
  return false; // If user is null or no username entry found
}

Future<String?> getUsername() async {
  User? user = FirebaseAuth.instance.currentUser; // Get the currently signed-in user

  if (user != null) {
    // Retrieve the document for the current user from Firestore
    DocumentSnapshot userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    // Check if the document exists and contains a 'username' field
    if (userDoc.exists && userDoc.data() != null) {
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      return userData['username']; // Return the username
    }
  }
  return null; // Return null if user is null or no username found
}

const Map<String, Color> priorityColors = {
  'high priority': Color(0xFFE07A5F),
  'mid priority': Color(0xFFF2CC8F),
  'low priority': Color(0xFF81B29A),
};


