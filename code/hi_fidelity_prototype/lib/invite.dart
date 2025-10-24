import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/util.dart';

class Invite {
  String inviteId;
  String goalId;
  String goalName; // goal name is required for rendering
  String senderEmail;
  String receiverEmail;
  InviteStatus status;
  DateTime timeStamp;

  Invite({
    required this.inviteId,
    required this.goalId,
    required this.goalName,
    required this.senderEmail,
    required this.receiverEmail,
    required this.status,
    required this.timeStamp,
  });

  /// Converts Invite object to a Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'inviteId': inviteId,
      'goalId': goalId,
      'goalName': goalName,
      'senderEmail': senderEmail,
      'receiverEmail': receiverEmail,
      'status': status.toString().split('.').last, // Convert enum to string
      'timeStamp': timeStamp.toIso8601String(), // Store as ISO string
    };
  }

  /// Creates an Invite object from Firestore data (Map)
  factory Invite.fromMap(Map<String, dynamic> map) {
    return Invite(
      inviteId: map['inviteId'] as String,
      goalId: map['goalId'] as String,
      goalName: map['goalName'] as String,
      senderEmail: map['senderEmail'] as String,
      receiverEmail: map['receiverEmail'] as String,
      status: InviteStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
      ), // Convert string back to enum
      timeStamp: DateTime.parse(map['timeStamp'] as String), // Parse ISO string
    );
  }

  Future<void> saveInviteToFirestore() async {
    try {
      final inviteCollection = FirebaseFirestore.instance.collection('invites');

      // Add the invite to the collection
      DocumentReference docRef = await inviteCollection.add(toMap());

      String docId = docRef.id;

      await docRef.update({'inviteId': docId});

      debugPrint("Invite successfully saved to Firestore!");
    } catch (e) {
      debugPrint("Failed to save invite: $e");
    }
  }

  Future<void> deleteFromFirestore() async {
    try {
      final inviteCollection = FirebaseFirestore.instance.collection('invites');

      DocumentReference docRef = inviteCollection.doc(inviteId);
      debugPrint(inviteId);
      await docRef.delete();

      debugPrint("Invite successfully deleted from Firestore!");
    } catch (e) {
      debugPrint("Failed to delete invite: $e");
    }
  }

  SizedBox render(BuildContext context, String receiverId, Function fetchInvites) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20))),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                  child: Text(
                      '$senderEmail has invited you to the goal: \n$goalName',
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center)),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Container(
                decoration: const BoxDecoration(
                    color: Color(0xFF81B29A),
                    borderRadius:
                        BorderRadius.only(bottomLeft: Radius.circular(20))),
                child: MaterialButton(
                  onPressed: () async {
                    Goal? acceptedGoal = await getGoalById(goalId);
                    if (acceptedGoal != null) {
                      acceptedGoal.usersWithAccess.add(receiverId);
                      acceptedGoal.updateGoal();
                      deleteFromFirestore();
                      fetchInvites();
                    }
                  },
                  child: const Text('Accept'),
                ),
              )),
              Expanded(
                  child: Container(
                decoration: const BoxDecoration(
                    color: Color(0xFFE07A5F),
                    borderRadius:
                        BorderRadius.only(bottomRight: Radius.circular(20))),
                child: MaterialButton(
                    onPressed: () {
                      deleteFromFirestore();
                      fetchInvites();
                    },
                    child: const Text('Decline')),
              )),
            ],
          )
        ],
      ),
    );
  }
}

enum InviteStatus { pending, accepted, declined }
