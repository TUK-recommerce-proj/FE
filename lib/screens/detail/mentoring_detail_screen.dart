import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';
import '../chat/chat_screens.dart';

/// 05. 멘토링 상세 (자체 자격증명 첨부 + '멘토링 N회 완료' + 거래 완료 기반 후기)
class MentoringDetailScreen extends StatelessWidget {
  final PostItem post;
  const MentoringDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('캠퍼스 멘토링 상세')),
      body: ListView(
        children: [
          Container(
            color: UeColors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 멘토 프로필 카드 ('멘토링 N회 완료')
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: UeColors.accentLight,
                      child: Text(post.sellerNickname[0], style: const TextStyle(fontWeight: FontWeight.w800, color: UeColors.accent)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(post.sellerNickname, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                              const SizedBox(width: 6),
                              if (post.proofAttachments.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(color: UeColors.accentLight, borderRadius: BorderRadius.circular(6)),
                                  child: const Text('자격증명 첨부', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: UeColors.accent)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '한국공학대 인증 회원 · 멘토링 ${post.sellerCompletedCount}회 완료 (학과 비공개)',
                            style: const TextStyle(fontSize: 11, color: UeColors.textSub),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(post.tags.join(' '), style: const TextStyle(fontSize: 12, color: UeColors.primary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(post.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1회 ${post.price}원', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: UeColors.accent)),
                    ElevatedButton(
                      onPressed: () {
                        final room = ChatRoomItem(
                          id: DateTime.now().millisecondsSinceEpoch,
                          partnerNickname: post.sellerNickname,
                          productTitle: post.title,
                          isMentoring: true,
                          agreedPrice: post.price,
                          step: 0,
                          messages: [
                            ChatMessage(from: 'sys', text: '멘토링 신청으로 1:1 STOMP 채팅방이 개설되었습니다.'),
                          ],
                        );
                        UeAppStore.instance.chats.insert(0, room);
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatRoomScreen(room: room)));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: UeColors.accent, foregroundColor: UeColors.white),
                      child: const Text('멘토링 신청하기 (채팅)'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(post.description, style: const TextStyle(fontSize: 13, color: UeColors.textSub, height: 1.55)),
                const SizedBox(height: 16),

                // 멘토 자체 자격 증명 자료 카드
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: UeColors.accentLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: UeColors.accentBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('멘토가 직접 첨부한 자격 증명 자료 (${post.proofAttachments.length})',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UeColors.accentDark)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: UeColors.white, borderRadius: BorderRadius.circular(6)),
                            child: const Text('자체 첨부', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: UeColors.accent)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...post.proofAttachments.map((att) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: UeColors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: UeColors.accentBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: UeColors.accentLight, borderRadius: BorderRadius.circular(8)),
                                  child: Text(att.tag, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UeColors.accentDark)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(att.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UeColors.accentDark)),
                                      Text(att.detail, style: const TextStyle(fontSize: 11, color: UeColors.textSub)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const Text(
                        '※ 개인정보(학번·이름) 마스킹 업로드 · 허위/조작 자료는 신고 시 즉시 제재됩니다.',
                        style: TextStyle(fontSize: 10, color: UeColors.accent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 거래 완료 기반 멘티 후기
          Container(
            color: UeColors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('거래 완료 기반 멘티 후기 (${post.reviewCount}) · 평균 ★ ${post.rating}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('실제 4단계 거래 완료 확인을 거친 멘티만 거래당 1회 작성할 수 있습니다.',
                    style: TextStyle(fontSize: 11, color: UeColors.textMuted)),
                const SizedBox(height: 12),
                ...post.reviews.map((r) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: UeColors.bgApp,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: UeColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(r.author, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                              Text('★' * r.rating, style: const TextStyle(fontSize: 12, color: UeColors.warning, fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(r.tags.join('  '), style: const TextStyle(fontSize: 10, color: UeColors.accent, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(r.content, style: const TextStyle(fontSize: 12, color: UeColors.textSub)),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
