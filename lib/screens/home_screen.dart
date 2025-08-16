import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_noti_call/service/fcm_service.dart';
import 'package:firebase_noti_call/service/get_service_key.dart';
import 'package:firebase_noti_call/service/noti_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/notification_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FcmService fcmService = FcmService();
  NotiService notiService = NotiService();

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // Request notification permissions first
    await _requestPermissions();

    // Initialize FCM service
    await fcmService.forgroundMessage();
    fcmService.listenMessage();

    // Handle app opened from terminated state
    _handleAppOpenedFromTerminated();
  }

  Future<void> _handleAppOpenedFromTerminated() async {
    // Handle notification that opened the app from terminated state
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      print(
        'App opened from terminated state via notification: ${initialMessage.data}',
      );
      // Handle the message if it's a call notification
      // You can navigate to call screen or handle as needed
    }
  }

  Future<void> _requestPermissions() async {
    // Request notification permission
    await FlutterCallkitIncoming.requestNotificationPermission({
      "title": "Notification permission",
      "rationaleMessagePermission":
          "Notification permission is required, to show incoming call notifications.",
      "postNotificationMessageRequired":
          "Notification permission is required. Please allow notification permission from settings.",
    });

    // For Android 14+, request full intent permission
    bool canUseFullScreenIntent =
        await FlutterCallkitIncoming.canUseFullScreenIntent();
    if (!canUseFullScreenIntent) {
      await FlutterCallkitIncoming.requestFullIntentPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Call Kit')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Firebase Call Kit Integration',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                notiService.requestPermission();
              },
              child: const Text("Request Notification Permission"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () {
                GetServiceKey()
                    .getServerKeyToken()
                    .then((value) {
                      print("Server Key Token: $value");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Server token retrieved - check console',
                          ),
                        ),
                      );
                    })
                    .catchError((error) {
                      print("Error getting server key token: $error");
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Error: $error')));
                    });
              },
              child: const Text("Get Server Token"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () {
                notiService.getDeviceToken();
              },
              child: const Text("Get Device Token"),
            ),

            const SizedBox(height: 20),

            const Divider(),

            const Text(
              'Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: _simulateIncomingCall,
              child: const Text(
                "Simulate Incoming Call",
                style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                fcmService.endCurrentCall();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Current call ended')),
                );
              },
              child: const Text(
                "End Current Call",
                style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () {
                fcmService.endAllCalls();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All calls ended')),
                );
              },
              child: const Text(
                "End All Calls",
                style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _simulateIncomingCall() async {
    // This simulates what would happen when a Firebase notification arrives
    try {
      const uuid = '550e8400-e29b-41d4-a716-446655440000'; // Example UUID

      CallKitParams callKitParams = CallKitParams(
        id: uuid,
        nameCaller: 'John Doe',
        appName: 'Your App',
        avatar: 'https://i.pravatar.cc/100',
        handle: '+1234567890',
        type: 0, // Audio call
        textAccept: 'Accept',
        textDecline: 'Decline',
        missedCallNotification: const NotificationParams(
          showNotification: true,
          isShowCallback: true,
          subtitle: 'Missed call',
          callbackText: 'Call back',
        ),
        duration: 30000,
        extra: <String, dynamic>{
          'userId': 'test-user-123',
          'agoraToken': 'test-agora-token',
        },
        android: const AndroidParams(
          isCustomNotification: true,
          isShowLogo: false,
          ringtonePath: 'system_ringtone_default',
          backgroundColor: '#0955fa',
          actionColor: '#4CAF50',
          textColor: '#ffffff',
          incomingCallNotificationChannelName: "Incoming Call",
          missedCallNotificationChannelName: "Missed Call",
          isShowCallID: false,
          isShowFullLockedScreen: true,
        ),
      );

      await FlutterCallkitIncoming.showCallkitIncoming(callKitParams);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incoming call simulation started')),
      );
    } catch (e) {
      print('Error simulating call: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
