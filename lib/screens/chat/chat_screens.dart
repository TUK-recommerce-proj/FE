import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';

/// 07-A. 1:1 실시간 채팅방 목록
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  Widget build(BuildContext context) {
    final chats = UeAppStore.instance.chats;

    return Scaffold(
      appBar: AppBar(title: const Text('1:1 실시간 채팅 (STOMP)')),
      body: ListView.separated(
        itemCount: chats.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: UeColors.border),
        itemBuilder: (_, idx) {
          final room = chats[idx];
          final stepText = room.isMentoring
              ? ['모집중', '매칭요청', '진행중', '멘토링 완료'][room.step]
              : ['판매중', '예약요청', '예약됨', '판매완료'][room.step];

          return ListTile(
            tileColor: UeColors.white,
            leading: CircleAvatar(
              backgroundColor: room.isMentoring ? UeColors.accentLight : UeColors.primaryLight,
              child: Text(
                room.isMentoring ? '멘토' : '거래',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: room.isMentoring ? UeColors.accent : UeColors.primary),
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(room.partnerNickname, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: UeColors.primaryLight, borderRadius: BorderRadius.circular(6)),
                  child: Text(stepText, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: UeColors.primaryDark)),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${room.productTitle} · ${room.agreedPrice}원', style: const TextStyle(fontSize: 11, color: UeColors.primary, fontWeight: FontWeight.w600)),
                Text(room.messages.last.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: UeColors.textSub)),
              ],
            ),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatRoomScreen(room: room)));
              setState(() {});
            },
          );
        },
      ),
    );
  }
}

/// 07-B. 1:1 실시간 채팅방 (4단계 거래 상태머신 + BLK-03 + TRST-04 하단 시트)
class ChatRoomScreen extends StatefulWidget {
  final ChatRoomItem room;
  const ChatRoomScreen({super.key, required this.room});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      widget.room.messages.add(ChatMessage(from: 'me', text: text));
      _msgCtrl.clear();
    });
  }

  void _advanceStep(int next) {
    if (next == 3) {
      _showConfirmBottomSheet();
      return;
    }
    setState(() {
      widget.room.step = next;
      widget.room.messages.add(
        ChatMessage(
          from: 'sys',
          text: next == 1
              ? '예약 요청이 전송되었습니다. (1상품 1활성예약 검증 통과)'
              : '예약이 확정되었습니다! 진행 중에는 상대 차단이 불가합니다(BLK-03).',
        ),
      );
    });
  }

  void _showConfirmBottomSheet() {
    final r = widget.room;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              r.isMentoring ? '🎓 멘토링 완료를 확인해 주세요' : '🤝 거래 완료를 확인해 주세요',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              '${r.productTitle} (합의 금액 ${r.agreedPrice}원)이 정상적으로 완료되었나요?',
              style: const TextStyle(fontSize: 13, color: UeColors.textSub),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: UeColors.primaryLight, borderRadius: BorderRadius.circular(10)),
              child: const Text(
                '🛡️ TRST-04 어뷰징 방지: 동일 상대와의 완료 거래는 7일 내 1회만 완료 횟수에 반영됩니다.',
                style: TextStyle(fontSize: 11, color: UeColors.primaryDark, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('아니요'))),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        r.step = 3;
                        r.messages.add(const ChatMessage(from: 'sys', text: '최종 완료 확인됨! 양측 완료 횟수가 +1 갱신되었습니다.'));
                        if (r.isMentoring) {
                          UeAppStore.instance.myMentoringCompleted += 1;
                        } else {
                          UeAppStore.instance.myBuyCompleted += 1;
                        }
                      });
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: UeColors.primary, foregroundColor: UeColors.white),
                    child: const Text('네, 완료 확인 (+1)'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.room;
    final steps = r.isMentoring ? ['모집중', '매칭요청', '진행중', '멘토링 완료'] : ['판매중', '예약요청', '예약됨', '완료'];

    return Scaffold(
      appBar: AppBar(
        title: Text('${r.partnerNickname}님과의 채팅'),
        actions: [
          if (r.step == 1 || r.step == 2)
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🛡️ BLK-03: 진행 중인 거래 상대는 차단할 수 없습니다!')),
              ),
              child: const Text('차단불가', style: TextStyle(fontSize: 11, color: UeColors.danger)),
            ),
        ],
      ),
      body: Column(
        children: [
          // 상단 4단계 거래 상태머신 카드
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: UeColors.white,
              border: Border(bottom: BorderSide(color: UeColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.productTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        Text('합의 금액: ${r.agreedPrice}원', style: const TextStyle(fontSize: 12, color: UeColors.primary, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: UeColors.primaryLight, borderRadius: BorderRadius.circular(6)),
                      child: Text(steps[r.step], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UeColors.primaryDark)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: UeColors.grayBg, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (i) => Text(
                          '${i + 1}. ${steps[i]}',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: r.step >= i ? UeColors.primary : UeColors.textMuted),
                        )),
                  ),
                ),
                const SizedBox(height: 8),
                if (r.step < 3)
                  ElevatedButton(
                    onPressed: () => _advanceStep(r.step + 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: r.step == 2 ? UeColors.success : (r.step == 1 ? UeColors.warning : UeColors.primary),
                      foregroundColor: UeColors.white,
                    ),
                    child: Text(
                      r.step == 0
                          ? (r.isMentoring ? '멘토링 매칭 요청 보내기' : '예약 요청 보내기 (1시간 유효)')
                          : (r.step == 1
                              ? (r.isMentoring ? '매칭 수락 (진행중 전환)' : '예약 수락 (RESERVED 전환)')
                              : (r.isMentoring ? '🎓 멘토링 완료 처리 (멘티 확인 시트 호출)' : '🤝 판매완료 처리 (구매자 확인 시트 호출)')),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  Text(
                    r.isMentoring ? '✨ 멘토링이 최종 완료되었습니다!' : '✨ 거래가 최종 완료되었습니다!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UeColors.success),
                  ),
              ],
            ),
          ),

          // 메시지 목록
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: r.messages.length,
              itemBuilder: (_, idx) {
                final m = r.messages[idx];
                if (m.from == 'sys') {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(color: UeColors.border, borderRadius: BorderRadius.circular(999)),
                      child: Text(m.text, style: const TextStyle(fontSize: 11, color: UeColors.textSub, fontWeight: FontWeight.w600)),
                    ),
                  );
                }
                final isMe = m.from == 'me';
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                    constraints: const BoxConstraints(maxWidth: 260),
                    decoration: BoxDecoration(
                      color: isMe ? UeColors.primary : UeColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: isMe ? null : Border.all(color: UeColors.border),
                    ),
                    child: Text(m.text, style: TextStyle(fontSize: 13, color: isMe ? UeColors.white : UeColors.textMain)),
                  ),
                );
              },
            ),
          ),

          // 하단 입력 바
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            decoration: const BoxDecoration(
              color: UeColors.white,
              border: Border(top: BorderSide(color: UeColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(hintText: '실시간 STOMP 메시지 입력...'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _send,
                  style: ElevatedButton.styleFrom(backgroundColor: UeColors.primary, foregroundColor: UeColors.white),
                  child: const Text('전송'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
