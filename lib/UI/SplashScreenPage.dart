import 'package:directapp/UTILs/APIsLogic.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class SplashScreenPage extends StatefulWidget {
  final String? title; // Nullable String type

  SplashScreenPage({Key? key, this.title}) : super(key: key); // Use null safety

  @override
  _SplashScreenPageState createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage>
    with TickerProviderStateMixin {
  late Animation<double> animation;
  late AnimationController animationController;
  static FacebookAppEvents facebookAppEvents = FacebookAppEvents();

  FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance; // Updated initialization

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // Check if the user is logged in
    checkLogin(context);

    // Facebook App Events initialization
    facebookAppEvents.setAutoLogAppEventsEnabled(true);
    facebookAppEvents.getApplicationId().then((value) {
      // Handle application ID
    });

    // Log a custom event
    facebookAppEvents.logEvent(
      name: 'open_splash',
      parameters: {
        'open': 'opened',
      },
    );

    // Animation initialization
    animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.bounceOut),
    );

    // Animation status listener (optional for debugging purposes)
    animation.addStatusListener((state) => print(state));

    // Triggering animation changes and rebuilding UI
    animation.addListener(() {
      setState(() {});
    });

    // Start animation
    animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        child: Center(
          child: Image.asset(
            "assets/logo_splash_screen.png",
            height: animation.value * 150,
            width: animation.value * 150,
          ),
        ),
      ),
    );
  }
}
