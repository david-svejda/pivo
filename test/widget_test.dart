import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pivo/main.dart';

void main() {
  testWidgets('app launches', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PivoApp()));
    await tester.pump();
  });
}
