import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Chapter 19 – App Icon Assets', () {
    // iOS icons
    const iosIconDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

    test('iOS 1024x1024 icon exists', () {
      final file = File('$iosIconDir/Icon-App-1024x1024@1x.png');
      expect(file.existsSync(), isTrue, reason: 'iOS 1024px icon must exist');
    });

    test('iOS 60x60@2x icon exists', () {
      final file = File('$iosIconDir/Icon-App-60x60@2x.png');
      expect(file.existsSync(), isTrue);
    });

    test('iOS 60x60@3x icon exists', () {
      final file = File('$iosIconDir/Icon-App-60x60@3x.png');
      expect(file.existsSync(), isTrue);
    });

    test('iOS launch image exists', () {
      final file = File(
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png',
      );
      expect(
        file.existsSync(),
        isTrue,
        reason: 'iOS launch screen image must exist',
      );
    });

    // Android icons
    test('Android mdpi icon exists', () {
      final file = File('android/app/src/main/res/mipmap-mdpi/ic_launcher.png');
      expect(file.existsSync(), isTrue);
    });

    test('Android hdpi icon exists', () {
      final file = File('android/app/src/main/res/mipmap-hdpi/ic_launcher.png');
      expect(file.existsSync(), isTrue);
    });

    test('Android xxhdpi icon exists', () {
      final file = File(
        'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png',
      );
      expect(file.existsSync(), isTrue);
    });

    test('Android xxxhdpi icon exists', () {
      final file = File(
        'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
      );
      expect(file.existsSync(), isTrue);
    });

    test('Android adaptive foreground icon exists', () {
      final file = File(
        'android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png',
      );
      expect(
        file.existsSync(),
        isTrue,
        reason: 'Adaptive icon foreground layer required for Android API 26+',
      );
    });

    test('Android adaptive icon XML exists', () {
      final file = File(
        'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      );
      expect(
        file.existsSync(),
        isTrue,
        reason: 'Adaptive icon XML required for Android API 26+',
      );
    });

    test('iOS display name is set in Info.plist', () {
      final file = File('ios/Runner/Info.plist');
      expect(file.existsSync(), isTrue);
      final content = file.readAsStringSync();
      expect(
        content.contains('CFBundleDisplayName'),
        isTrue,
        reason: 'Info.plist must have CFBundleDisplayName key',
      );
      expect(
        content.contains('UFC Fan App'),
        isTrue,
        reason: 'Display name must be "UFC Fan App"',
      );
    });

    test('Android app label is updated in AndroidManifest', () {
      final file = File('android/app/src/main/AndroidManifest.xml');
      expect(file.existsSync(), isTrue);
      final content = file.readAsStringSync();
      expect(
        content.contains('android:label="UFC Fan App"'),
        isTrue,
        reason: 'AndroidManifest must have label="UFC Fan App"',
      );
    });
  });
}
