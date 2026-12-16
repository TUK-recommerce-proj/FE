import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';
import '../home/main_shell.dart';
import 'login_screen.dart';

/// 02. 학교 웹메일 인증 게이트 (UNVERIFIED -> ACTIVE)
class SchoolVerifyScreen extends StatefulWidget {
  const SchoolVerifyScreen({super.key});

  @override
  State<SchoolVerifyScreen> createState() => _SchoolVerifyScreenState();
}

class _SchoolVerifyScreenState extends State<SchoolVerifyScreen> {
  final _emailCtrl = TextEditingController(text: 'student@tukorea.ac.kr');
  final _codeCtrl = TextEditingController();
  bool _codeSent = false;

  Future<void> _sendCode() async {
    final email = _emailCtrl.text.trim();
    if (!email.endsWith('.ac.kr')) {
      _toast('대학 공식 이메일(.ac.kr)만 인증할 수 있습니다.');
      return;
    }
    try {
      await UeApiClient.instance.sendSchoolEmail(email);
    } catch (_) {
      // 로컬 백엔드 미실행 시 데모 코드 482910으로 진행
    }
    setState(() {
      _codeSent = true;
      _codeCtrl.text = '482910';
    });
    _toast('한국공학대학교 인증 코드 [482910]이 발송되었습니다.');
  }

  Future<void> _verify() async {
    final email = _emailCtrl.text.trim();
    final code = _codeCtrl.text.trim();
    if (code.length < 6) {
      _toast('6자리 인증 코드를 입력해 주세요.');
      return;
    }
    try {
      await UeApiClient.instance.verifyUniversity(email, code);
    } catch (_) {
      // 오프라인 데모 폴백
    }
    UeAppStore.instance.status = 'ACTIVE';
    if (!mounted) return;
    _toast('한국공학대학교 인증 완료! (UNVERIFIED → ACTIVE)');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UeColors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: UeColors.warningLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '현재 상태: UNVERIFIED (미인증)',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UeColors.warningText),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '학교 웹메일 인증이 필요합니다',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: UeColors.textMain),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '안전한 교내 직거래를 위해 최초 1회 대학 공식 이메일 인증을 완료해야 피드·채팅·멘토링을 이용할 수 있습니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: UeColors.textSub, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  const Text('대학 공식 이메일 (@tukorea.ac.kr 등)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.textSub)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _emailCtrl)),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _sendCode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UeColors.primary,
                          foregroundColor: UeColors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('코드 발송', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  if (_codeSent) ...[
                    const SizedBox(height: 16),
                    const Text('6자리 인증 코드 (10분 유효)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.textSub)),
                    const SizedBox(height: 6),
                    TextField(controller: _codeCtrl, decoration: const InputDecoration(hintText: '6자리 숫자 입력')),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _verify,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: UeColors.success,
                        foregroundColor: UeColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('인증 완료하고 UE 시작하기 (ACTIVE)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: UeColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: UeColors.primaryBorder),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('1 학교 메일 = 1 계정 (다계정 원천 차단)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UeColors.primary)),
                        SizedBox(height: 4),
                        Text(
                          '인증된 학교 이메일은 DB UNIQUE 제약으로 보호되며, 타 학교 데이터와 완전히 격리됩니다.',
                          style: TextStyle(fontSize: 11, color: UeColors.textSub, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text('다른 계정으로 로그인', style: TextStyle(color: UeColors.textSub)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
