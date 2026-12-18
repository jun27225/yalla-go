// Profile photo selection, with the gallery and app-documents folder replaced
// by fakes (the real picker needs a device).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/providers/navigation_provider.dart';
import 'package:yalla_go/screens/main_shell.dart';

import 'helpers.dart';

class FakePicker extends ImagePickerPlatform with MockPlatformInterfaceMixin {
  FakePicker(this.result);

  String? result; // null = the user cancelled
  ImageSource? lastSource;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    lastSource = source;
    return result == null ? null : XFile(result!);
  }
}

class FakePaths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  FakePaths(this.docs);

  final String docs;

  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

void main() {
  late LocalStorage storage;
  late Directory docs;
  late FakePicker picker;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    final tmp = await Directory.systemTemp.createTemp('yalla_go_photo');
    storage = await LocalStorage.init(hivePath: tmp.path);
    docs = await Directory('${tmp.path}/docs').create();
    // A real JPEG so the avatar can actually be decoded and shown.
    final source = File(
      'assets/images/places/alx-delices-1.jpg',
    ).copySync('${tmp.path}/picked.jpg');
    picker = FakePicker(source.path);
    ImagePickerPlatform.instance = picker;
    PathProviderPlatform.instance = FakePaths(docs.path);
  });

  Future<({dynamic user})> openProfile(WidgetTester tester) async {
    setScreen(tester);
    final app = await pumpWithProviders(
      tester,
      storage,
      const MainShell(),
      nav: NavigationProvider()..goTo(AppTab.profile),
    );
    return (user: app.user);
  }

  testWidgets(
    'choosing a gallery photo copies it into app storage and shows it',
    (tester) async {
      final app = await openProfile(tester);
      expect(app.user.avatarPath, isNull);

      await tester.tap(find.byTooltip('Change photo'));
      await tester.pumpAndSettle();
      expect(find.text('Choose from gallery'), findsOneWidget);
      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Remove photo'), findsNothing);

      await tester.tap(find.text('Choose from gallery'));
      await settleIo(tester);

      expect(picker.lastSource, ImageSource.gallery);
      final saved = app.user.avatarPath as String?;
      expect(saved, isNotNull);
      expect(saved, startsWith(docs.path));
      expect(File(saved!).existsSync(), isTrue);
      expect(storage.avatarPath, saved, reason: 'saved to SharedPreferences');
      expect(
        find.byWidgetPredicate(
          (w) => w is CircleAvatar && w.foregroundImage is FileImage,
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancelling the picker keeps the current photo', (tester) async {
    final app = await openProfile(tester);
    final before = app.user.avatarPath;
    expect(before, isNotNull);
    picker.result = null;

    await tester.tap(find.byTooltip('Change photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await settleIo(tester);

    expect(picker.lastSource, ImageSource.camera);
    expect(app.user.avatarPath, before);
  });

  testWidgets('remove photo clears it', (tester) async {
    final app = await openProfile(tester);
    expect(app.user.avatarPath, isNotNull);
    await tester.tap(find.byTooltip('Change photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove photo'));
    await settleIo(tester);
    expect(app.user.avatarPath, isNull);
    expect(storage.avatarPath, isNull);
  });
}
