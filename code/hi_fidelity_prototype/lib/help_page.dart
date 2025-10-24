import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:hi_fidelity_prototype/custom_drawer.dart';
import 'package:hi_fidelity_prototype/custom_navbar.dart';
import 'package:hi_fidelity_prototype/globals.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help'),
        centerTitle: true,
      ),
      endDrawer: !testB ? const CustomDrawer() : null,
      bottomNavigationBar:
          testB ? const CustomNavbar(initialPageIndex: 2) : null,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'LoadLift offers a collaborative app for long term planning, with a focus on adddressing mental load.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(
              height: 16,
            ),
            const Text('What is mental load?',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Text(
                'Mental load is a significant, often invisible, burden often associated with organising family life. It refers to the cognitive effort involved in managing and planning household tasks, anticipating needs, and ensuring that everything runs smoothly.'),
            const SizedBox(
              height: 16,
            ),
            const Text(
              'What is the taskpool?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Text(
              'The taskpool provides of adding tasks that other members of your group can access. This makes it easy to share the workload, improving the balance in mental load.',
            ),
            const SizedBox(
              height: 16,
            ),
            const Text(
              'What is the load-o-meter?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Text(
                'The load-o-meter measures perceived mental load. It is useful to compare how much mental load is expected at creation of a task, and how much mental load was actually required for completion.'),
            const SizedBox(
              height: 16,
            ),
            FormBuilderSlider(
              name: 'mental_load',
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              enabled: true,
              initialValue: 7,
              min: 0,
              max: 10,
              divisions: 10,
            ),
          ],
        ),
      ),
    );
  }
}
