import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

class UsernamePage extends StatelessWidget {
  final formKey = GlobalKey<FormBuilderState>();

  UsernamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Username"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FormBuilder(
          key: formKey,
          child: Column(
            children: [
              const Text("What should we call you?",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              FormBuilderTextField(
                name: 'username',
                decoration: const InputDecoration(labelText: 'Select username'),
                cursorColor: Colors.black,
              ),
              MaterialButton(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                color: Theme.of(context).colorScheme.secondary,
                onPressed: () async {
                  if (formKey.currentState?.saveAndValidate() ?? false) {
                    var formValues = formKey.currentState?.value;

                    String user = FirebaseAuth.instance.currentUser!.uid;
                    String email =
                        FirebaseAuth.instance.currentUser!.email ?? '';
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user)
                        .set({
                      'userId': user,
                      'email': email,
                      'username': formValues?['username'],
                    });
                  }

                  Navigator.pushReplacementNamed(context, '/overview');
                },
                child: const Text('Submit'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
