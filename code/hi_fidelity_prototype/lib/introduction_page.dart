import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:hi_fidelity_prototype/util.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:widget_arrows/arrows.dart';
import 'package:widget_arrows/widget_arrows.dart';

class IntroductionPage extends StatelessWidget {
  const IntroductionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final providers = [EmailAuthProvider()];
    final colorScheme = Theme.of(context).colorScheme;

    return ArrowContainer(
      child: IntroductionScreen(
        globalBackgroundColor: colorScheme.primaryContainer,
        pages: [
          // First Page: Mental Load Introduction
          PageViewModel(
            titleWidget: Text(
              "Mental load. Ever heard of it?",
              style: TextStyle(fontSize: 40.0, color: colorScheme.primaryContainer,),
              textAlign: TextAlign.center,
            ),
            bodyWidget: const MentalLoadIntro(),
            image: null, // No image for this page
            decoration: getPageDecoration(context),
          ),
          // Second Page: Original LoadLift Page
          PageViewModel(
            title: "LoadLift",
            body:
                "The first app designed to ease your mental load and simplify long-term planning.",
            image: Container(
              width: 300,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primaryContainer,
              ),
              child: Icon(
                Icons.add,
                color: colorScheme.primary,
                size: 100,
              ),
            ),
            decoration: getPageDecoration(context),
          ),
          // Third Page: Original RoadMap Page
          PageViewModel(
              title: "A RoadMap.",
              body: "An intuitive, visual method of adding tasks.",
              image: SizedBox(
                width: 300,
                height: 250,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    getTaskCircle(
                        const Color(0xFF81B29A),
                        0,
                        Position.bottom,
                        Position.none,
                        "low",
                        "hi",
                        ArcDirection.Right,
                        Alignment.centerRight,
                        Alignment.bottomCenter,
                        true),
                    getTaskCircle(
                        const Color(0xFFE07A5F),
                        0,
                        Position.top,
                        Position.right,
                        "hi",
                        "mid",
                        ArcDirection.Right,
                        Alignment.centerLeft,
                        Alignment.centerRight,
                        false),
                    getTaskCircle(
                        const Color(0xFFF2CC8F),
                        0,
                        Position.top,
                        Position.left,
                        "mid",
                        "low",
                        ArcDirection.Left,
                        Alignment.bottomCenter,
                        Alignment.centerLeft,
                        true)
                  ],
                ),
              ),
              decoration: getPageDecoration(context)),
          // Fourth Page: Share the Mental Load
          PageViewModel(
            title: "Share the mental load",
            body:
            "Create unassigned tasks for others to pick up, through the TaskPool system",
            image: const PriorityBars(), // No image for this page
            decoration: getPageDecoration(context),
          ),
        ],
        onDone: () async {
          // Navigate to the main screen
          Navigator.pushReplacement(
            // ignore: use_build_context_synchronously
            context,
            MaterialPageRoute(
                builder: (context) => Theme(
                  data: ThemeData(
                    colorScheme: const ColorScheme(
                      brightness: Brightness.light,
                      primary: Color(0xFF679780), // Matches primaryColor
                      onPrimary: Colors.white, // Assuming white text/icons on primary
                      secondary: Color(0xFF81B29A), // Matches highlightColor
                      onSecondary: Colors.white, // Assuming white text/icons on secondary
                      surface: Color(0xFFFDF6EC), // Matches cardColor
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
                  ),
                  child: SignInScreen(
                        providers: providers,
                        actions: [
                          AuthStateChangeAction<SignedIn>((context, state) async {
                            bool hasUsername = await doesUserHaveUsername();
                            
                            String route = hasUsername ? '/overview' : '/username';

                            Navigator.pushReplacementNamed(
                              // ignore: use_build_context_synchronously
                              context,
                              route,
                            );
                          })
                        ],
                      ),
                )),
          );
        },
        showSkipButton: true,
        skip: const Text('Skip',
            style: TextStyle(color: Color.fromARGB(255, 66, 66, 66))),
        next: const Icon(Icons.arrow_forward),
        done: const Text('Done',
            style: TextStyle(color: Color.fromARGB(255, 66, 66, 66))),
      ),
    );
  }
}

