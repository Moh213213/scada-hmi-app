import 'package:flutter/material.dart';
import 'screens/mixer_screen.dart';

class MixerScadaApp extends StatelessWidget {
  const MixerScadaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIXER SCADA HMI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A85A), brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF111820),
        useMaterial3: true,
      ),
      home: const MixerScreen(),
    );
  }
}
