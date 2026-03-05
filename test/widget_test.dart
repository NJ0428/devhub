import 'package:flutter_test/flutter_test.dart';
import 'package:devhub/main.dart';

void main() {
  testWidgets('대시보드 로드 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const DevHubApp());

    // 대시보드 타이틀이 표시되는지 확인
    expect(find.text('대시보드'), findsWidgets);
  });
}
