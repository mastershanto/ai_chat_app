import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_chat_app/providers/chat_provider.dart';
import 'package:ai_chat_app/screens/chat_screen.dart';
import 'package:ai_chat_app/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ChatProvider(),
      child: MaterialApp(
        title: 'AI Chat App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const ChatScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
