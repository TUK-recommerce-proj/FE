import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';
import '../chat/chat_screens.dart';

/// 04. 판매글/구매글 상세 (3단 외부 시세 비교 + 공개 댓글 가격 제안)
class SellDetailScreen extends StatefulWidget {
  final PostItem post;
  const SellDetailScreen({super.key, required this.post});

  @override
  State<SellDetailScreen> createState() => _SellDetailScreenState();
}

class _SellDetailScreenState extends State<SellDetailScreen> {
  final _commentCtrl = TextEditingController();
  final _offerCtrl = TextEditingController();
  bool _isOffer = false;

  void _addComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    final offerPrice = _isOffer ? (int.tryParse(_offerCtrl.text.trim()) ?? 15000) : null;
    setState(() {
      widget.post.comments.add(
        CommentItem(
          id: DateTime.now().millisecondsSinceEpoch,
          author: '${UeAppStore.instance.nickname}(나)',
          content: text,
          isOffer: _isOffer,
          offerPrice: offerPrice,
          timeLabel: '방금 전',
        ),
      );
      _commentCtrl.clear();
      _offerCtrl.clear();
      _isOffer = false;
    });
  }

  void _openChat([int? agreedPrice]) {
    final p = widget.post;
    final room = ChatRoomItem(
      id: DateTime.now().millisecondsSinceEpoch,
      partnerNickname: p.sellerNickname,
      productTitle: p.title,
      isMentoring: false,
      agreedPrice: agreedPrice ?? p.price,
      step: 0,
      messages: [
        ChatMessage(from: 'sys', text: '${agreedPrice ?? p.price}원 거래 요청으로 STOMP 채팅방이 개설되었습니다.'),
      ],
    );
    UeAppStore.instance.chats.insert(0, room);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatRoomScreen(room: room)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final isBuy = p.type == PostType.buy;

    return Scaffold(
      appBar: AppBar(title: Text(isBuy ? '구매글 (구해요) 상세' : '판매글 상세')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Container(
                  height: 150,
                  color: isBuy ? UeColors.warningLight : UeColors.primaryLight,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isBuy ? '[구매 희망 상품 요청]' : '[전공교재 실물 사진 영역]',
                        style: TextStyle(fontWeight: FontWeight.w700, color: isBuy ? UeColors.warningText : UeColors.primary),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: UeColors.white, borderRadius: BorderRadius.circular(999)),
                        child: Text('✨ ${p.aiBadge}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UeColors.primaryDark)),
                      ),
                    ],
                  ),
                ),

                // 작성자 정보 (학과 비공개)
                Container(
                  color: UeColors.white,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: UeColors.primaryLight,
                        child: Text(p.sellerNickname[0], style: const TextStyle(fontWeight: FontWeight.w800, color: UeColors.primary)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.sellerNickname, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                          Text(
                            '한국공학대 인증 회원 · 거래완료 ${p.sellerCompletedCount}회 (학과 비공개)',
                            style: const TextStyle(fontSize: 11, color: UeColors.textSub),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: UeColors.border),

                // 본문 & 3단 외부 시세 비교
                Container(
                  color: UeColors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.tags.join(' '), style: const TextStyle(fontSize: 12, color: UeColors.primary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(p.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${p.price}원', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: UeColors.primary)),
                          Row(
                            children: [
                              OutlinedButton(
                                onPressed: () => setState(() {
                                  p.liked = !p.liked;
                                  p.favoriteCount += p.liked ? 1 : -1;
                                }),
                                child: Text('${p.liked ? '❤️' : '🤍'} ${p.favoriteCount}'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: p.status == ProductStatus.reserved ? null : () => _openChat(),
                                style: ElevatedButton.styleFrom(backgroundColor: UeColors.primary, foregroundColor: UeColors.white),
                                child: Text(isBuy ? '이 물건 팔기' : (p.status == ProductStatus.reserved ? '예약됨' : '정가 구매요청')),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(p.description, style: const TextStyle(fontSize: 13, color: UeColors.textSub, height: 1.55)),
                      if (p.externalPrice != null) ...[
                        const SizedBox(height: 16),
                        _buildPriceCompare(p.externalPrice!),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // 공개 댓글 & 가격 제안
                Container(
                  color: UeColors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('공개 댓글 · 가격 제안 (${p.comments.length})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('문의와 가격 제안은 공개 댓글로 진행되며, 수락 시 1:1 채팅방이 열립니다.', style: TextStyle(fontSize: 11, color: UeColors.textMuted)),
                      const SizedBox(height: 12),
                      ...p.comments.map((c) => Container(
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
                                    Text('${c.author}${c.isSeller ? ' (작성자)' : ''}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                    Text(c.timeLabel, style: const TextStyle(fontSize: 11, color: UeColors.textMuted)),
                                  ],
                                ),
                                if (c.isOffer && c.offerPrice != null) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: UeColors.primaryLight, borderRadius: BorderRadius.circular(6)),
                                    child: Text('제안가: ${c.offerPrice}원', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UeColors.primaryDark)),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text(c.content, style: const TextStyle(fontSize: 13)),
                                if (c.isOffer) ...[
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: () => _openChat(c.offerPrice),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: UeColors.primary,
                                      foregroundColor: UeColors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    ),
                                    child: const Text('이 제안에 거래 요청 (1:1 채팅 열기)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 하단 댓글 입력창
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            decoration: const BoxDecoration(
              color: UeColors.white,
              border: Border(top: BorderSide(color: UeColors.border)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Checkbox(value: _isOffer, onChanged: (v) => setState(() => _isOffer = v ?? false)),
                    const Text('가격 제안 첨부', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UeColors.primary)),
                    if (_isOffer) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120,
                        height: 34,
                        child: TextField(
                          controller: _offerCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '제안가(원)', contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                        ),
                      ),
                    ],
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _commentCtrl, decoration: const InputDecoration(hintText: '문의 또는 가격 제안 댓글 입력...'))),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _addComment,
                      style: ElevatedButton.styleFrom(backgroundColor: UeColors.primary, foregroundColor: UeColors.white),
                      child: const Text('등록'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCompare(ExternalPriceInfo info) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UeColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: UeColors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('3단 외부 시세 비교 (${info.source} · 24h 캐싱)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UeColors.primaryDark)),
          const SizedBox(height: 10),
          Row(
            children: [
              _priceBox('외부 신품 최저가', '${info.newMin}원', false),
              const SizedBox(width: 6),
              _priceBox('외부 중고 최저가', '${info.usedMin}원', false),
              const SizedBox(width: 6),
              _priceBox('UE 교내 평균가', '${info.ueAvg}원', true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceBox(String label, String val, bool highlight) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: UeColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: highlight ? UeColors.primary : UeColors.border, width: highlight ? 1.5 : 1),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: UeColors.textSub)),
            const SizedBox(height: 4),
            Text(val, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: highlight ? UeColors.primary : UeColors.textMain)),
          ],
        ),
      ),
    );
  }
}
