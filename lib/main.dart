import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

Future<void> _messageHandler(RemoteMessage message) async {
  print('📩 Background message: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseMessaging.onBackgroundMessage(_messageHandler);
  } catch (e) {
    print("Firebase initialization error: $e");
  }

  runApp(MessagingTutorial());
}

class MessagingTutorial extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Messaging',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MyHomePage(title: 'Firebase Messaging'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late FirebaseMessaging messaging;
  String? fcmToken;

  @override
  void initState() {
    super.initState();
    messaging = FirebaseMessaging.instance;

    (() async {
      try {
        final token = await messaging.getToken();
        if (token == null) {
          print("FCM token is NULL (emulator issue or Play Services missing)");
        } else {
          print("FCM TOKEN: $token");
          setState(() => fcmToken = token);
        }
      } catch (e) {
        print("❌ Error retrieving FCM token: $e");
      }
    })();

    (() async {
      try {
        await messaging.subscribeToTopic("messaging");
        print("Subscribed to 'messaging' topic");
      } catch (e) {
        print("Topic subscription error: $e");
      }
    })();

    FirebaseMessaging.onMessage.listen((RemoteMessage event) {
      print("Foreground message received");
      print("Body: ${event.notification?.body}");
      print("Data: ${event.data}");

      final type = event.data['type'] ?? 'regular';

      Color bgColor;
      IconData icon;
      String title;

      switch (type) {
        case 'important':
          bgColor = Colors.red.shade100;
          icon = Icons.warning_rounded;
          title = 'Important';
          break;

        case 'wisdom':
          bgColor = Colors.purple.shade100;
          icon = Icons.auto_awesome;
          title = 'Wisdom';
          break;

        case 'motivation':
          bgColor = Colors.blue.shade100;
          icon = Icons.bolt_rounded;
          title = 'Motivation';
          break;

        default:
          bgColor = Colors.grey.shade200;
          icon = Icons.message;
          title = 'Quote';
      }

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: bgColor,
            title: Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(title),
              ],
            ),
            content: Text(event.notification?.body ?? 'No message body'),
            actions: [
              TextButton(
                child: const Text("OK"),
                onPressed: () => Navigator.of(context).pop(),
              )
            ],
          );
        },
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📬 Notification tapped!");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Messaging Tutorial"),
            const SizedBox(height: 20),
            Text(
              fcmToken == null
                  ? "FCM token not available"
                  : "FCM token generated!",
              style: TextStyle(
                fontSize: 16,
                color: fcmToken == null ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
