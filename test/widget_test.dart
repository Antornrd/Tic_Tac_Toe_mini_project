import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_firebase/main.dart';
import 'package:flutter/material.dart';

void main() {
testWidgets('App launches without crashing', (WidgetTester tester) async {
// Build the app
await tester.pumpWidget(const TicTacToeApp());


// Verify something exists on screen
expect(find.byType(MaterialApp), findsOneWidget);

});
}
