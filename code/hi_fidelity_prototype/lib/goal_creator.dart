import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/invite.dart';
import 'package:hi_fidelity_prototype/overview_page.dart';
import 'package:hi_fidelity_prototype/taskpool.dart';
import 'package:hi_fidelity_prototype/tasktree_list.dart';

class GoalCreator extends StatefulWidget {
  const GoalCreator({super.key});

  @override
  State<GoalCreator> createState() => _GoalCreatorState();
}

class _GoalCreatorState extends State<GoalCreator> {
  final formKey = GlobalKey<FormBuilderState>();

  final List<String> invites = [];
  int inviteCount = 0;

  void addInvite() {
    setState(() {
      invites.add('invite_$inviteCount'); // Add unique identifier
      inviteCount++; // Increment counter for uniqueness
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("new goal"),
      ),
      body: SafeArea(
          child: SingleChildScrollView(
              child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: FormBuilder(
            key: formKey,
            child: Column(
              children: [
                const Text("What's on your mind today?",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                FormBuilderTextField(
                  name: 'goal_name',
                  decoration:
                      const InputDecoration(labelText: 'Select goal name'),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.maxLength(50,
                        errorText:
                            "The goal name must not exceed 50 characters")
                  ]),
                ),
                const SizedBox(height: 16),
                ...invites.map((invite) {
                  final index = invites.indexOf(invite);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: FormBuilderTextField(
                      name: invite,
                      decoration: InputDecoration(
                        labelText: "Enter email ${index + 1}",
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                MaterialButton(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  color: colorScheme.secondary,
                  onPressed: addInvite,
                  minWidth: double.infinity,
                  child: const Text(
                    "Invite users",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 16),
                MaterialButton(
                  color: colorScheme.primary,
                  textColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  onPressed: () async {
                    if (formKey.currentState?.saveAndValidate() ?? false) {
                      var formValues = formKey.currentState?.value;
                      String currentUserID =
                          FirebaseAuth.instance.currentUser?.uid ?? '';

                      List<String> allUsersOfGoal = formValues?.entries
                                .where(
                                    (entry) => entry.key.startsWith('invite_'))
                                .map((entry) => entry.value.toString())
                                .toList() ??
                            [];
                      allUsersOfGoal.add(FirebaseAuth.instance.currentUser?.email ?? '');

                      Goal newGoal = Goal(
                        // when we first create a goal, this value is a dummy. Firestore will generate the
                        // correct id, and this id is only needed when fetching, not saving.
                        goalID: 'NULL',
                        title: formValues?['goal_name'],
                        taskpool: Taskpool(tasks: []),
                        tasktrees: TasktreeList(allUsersOfGoal),
                        usersWithAccess: [currentUserID],
                        invitedUsers: formValues?.entries
                                .where(
                                    (entry) => entry.key.startsWith('invite_'))
                                .map((entry) => entry.value.toString())
                                .toList() ??
                            [],
                      );

                      String goalID = await newGoal.saveGoal() ?? '';

                      String currentEmail =
                          FirebaseAuth.instance.currentUser?.email ?? '';

                      for (var entry in formValues!.entries) {
                        if (entry.key.startsWith('invite_') &&
                            entry.value != null &&
                            entry.value.isNotEmpty) {
                          final receiverEmail = entry.value;

                          // Create the Invite object
                          final newInvite = Invite(
                            inviteId: 'NULL',
                            goalId: goalID,
                            goalName: formValues['goal_name'],
                            senderEmail: currentEmail,
                            receiverEmail: receiverEmail,
                            status: InviteStatus.pending, // Example enum value
                            timeStamp: DateTime.now(),
                          );

                          // Save the invite to Firestore
                          await newInvite.saveInviteToFirestore();
                          debugPrint("Invite sent to: $receiverEmail");
                        }
                      }

                      Navigator.pushAndRemoveUntil(
                        // ignore: use_build_context_synchronously
                        context,
                        MaterialPageRoute(
                            builder: (context) => const OverviewPage()),
                        (Route<dynamic> route) => false,
                      );
                    }
                  },
                  child: const Text('Create'),
                )
              ],
            )),
      ))),
    );
  }
}
