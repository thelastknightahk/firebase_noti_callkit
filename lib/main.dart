import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_noti_call/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/notification_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:uuid/uuid.dart';
import 'firebase_options.dart';

// Add a flag to prevent duplicate calls
bool _isHandlingBackgroundMessage = false;

// CRITICAL: This handler MUST be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Prevent duplicate handling
  if (_isHandlingBackgroundMessage) {
    print("⚠️ Background message already being handled, skipping...");
    return;
  }

  _isHandlingBackgroundMessage = true;

  try {
    // Initialize Firebase if not already initialized
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    print("=== BACKGROUND HANDLER TRIGGERED ===");
    print("Message ID: ${message.messageId}");
    print("Message data: ${message.data}");
    print("Message notification: ${message.notification?.title}");

    // Add small delay to ensure service is ready
    await Future.delayed(const Duration(milliseconds: 500));

    // Check if this is a call notification
    if (_isCallNotification(message)) {
      print("📞 This is a call notification - showing CallKit");
      await _showBackgroundCallkitIncoming(message);
    } else {
      print("ℹ️ This is NOT a call notification");
    }
  } catch (e) {
    print("❌ Error in background handler: $e");
  } finally {
    // Reset flag after handling
    _isHandlingBackgroundMessage = false;
  }
}

bool _isCallNotification(RemoteMessage message) {
  bool hasCallType = message.data.containsKey('call_type');
  bool hasIsCall = message.data.containsKey('isCall');
  bool titleContainsCall =
      message.notification?.title?.toLowerCase().contains('call') == true;
  bool dataContainsCall =
      message.data['title']?.toLowerCase().contains('call') == true;

  print("📋 Call detection:");
  print("  - hasCallType: $hasCallType");
  print("  - hasIsCall: $hasIsCall");
  print("  - titleContainsCall: $titleContainsCall");
  print("  - dataContainsCall: $dataContainsCall");

  return hasCallType || hasIsCall || titleContainsCall || dataContainsCall;
}

Future<void> _showBackgroundCallkitIncoming(RemoteMessage message) async {
  try {
    const uuid = Uuid();
    String currentCallUuid = uuid.v4();

    print("🆔 Generating UUID: $currentCallUuid");

    // Extract caller info from message data or notification
    String callerName =
        message.data['caller_name'] ??
        message.data['title'] ??
        message.notification?.title ??
        'Unknown Caller';

    String callerNumber =
        message.data['caller_number'] ?? message.data['handle'] ?? '0000000000';

    String avatarUrl =
        message.data['avatar_url'] ?? 'https://i.pravatar.cc/100';

    // Determine call type (0 = audio, 1 = video)
    int callType = message.data['call_type'] == 'video' ? 1 : 0;

    print("📞 Call details:");
    print("  - Caller: $callerName");
    print("  - Number: $callerNumber");
    print("  - Type: $callType");
    print("  - Avatar: $avatarUrl");

    // Create CallKit parameters for background
    CallKitParams callKitParams = CallKitParams(
      id: currentCallUuid,
      nameCaller: callerName,
      appName: 'Call Demo', // Keep it short
      avatar: avatarUrl,
      handle: callerNumber,
      type: callType,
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
        'userId': message.data['user_id'] ?? '',
        'channelId': message.data['channel_id'] ?? '',
        'agoraToken': message.data['agoraToken'] ?? '',
        'originalData': message.data,
        'fromBackground': true,
        'messageId': message.messageId,
      },
      headers: <String, dynamic>{'platform': 'flutter'},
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

    print("🎯 Attempting to show CallKit...");

    // Show the incoming call from background
    await FlutterCallkitIncoming.showCallkitIncoming(callKitParams);

    print('✅ SUCCESS: Background incoming call displayed for: $callerName');
  } catch (e, stackTrace) {
    print('❌ ERROR showing background incoming call: $e');
    print('Stack trace: $stackTrace');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print("🚀 Initializing app...");

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("✅ Firebase initialized");

  // Set the background message handler BEFORE any other operations
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  print("✅ Background handler registered");

  // Request permissions early
  await _requestInitialPermissions();

  runApp(MyApp());
}

Future<void> _requestInitialPermissions() async {
  try {
    // Request basic notification permission
    NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );

    print('📱 FCM Permission status: ${settings.authorizationStatus}');

    // Request CallKit permissions
    await FlutterCallkitIncoming.requestNotificationPermission({
      "title": "Notification permission",
      "rationaleMessagePermission": "Required for incoming calls",
      "postNotificationMessageRequired":
          "Please enable notifications in settings",
    });

    // For Android 14+
    bool canUseFullScreenIntent =
        await FlutterCallkitIncoming.canUseFullScreenIntent();
    if (!canUseFullScreenIntent) {
      await FlutterCallkitIncoming.requestFullIntentPermission();
    }

    print('✅ Permissions requested');
  } catch (e) {
    print('⚠️ Error requesting permissions: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Call Kit Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
