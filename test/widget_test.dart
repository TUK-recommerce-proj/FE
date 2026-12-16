import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ue_front/core/theme/app_theme.dart';
import 'package:ue_front/main.dart';
import 'package:ue_front/screens/home/main_shell.dart';

void main() {
  testWidgets('UE 앱 로그인 및 메인 셸(홈/등록/채팅/마이) 정상 렌더링 검증', (WidgetTester tester) async {
    await tester.pumpWidget(const UeApp());
    expect(find.text('유이 (University Ecosystem)'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(theme: buildUeTheme(), home: const MainShell()));
    await tester.pumpAndSettle();
    expect(find.text('한국공학대학교'), findsOneWidget);
    expect(find.text('전체'), findsOneWidget);
  });
}
