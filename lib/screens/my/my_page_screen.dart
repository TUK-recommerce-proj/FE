import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';
import '../auth/login_screen.dart';

/// 08. 마이페이지 (물품 거래 vs 멘토링 완료 실적 분리 · 관심 태그 알림 · 로그아웃)
class MyPageScreen extends StatelessWidget {
  final VoidCallback onJumpToMentoringWrite;
  const MyPageScreen({super.key, required this.onJumpToMentoringWrite});

  @override
  Widget build(BuildContext context) {
    final store = UeAppStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('마이페이지')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 프로필 카드
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: UeColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UeColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: UeColors.primaryLight,
                      child: Text(store.nickname[0], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: UeColors.primary)),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(store.nickname, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text('${store.universityName} · 컴퓨터공학부 (타인 비공개)', style: const TextStyle(fontSize: 12, color: UeColors.textSub)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _statBox('${store.mySellCompleted}회', '판매 완료', UeColors.primary),
                    const SizedBox(width: 8),
                    _statBox('${store.myBuyCompleted}회', '구매 완료', UeColors.primary),
                    const SizedBox(width: 8),
                    _statBox('${store.myMentoringCompleted}회', '멘토링 완료 (★4.9)', UeColors.accent),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 내 멘토링 & 후기
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: UeColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UeColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('내 멘토링 & 후기', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: UeColors.border)),
                  title: const Text('자격증명 자료 첨부해 멘토링 글 쓰기', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onJumpToMentoringWrite,
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: UeColors.border)),
                  title: const Text('내가 받은 멘토링 후기 (12건 · ★4.9)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('⭐ 완료 기반 멘토링 후기 12건 · 평균 4.9점')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 관심 태그 알림
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: UeColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UeColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('관심 태그 자동 매칭 알림', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: store.interestTags
                      .map((t) => Chip(
                            label: Text('$t 🔔', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.primaryDark)),
                            backgroundColor: UeColors.primaryLight,
                            side: const BorderSide(color: UeColors.primaryBorder),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 6),
                const Text('등록한 관심 태그의 판매글·구매글이 올라오면 즉시 푸시 알림을 받습니다.', style: TextStyle(fontSize: 11, color: UeColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          OutlinedButton(
            onPressed: () async {
              await UeApiClient.instance.clearTokens();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: UeColors.danger,
              side: const BorderSide(color: UeColors.dangerBorder),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('로그아웃', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(color: UeColors.bgApp, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: UeColors.textSub)),
          ],
        ),
      ),
    );
  }
}
