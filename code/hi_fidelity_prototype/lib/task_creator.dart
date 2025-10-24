import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/main.dart';
import 'package:hi_fidelity_prototype/task.dart';
import 'package:hi_fidelity_prototype/util.dart';
import 'package:intl/intl.dart';

class Taskcreator extends StatelessWidget {
  final _formKey = GlobalKey<FormBuilderState>();
  final Goal goal;

  Taskcreator({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
          title: const Text("new task"),
          backgroundColor: Theme.of(context).hoverColor.withOpacity(0.5),
          scrolledUnderElevation: 0.0),
      bottomNavigationBar: null,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: FormBuilder(
              key: _formKey,
              child: Column(
                children: [
                  // Name of task
                  FormBuilderTextField(
                    name: 'name',
                    decoration:
                        const InputDecoration(labelText: 'Select task name'),
                    cursorColor: Colors.black,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Date of task
                  FormBuilderDateTimePicker(
                    name: 'date',
                    decoration: InputDecoration(
                      labelText: 'Select date',
                      fillColor: Theme.of(context).primaryColor,
                    ),
                    inputType: InputType.date,
                    format: DateFormat('dd-MM-yyyy'),
                    initialDate: DateTime.now(),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                  const SizedBox(height: 32),

                  // Mental load meter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'load-o-meter',
                            style: TextStyle(fontSize: 16),
                          ),
                          Tooltip(
                            message:
                                'This slider helps you perceive how much mental load you think this task will require.',
                            triggerMode: TooltipTriggerMode.tap,
                            child: Icon(Icons.help_outline_sharp,
                                color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FormBuilderSlider(
                        name: 'mental_load',
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        initialValue: 5,
                        min: 0,
                        max: 10,
                        divisions: 10,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // This is the priority selector
                  FormBuilderChoiceChip(
                    name: 'priority',
                    decoration: const InputDecoration(
                      labelText: 'priority',
                      border: InputBorder.none,
                    ),
                    options: [
                      'low priority',
                      'mid priority',
                      'high priority',
                    ]
                        .map((priority) =>
                            FormBuilderChipOption(value: priority))
                        .toList(),
                    alignment: WrapAlignment.center,
                    spacing: 1.0,
                    initialValue: 'mid priority',
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  FormBuilderChoiceChip(
                    name: 'taskpool',
                    decoration: const InputDecoration(
                      labelText: 'assign to...',
                      border: InputBorder.none,
                    ),
                    options: ['tasktree: my tasks', 'taskpool: shared']
                        .map((priority) =>
                            FormBuilderChipOption(value: priority))
                        .toList(),
                    alignment: WrapAlignment.center,
                    spacing: 30.0,
                    initialValue: 'tasktree: my tasks',
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Additional notes
                  FormBuilderTextField(
                    name: 'notes',
                    cursorColor: Colors.black,
                    decoration: const InputDecoration(
                      labelText: 'notes',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(), // Border style
                      contentPadding: EdgeInsets.all(16),
                    ),
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 16),

                  MaterialButton(
                    color: Theme.of(context).primaryColor,
                    textColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState?.saveAndValidate() ?? false) {
                        var formValues = _formKey.currentState?.value;

                        var destination = formValues?['taskpool'];

                        Task newTask = Task(
                          title: formValues?['name'],
                          date: formValues?['date'],
                          perceivedMentalLoad: formValues?['mental_load'].toInt(),
                          actualMentalLoad: 0,
                          priority: formValues?['priority'],
                          notes: formValues?['notes'] ?? "",
                          creator: await getUsername() ?? '',
                        );

                        newTask.printTask();

                        destination == 'tasktree: my tasks'
                            ? goal.tasktrees.addTaskToTree(FirebaseAuth.instance.currentUser?.email ?? '', newTask)
                            : goal.taskpool.addTask(newTask);

                        goal.updateGoal();

                        int nextPage = destination == 'tasktree: my tasks' ? 0 : 2;
                        
                        // Since there are two possible destinations, we need to destroy the stack
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (context) => MyHomePage(
                                    initialPageIndex: nextPage,
                                    goal: goal,
                                  )),
                          ModalRoute.withName('/overview'),
                        );
                      }
                    },
                    child: const Text('Create'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
