import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_chat_app/core/presentation/app.dart';
import 'package:ai_chat_app/core/presentation/dependency_injection/dependency_injection.dart';

void main() {
  setUp(() async {
    await setupDependencyInjection();
  });

  testWidgets('Chat app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(
      child: AIChatApp(),
    ));

    // Verify that the app starts with the chat screen
    expect(find.text('AI Chat Assistant'), findsOneWidget);
    expect(find.text('Start a conversation!'), findsOneWidget);
    expect(find.text('Type your message...'), findsOneWidget);

    // Test suggestion chips
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text('How are you?'), findsOneWidget);
  });

  testWidgets('Message input test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: AIChatApp(),
    ));

    // Find the text input field
    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);

    // Enter some text
    await tester.enterText(textField, 'Hello, AI!');
    await tester.pump();

    // Verify the text was entered
    expect(find.text('Hello, AI!'), findsOneWidget);
  });
}
