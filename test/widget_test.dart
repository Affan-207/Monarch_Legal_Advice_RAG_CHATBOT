// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:monarch_project/main.dart';
import 'package:monarch_project/main2.dart';
import 'package:monarch_project/main3.dart';
import 'package:monarch_project/main4.dart';
import 'package:monarch_project/main5.dart';

void main() {
  testWidgets('welcome screen builds with its bundled image', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MonarchApp());
    await tester.pumpAndSettle();

    expect(find.text('Monarch'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Get Started opens the registration screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MonarchApp());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('existing-account button opens the sign-in screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MonarchApp());
    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('sign-up validates all fields and matching passwords', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Morgan');
    await tester.enterText(find.byType(TextField).at(2), 'not-an-email');
    await tester.enterText(find.byType(TextField).at(3), 'short');
    await tester.enterText(find.byType(TextField).at(4), 'different');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('sign-in requires a valid email and a password', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('valid sign-up navigates to the home screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Morgan');
    await tester.enterText(find.byType(TextField).at(2), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(3), 'password123');
    await tester.enterText(find.byType(TextField).at(4), 'password123');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('What would you like to know?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('valid sign-in navigates to the home screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.enterText(find.byType(TextField).at(0), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('What would you like to know?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selecting a domain opens its chat screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.ensureVisible(find.text('Family & Marriage Law'));
    await tester.tap(find.text('Family & Marriage Law'));
    await tester.pumpAndSettle();

    expect(find.byType(ChatAnswerScreen), findsOneWidget);
    expect(
      find.text('Ask a question to start the conversation.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('home question opens chat and follow-up questions are shown', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.enterText(find.byType(TextField), 'How do I start a claim?');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(find.byType(ChatAnswerScreen), findsOneWidget);
    expect(find.text('How do I start a claim?'), findsNWidgets(2));
    expect(
      find.text('TODO: Display the response returned by the backend here.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField),
      'What documents are needed?',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(find.text('How do I start a claim?'), findsNWidgets(2));
    expect(find.text('What documents are needed?'), findsOneWidget);
    expect(
      find.text('TODO: Display the response returned by the backend here.'),
      findsNWidgets(2),
    );
    expect(find.textContaining('Demo response'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home menu opens the drawer without demo profile data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.byType(MonarchDrawer), findsOneWidget);
    expect(
      find.text('No chats yet. Start one from the home screen.'),
      findsOneWidget,
    );
    expect(
      find.text('TODO: Load account profile from the backend.'),
      findsOneWidget,
    );
    expect(find.text('Demo account'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chat menu opens the drawer and New chat returns home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.tap(find.text('Family & Marriage Law'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.byType(MonarchDrawer), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(MonarchDrawer),
            matching: find.text('New chat'),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(find.byType(MonarchDrawer), findsNothing);
    expect(find.text('What would you like to know?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawer lists ongoing and previous chats and reopens a chat', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.enterText(
      find.byType(TextField),
      'First conversation question',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final Finder drawer = find.byType(MonarchDrawer);
    expect(
      find.descendant(
        of: drawer,
        matching: find.text('First conversation question'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(MonarchDrawer),
            matching: find.text('New chat'),
          )
          .first,
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Second conversation question',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final Finder currentDrawer = find.byType(MonarchDrawer);
    expect(
      find.descendant(
        of: currentDrawer,
        matching: find.text('Second conversation question'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: currentDrawer,
        matching: find.text('First conversation question'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: currentDrawer,
        matching: find.text('First conversation question'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First conversation question'), findsNWidgets(2));
    expect(find.text('Second conversation question'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