// First Page Widget: Mental Load Introduction
class MentalLoadIntro extends StatefulWidget {
  const MentalLoadIntro({super.key});

  @override
  State<MentalLoadIntro> createState() => _MentalLoadIntroState();
}

class _MentalLoadIntroState extends State<MentalLoadIntro> {
  bool _showMore = false;


  @override
  Widget build(BuildContext context) {

    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Show "Read more" text if not expanded
        if (!_showMore)
          GestureDetector(
            onTap: () {
              setState(() {
                _showMore = true;
              });
            },
            child: Text(
              "Read more",
              style: TextStyle(
                fontSize: 20.0,
                color: colorScheme.primaryContainer,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        // Show long text if expanded
        if (_showMore)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(
              "Mental load is a significant, often invisible, burden often associated with organising family life. It refers to the cognitive effort involved in managing and planning household tasks, anticipating needs, and ensuring that everything runs smoothly.",
              style: TextStyle(fontSize: 20.0, color: colorScheme.primaryContainer),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

// Fourth Page Widget: Priority Bars
class PriorityBars extends StatelessWidget {
  const PriorityBars({super.key});

  @override
  Widget build(BuildContext context) {
    // Use existing colors
    const Color lowPriorityColor = Color(0xFF81B29A);
    const Color midPriorityColor = Color(0xFFF2CC8F);
    const Color highPriorityColor = Color(0xFFE07A5F);

    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 300,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [ // Priority Bars
          // Low Priority
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
                  color: lowPriorityColor,
                  borderRadius: BorderRadius.circular(10), // Rounded corners
                ),
            child: Center(
              child: Text(
                "Low Priority",
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 25,
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),// Gap between bars
          // Mid Priority
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
                  color: midPriorityColor,
                  borderRadius: BorderRadius.circular(10),
                ),
            child: Center(
              child: Text(
                "Mid Priority",
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 25,
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),
          // High Priority
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
                  color: highPriorityColor,
                  borderRadius: BorderRadius.circular(10),
                ),
            child: Center(
              child: Text(
                "High Priority",
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


PageDecoration getPageDecoration(BuildContext context) {

  final colorScheme = Theme.of(context).colorScheme;

  return PageDecoration(
    pageColor: colorScheme.primary,
    titleTextStyle: TextStyle(fontSize: 40.0, color: colorScheme.primaryContainer),
    bodyTextStyle: TextStyle(fontSize: 20.0, color: colorScheme.primaryContainer),
    imageAlignment: const Alignment(0, 2),
    bodyAlignment: Alignment.center,
  );
}

Positioned getTaskCircle(
    Color color,
    double gap,
    Position topBottom,
    Position rightLeft,
    String id,
    String targetId,
    ArcDirection ad,
    Alignment sa,
    Alignment ta,
    bool show) {
  double? top, bottom, left, right;

  // Check the "where" parameter to decide positioning
  if (topBottom == Position.top) {
    top = gap;
  }
  if (topBottom == Position.bottom) {
    bottom = gap;
  }
  if (rightLeft == Position.left) {
    left = gap;
  }
  if (rightLeft == Position.right) {
    right = gap;
  }

  return (Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: ArrowElement(
        id: id,
        straights: false,
        bow: 0,
        arcDirection: ad,
        targetId: targetId,
        sourceAnchor: sa,
        targetAnchor: ta,
        show: show,
        color: color,
        child: Container(
          width: 105,
          height: 105,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color, // Circle color
          ),
        ),
      )));
}

enum Position {
  top,
  bottom,
  left,
  right,
  none,
}
