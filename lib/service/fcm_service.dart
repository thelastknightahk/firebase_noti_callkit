import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/notification_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:uuid/uuid.dart';

class FcmService {
  static const _uuid = Uuid();
  String? _currentCallUuid;

  // Track handled messages to prevent duplicates
  final Set<String> _handledMessageIds = {};

  Future<void> forgroundMessage() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  void listenMessage() {
    print("🎯 Setting up message listeners...");

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (_handledMessageIds.contains(message.messageId)) {
        print("⚠️ Message already handled: ${message.messageId}");
        return;
      }
      _handledMessageIds.add(message.messageId ?? '');

      RemoteNotification? notification = message.notification;

      print("=== FOREGROUND MESSAGE RECEIVED ===");
      print("Message ID: ${message.messageId}");
      if (kDebugMode) {
        print("📧 Notification title: ${notification?.title}");
        print("📧 Notification body: ${notification?.body}");
        print('📊 Data: ${message.data.toString()}');
      }

      // Check if this is a call notification
      bool isCallNotification = _isCallMessage(message);
      print("🔍 Is call notification: $isCallNotification");

      if (isCallNotification) {
        print("📞 Showing CallKit for foreground call");
        await _showIncomingCall(message);
      }

      if (Platform.isIOS) {
        await forgroundMessage();
      }
    });

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📱 App opened from notification');
      print('Data: ${message.data}');

      // Don't show CallKit here, just handle navigation if needed
      // The background handler should have already shown the CallKit
    });

    // Listen to CallKit events
    _listenToCallKitEvents();
  }

  bool _isCallMessage(RemoteMessage message) {
    bool hasCallType = message.data.containsKey('call_type');
    bool hasIsCall = message.data.containsKey('isCall');
    bool notificationHasCall =
        message.notification?.title?.toLowerCase().contains('call') == true;
    bool dataHasCall =
        message.data['title']?.toLowerCase().contains('call') == true;

    return hasCallType || hasIsCall || notificationHasCall || dataHasCall;
  }

  Future<void> _showIncomingCall(RemoteMessage message) async {
    try {
      // Generate unique UUID for this call
      _currentCallUuid = _uuid.v4();

      print("🆔 Generated call UUID: $_currentCallUuid");

      // Extract caller info
      String callerName =
          message.data['caller_name'] ??
          message.data['title'] ??
          message.notification?.title ??
          'Unknown Caller';

      String callerNumber =
          message.data['caller_number'] ??
          message.data['handle'] ??
          '0000000000';

      String avatarUrl =
          message.data['avatar_url'] ?? 'https://i.pravatar.cc/100';

      int callType = message.data['call_type'] == 'video' ? 1 : 0;

      print("📞 Foreground call details:");
      print("  - Name: $callerName");
      print("  - Number: $callerNumber");
      print("  - Type: $callType");

      CallKitParams callKitParams = CallKitParams(
        id: _currentCallUuid!,
        nameCaller: callerName,
        appName: 'Call Demo',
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
          'fromForeground': true,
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

      await FlutterCallkitIncoming.showCallkitIncoming(callKitParams);
      print('✅ Foreground incoming call displayed for: $callerName');
    } catch (e) {
      print('❌ Error showing foreground incoming call: $e');
    }
  }

  void _listenToCallKitEvents() {
    print("🎧 Setting up CallKit event listeners");

    FlutterCallkitIncoming.onEvent.listen((CallEvent? event) {
      if (event == null) return;

      print('🎯 CallKit Event: ${event.event}');
      if (kDebugMode) {
        print('📊 CallKit Data: ${event.body}');
      }

      switch (event.event) {
        case Event.actionCallAccept:
          _handleCallAccept(event);
          break;
        case Event.actionCallDecline:
          _handleCallDecline(event);
          break;
        case Event.actionCallEnded:
          _handleCallEnded(event);
          break;
        case Event.actionCallTimeout:
          _handleCallTimeout(event);
          break;
        case Event.actionCallCallback:
          _handleCallCallback(event);
          break;
        case Event.actionCallIncoming:
          _handleCallIncoming(event);
          break;
        default:
          break;
      }
    });
  }

  void _handleCallAccept(CallEvent event) {
    print('✅ Call accepted');

    // Here you would:
    // 1. Connect to your call service (Agora, WebRTC, etc.)
    // 2. Navigate to call screen
    // 3. Start the actual call connection

    print('📊 Extra data: ${event.body['extra']}');
  }

  void _handleCallDecline(CallEvent event) {
    print('❌ Call declined');
    // Handle call decline logic
  }

  void _handleCallEnded(CallEvent event) {
    print('🔚 Call ended');
    _currentCallUuid = null;
  }

  void _handleCallTimeout(CallEvent event) {
    print('⏰ Call timeout - missed call');
    _currentCallUuid = null;
  }

  void _handleCallCallback(CallEvent event) {
    print('📞 Call callback from missed call notification');
    // Handle callback logic
  }

  void _handleCallIncoming(CallEvent event) {
    print('📱 Incoming call received event');
  }

  // Clean up handled messages periodically
  void clearOldHandledMessages() {
    if (_handledMessageIds.length > 100) {
      _handledMessageIds.clear();
    }
  }

  Future<void> endCurrentCall() async {
    if (_currentCallUuid != null) {
      await FlutterCallkitIncoming.endCall(_currentCallUuid!);
      _currentCallUuid = null;
      print('🔚 Current call ended');
    }
  }

  Future<void> endAllCalls() async {
    await FlutterCallkitIncoming.endAllCalls();
    _currentCallUuid = null;
    print('🔚 All calls ended');
  }
}
