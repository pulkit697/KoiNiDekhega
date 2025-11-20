import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';

class DeepLinkService {
  static Future<String> createInviteLink({
    required String institutionId,
    required String role,
    required String token,
  }) async {
    try {
      final dynamicLinkParams = DynamicLinkParameters(
        uriPrefix: 'https://edupulse.page.link',
        link: Uri.parse(
          'https://edupulse.app/invite?token=$token&role=$role&institution=$institutionId',
        ),
        androidParameters: const AndroidParameters(
          packageName: 'com.edupulse.app',
          minimumVersion: 1,
        ),
        iosParameters: const IOSParameters(
          bundleId: 'com.edupulse.app',
          minimumVersion: '1.0.0',
        ),
        socialMetaTagParameters: SocialMetaTagParameters(
          title: 'Join EDUPULSE',
          description: 'Join as $role using this invite link',
        ),
      );

      final shortLink = await FirebaseDynamicLinks.instance.buildShortLink(
        dynamicLinkParams,
      );

      return shortLink.shortUrl.toString();
    } catch (e) {
      throw Exception('Failed to create invite link: $e');
    }
  }

  static Future<void> handleDynamicLink() async {
    final instance = FirebaseDynamicLinks.instance;
    
    // Handle link when app is opened from terminated state
    final initialLink = await instance.getInitialLink();
    if (initialLink != null) {
      _handleLink(initialLink);
    }

    // Handle link when app is opened from background
    instance.onLink.listen((dynamicLinkData) {
      _handleLink(dynamicLinkData);
    });
  }

  static void _handleLink(PendingDynamicLinkData linkData) {
    final uri = linkData.link;
    final token = uri.queryParameters['token'];
    final role = uri.queryParameters['role'];
    final institutionId = uri.queryParameters['institution'];

    if (token != null && role != null && institutionId != null) {
      // Store invite link data for signup screen
      // This will be handled by the signup screen
    }
  }
}

