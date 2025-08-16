import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotiService {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  void requestPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined permission');
      Future.delayed(Duration(seconds: 2), () {
        print('Requesting permission again...');
        AppSettings.openAppSettings(type: AppSettingsType.notification);
      });
    }
  }

  Future<String> getDeviceToken() async {
    String? token = await messaging.getToken();
    if (token != null) {
      print("Device Token: $token");
      return token;
    } else {
      print("Failed to get device token");
      return '';
    }
  }
}
