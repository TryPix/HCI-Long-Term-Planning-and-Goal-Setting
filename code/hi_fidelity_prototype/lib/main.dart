import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/custom_drawer.dart';
import 'package:hi_fidelity_prototype/custom_navbar.dart';
import 'package:hi_fidelity_prototype/firebase_options.dart';
import 'package:hi_fidelity_prototype/globals.dart';
import 'package:hi_fidelity_prototype/goal.dart';
import 'package:hi_fidelity_prototype/help_page.dart';
import 'package:hi_fidelity_prototype/introduction_page.dart';
import 'package:hi_fidelity_prototype/invites_page.dart';
import 'package:hi_fidelity_prototype/overview_page.dart';
import 'package:hi_fidelity_prototype/task_tree_page.dart';
import 'package:hi_fidelity_prototype/taskpool_page.dart';
import 'package:hi_fidelity_prototype/username_page.dart';
import 'task_creator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Configure Firestore settings for offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load Lift',
      initialRoute:
          FirebaseAuth.instance.currentUser == null ? '/sign-in' : '/overview',
      routes: {
        '/sign-in': (context) {
          return const IntroductionPage();
        },
        '/overview': (context) {
          return const OverviewPage();
        },
        '/invites': (context) {
          return const InvitesPage();
        },
        '/username': (context) {
          return UsernamePage();
        },
        '/help': (context) {
          return const HelpPage();
        },
      },
      theme: ThemeData(
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF2A3D3F), // Matches primaryColor
          onPrimary: Colors.white, // Assuming white text/icons on primary
          secondary: Color(0xFF81B29A), // Matches highlightColor
          onSecondary: Colors.white, // Assuming white text/icons on secondary
          surface: Color(0xFFEBE5DC), // Matches cardColor
          onSurface: Colors.black, // Assuming black text/icons on surface
          error: Colors.red, // Default error color
          onError: Colors.white, // Assuming white text/icons on error
          tertiary: Color(0xFF594843), // Matches hoverColor
          onTertiary: Colors.white, // Assuming white text/icons on tertiary
          outline: Color(0xFF2A3D3F), // Additional color matching primaryColor
          primaryContainer:
              Color(0xFFFDF6EC), // Optionally use scaffoldBackgroundColor
          onPrimaryContainer:
              Colors.black, // Assuming black text/icons on primary container
          secondaryContainer: Color(0xFFEBE5DC), // Matches cardColor
          onSecondaryContainer:
              Colors.black, // Assuming black text/icons on secondary container
        ),
        scaffoldBackgroundColor: const Color(0xFFFDF6EC),
        primaryColor: const Color(0xFF2A3D3F),
        cardColor: const Color(0xFFEBE5DC),
        secondaryHeaderColor: Colors.white,
        highlightColor: const Color(0xFF81B29A),
      ),
    );
  }
}

// Currently, you do not have access to this page.
// You can access this page once the goals are fetched from the backend, after which on click
// on a certain goal you can pass the correct goal to the homepage.

class MyHomePage extends StatefulWidget {
  final int
      initialPageIndex; // This is simply the index of body. 0 is TaskTree, 2 is TaskPool (1 is a dummy, ignore).
  final Goal
      goal; // a goal dashboard does not exist without a goal, so this is a required argument.

  const MyHomePage(
      {super.key, required this.initialPageIndex, required this.goal});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with SingleTickerProviderStateMixin {
  late int currentPageIndex; // make this an input
  late Goal goal;
  late List<Widget> pages;

  late TabController tabController;

  @override
  void initState() {
    super.initState();
    currentPageIndex = widget.initialPageIndex;
    goal = widget.goal;
    pages = [
      TaskTreePage(goal: goal),
      Container(), // this is a dummy container, a hidden page behind the plus
      TaskpoolPage(
          goal:
              goal), // this uses goal and not just goal.taskpool as some backend fetching is needed.
    ];

    tabController = TabController(
        length: 2, vsync: this, initialIndex: currentPageIndex == 2 ? 1 : 0);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: testB
          ? TabBarView(
              controller: tabController,
              children: [
                TaskTreePage(goal: goal),
                TaskpoolPage(goal: goal),
              ],
            )
          : pages[currentPageIndex],

      appBar: AppBar(
        title: Text(goal.title),
        centerTitle: false,
        bottom: testB
            ? TabBar(
                controller: tabController,
                tabs: const [
                  Tab(icon: Icon(Icons.account_tree), text: "TaskTree: my tasks"),
                  Tab(icon: Icon(Icons.view_list), text: "TaskPool: shared tasks"),
                ],
                indicatorColor: colorScheme.secondary,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey,
              )
            : null,
      ),
      bottomNavigationBar: testB
          ? const CustomNavbar(initialPageIndex: 0)
          : NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'Tastree'),
                NavigationDestination(
                    icon: Icon(Icons.task), label: '', enabled: false),
                NavigationDestination(
                    icon: Icon(Icons.task), label: 'TaskPool'),
              ],
              selectedIndex: currentPageIndex,
              onDestinationSelected: (int index) {
                if (index == currentPageIndex) return;

                setState(() {
                  currentPageIndex = index;
                });
              },
              backgroundColor: colorScheme.onPrimary,
              indicatorColor: colorScheme.secondary.withOpacity(0.2),
            ),

      endDrawer: !testB ? const CustomDrawer() : null,
      // This is the plus button
      floatingActionButton: bigPlusButton ? FloatingActionButton.large(
        onPressed: () => {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => Taskcreator(
                        goal: goal,
                      )))
        },
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: const CircleBorder(),
        splashColor: colorScheme.secondary,
        child: const Icon(Icons.add),
      ) : FloatingActionButton(
        onPressed: () => {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => Taskcreator(
                        goal: goal,
                      )))
        },
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: const CircleBorder(),
        splashColor: colorScheme.secondary,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation:
          testB ? null : FloatingActionButtonLocation.centerDocked,
    );
  }
}
