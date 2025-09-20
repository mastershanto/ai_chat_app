import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_chat_app/main.dart';

void main() {
  testWidgets('Chat app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app starts with the chat screen
    expect(find.text('AI Chat Assistant'), findsOneWidget);
    expect(find.text('Start a conversation!'), findsOneWidget);
    expect(find.text('Type your message...'), findsOneWidget);

    // Test suggestion chips
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text('How are you?'), findsOneWidget);
  });

  testWidgets('Message input test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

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
