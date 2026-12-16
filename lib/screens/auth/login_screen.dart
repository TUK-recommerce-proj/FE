import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';
import '../home/main_shell.dart';
import 'school_verify_screen.dart';

/// 01. 로그인 & 회원가입 화면 (아이디/비밀번호 로그인 -> 미인증 시 학교 인증 게이트)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSignup = false;
  bool _loading = false;
  final _idCtrl = TextEditingController(text: 'tuk2026');
  final _pwCtrl = TextEditingController(text: 'password123!');
  final _nickCtrl = TextEditingController(text: '공학관고수');

  Future<void> _submit() async {
    final id = _idCtrl.text.trim();
    final pw = _pwCtrl.text.trim();
    if (id.isEmpty || pw.isEmpty) {
      _toast('아이디와 비밀번호를 입력해 주세요.');
      return;
    }

    setState(() => _loading = true);
    final store = UeAppStore.instance;

    try {
      if (_isSignup) {
        final nick = _nickCtrl.text.trim().isEmpty ? '새내기' : _nickCtrl.text.trim();
        await UeApiClient.instance.register(loginId: id, password: pw, nickname: nick);
        store.loginId = id;
        store.nickname = nick;
        store.status = 'UNVERIFIED';
      } else {
        final res = await UeApiClient.instance.login(loginId: id, password: pw);
        store.loginId = id;
        store.status = res['verified'] == true ? 'ACTIVE' : 'UNVERIFIED';
      }
    } catch (_) {
      // 로컬 백엔드 서버가 꺼져 있어도 UI 시연 가능하도록 로컬 상태 전환
      store.loginId = id;
      if (_isSignup) {
        store.nickname = _nickCtrl.text.trim().isEmpty ? '공학관고수' : _nickCtrl.text.trim();
        store.status = 'UNVERIFIED';
      } else {
        store.status = 'ACTIVE';
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }

    if (!mounted) return;
    if (store.status == 'UNVERIFIED') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SchoolVerifyScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    }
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
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: UeColors.primary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text(
                        'UE',
                        style: TextStyle(color: UeColors.white, fontSize: 28, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _isSignup ? '회원가입' : '유이 (University Ecosystem)',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: UeColors.textMain),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSignup
                        ? '계정 생성 후 다음 단계에서 학교 웹메일 인증을 진행합니다.'
                        : '대학 구성원 전용 캠퍼스 거래 · 재능 · AI 생태계',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: UeColors.textSub),
                  ),
                  const SizedBox(height: 28),
                  const Text('아이디', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.textSub)),
                  const SizedBox(height: 6),
                  TextField(controller: _idCtrl, decoration: const InputDecoration(hintText: '아이디 입력')),
                  const SizedBox(height: 14),
                  const Text('비밀번호', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.textSub)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pwCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(hintText: '비밀번호 입력 (8자 이상)'),
                  ),
                  if (_isSignup) ...[
                    const SizedBox(height: 14),
                    const Text('닉네임 (교내 유일성 검증)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.textSub)),
                    const SizedBox(height: 6),
                    TextField(controller: _nickCtrl, decoration: const InputDecoration(hintText: '예: 공학관고수')),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: UeColors.primary,
                      foregroundColor: UeColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _loading ? '처리 중...' : (_isSignup ? '계정 만들기 (UNVERIFIED)' : '로그인'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => setState(() => _isSignup = !_isSignup),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: UeColors.textMain,
                      side: const BorderSide(color: UeColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _isSignup ? '이미 계정이 있어요 (로그인)' : '회원가입 (미인증 → 학교 인증 체험)',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: UeColors.bgApp,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: UeColors.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('인증 정책 안내 (에브리타임 방식)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.primary)),
                        SizedBox(height: 4),
                        Text(
                          '아이디·비밀번호로 간편하게 로그인하며, 실제 서비스 이용은 대학 공식 웹메일(@ac.kr) 최초 1회 인증 후 개방됩니다.',
                          style: TextStyle(fontSize: 11, color: UeColors.textSub, height: 1.45),
                        ),
                      ],
                    ),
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
