import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'core.dart';
import 'screens.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.rain.soundcloud_rain.audio',
    androidNotificationChannelName: 'SoundCloud rain',
    androidNotificationOngoing: true,
  );
  await app.init();
  runApp(const RainApp());
}

class RainApp extends StatelessWidget {
  const RainApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) => MaterialApp(
          title: 'SoundCloud rain',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: rootMessenger,
          theme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.black,
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFCFD6FF),
              surface: Colors.black,
            ),
          ),
          home: app.email == null ? const LoginScreen() : const Shell(),
        ),
      );
}
