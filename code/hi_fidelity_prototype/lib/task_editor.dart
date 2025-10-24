import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/main.dart';
import 'package:hi_fidelity_prototype/task.dart';
import 'package:intl/intl.dart';

class Taskeditor extends StatelessWidget {
  final _formKey = GlobalKey<FormBuilderState>();
  final Task task;
  final Goal goal;

  Taskeditor({super.key, required this.task, required this.goal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(task.title),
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
                    initialValue: task.title,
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
                    initialValue: task.date,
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
                        initialValue: task.perceivedMentalLoad.toDouble(),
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
                      border: OutlineInputBorder(),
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
                    spacing: 5.0,
                    initialValue: task.priority,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  FormBuilderChoiceChip(
                    name: 'taskpool',
                    decoration: const InputDecoration(
                      labelText: 'assign to...',
                      border: OutlineInputBorder(),
                    ),
                    options: ['tasktree: my tasks', 'taskpool: shared']
                        .map((priority) =>
                            FormBuilderChipOption(value: priority))
                        .toList(),
                    alignment: WrapAlignment.center,
                    spacing: 30.0,
                    initialValue: goal.taskpool.tasks.contains(task) ? 'taskpool: shared' : 'tasktree: my tasks',
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Additional notes
                  FormBuilderTextField(
                    initialValue: task.notes,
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

                        var wasInTree = goal.tasktrees.contains(FirebaseAuth.instance.currentUser?.email ?? '', task);

                        task.title = formValues?['name'];
                        task.date = formValues?['date'];
                        task.perceivedMentalLoad = formValues?['mental_load'].toInt();
                        task.priority = formValues?['priority'];
                        task.notes = formValues?['notes'] ?? "";

                        // task.printTask();
                        if (wasInTree && formValues?['taskpool'] == 'taskpool: shared'){
                          goal.tasktrees.removeTask(FirebaseAuth.instance.currentUser?.email ?? '', task);
                          goal.taskpool.addTask(task);
                        } else if (!wasInTree && formValues?['taskpool'] == 'tasktree: my tasks'){
                          goal.taskpool.tasks.remove(task);
                          goal.tasktrees.addTaskToTree(FirebaseAuth.instance.currentUser?.email ?? '', task);
                        }
                        
                        goal.updateGoal();
                        // Since there are two possible destinations, we need to destroy the stack
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MyHomePage(initialPageIndex: 0, goal: goal),
                          ),
                          ModalRoute.withName('/overview'),
                        );
                      }
                    },
                    child: const Text('Done'),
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
