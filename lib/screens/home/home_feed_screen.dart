import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';
import '../detail/mentoring_detail_screen.dart';
import '../detail/sell_detail_screen.dart';

/// 03. 홈 피드 (전체 | 판매글 | 구해요 | 멘토링 + 유동 태그 칩 + OCR 검색)
class HomeFeedScreen extends StatefulWidget {
  final VoidCallback onJumpToWrite;
  const HomeFeedScreen({super.key, required this.onJumpToWrite});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  String _segment = 'ALL'; // ALL, SELL, BUY, MENTORING
  String _selectedTag = '#전체';
  final _searchCtrl = TextEditingController();

  List<PostItem> get _filteredPosts {
    final q = _searchCtrl.text.trim().toLowerCase();
    return UeAppStore.instance.posts.where((p) {
      if (_segment == 'SELL' && p.type != PostType.sell) return false;
      if (_segment == 'BUY' && p.type != PostType.buy) return false;
      if (_segment == 'MENTORING' && p.type != PostType.mentoring) return false;
      if (_selectedTag != '#전체' && !p.tags.contains(_selectedTag)) return false;
      if (q.isNotEmpty) {
        final matchTitle = p.title.toLowerCase().contains(q);
        final matchTag = p.tags.any((t) => t.toLowerCase().contains(q));
        if (!matchTitle && !matchTag) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = UeAppStore.instance;
    final items = _filteredPosts;

    return Column(
      children: [
        // 상단 헤더 + 검색바
        Container(
          color: UeColors.white,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: UeColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('UE', style: TextStyle(color: UeColors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                      ),
                      const SizedBox(width: 8),
                      Text(store.universityName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  ActionChip(
                    label: const Text('알림 1', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('🔔 #운영체제 새 판매글 매칭 알림 1건!')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '교재명, 태그(#자료구조), 모델명 검색...',
                  prefixIcon: const Icon(Icons.search, size: 20, color: UeColors.textMuted),
                  suffixIcon: TextButton(
                    onPressed: () {
                      setState(() {
                        _searchCtrl.text = '자료구조';
                        _selectedTag = '#자료구조';
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('📷 AI OCR: "자료구조" 교재를 인식해 통합 검색합니다.')),
                      );
                    },
                    child: const Text('OCR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UeColors.primary)),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 세그먼트 탭
        Container(
          decoration: const BoxDecoration(
            color: UeColors.white,
            border: Border(top: BorderSide(color: UeColors.border), bottom: BorderSide(color: UeColors.border)),
          ),
          child: Row(
            children: [
              _segTab('전체', 'ALL'),
              _segTab('판매글', 'SELL'),
              _segTab('구해요', 'BUY'),
              _segTab('멘토링', 'MENTORING'),
            ],
          ),
        ),

        // 유동 태그 칩
        SizedBox(
          height: 50,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: store.officialTags.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final tag = store.officialTags[idx];
              final active = _selectedTag == tag;
              return ChoiceChip(
                label: Text(tag, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? UeColors.white : UeColors.textSub)),
                selected: active,
                selectedColor: UeColors.textMain,
                backgroundColor: UeColors.white,
                side: BorderSide(color: active ? UeColors.textMain : UeColors.border),
                onSelected: (_) => setState(() => _selectedTag = tag),
              );
            },
          ),
        ),

        // 피드 목록
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('조건에 맞는 게시글이 없어요', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: widget.onJumpToWrite,
                        style: ElevatedButton.styleFrom(backgroundColor: UeColors.primary, foregroundColor: UeColors.white),
                        child: const Text("'구해요' 구매글 등록하기"),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) => _buildCard(items[idx]),
                ),
        ),
      ],
    );
  }

  Widget _segTab(String label, String value) {
    final active = _segment == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _segment = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: active ? UeColors.primary : Colors.transparent, width: 2.5)),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? UeColors.primary : UeColors.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(PostItem item) {
    final isMentoring = item.type == PostType.mentoring;
    final isBuy = item.type == PostType.buy;

    final badgeBg = isMentoring
        ? UeColors.accentLight
        : (isBuy ? UeColors.warningLight : (item.status == ProductStatus.reserved ? UeColors.warningLight : UeColors.successLight));
    final badgeColor = isMentoring
        ? UeColors.accent
        : (isBuy ? UeColors.warningText : (item.status == ProductStatus.reserved ? UeColors.warningText : UeColors.success));
    final badgeLabel = isMentoring
        ? '자격증명 첨부 · ★${item.rating}'
        : (isBuy ? '구해요' : (item.status == ProductStatus.reserved ? '예약됨' : '판매중'));

    final priceStr = isMentoring
        ? '1회 ${_won(item.price)}'
        : (isBuy ? '희망 ${_won(item.price)}' : _won(item.price));

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => isMentoring ? MentoringDetailScreen(post: item) : SellDetailScreen(post: item),
          ),
        );
        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: UeColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: UeColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                isMentoring ? '멘토' : (isBuy ? '구해' : '판매'),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: badgeColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      _pill(badgeLabel, badgeBg, badgeColor),
                      _pill(item.aiBadge, UeColors.primaryLight, UeColors.primaryDark),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(item.tags.join(' '), style: const TextStyle(fontSize: 11, color: UeColors.primary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(priceStr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                      Text(
                        isMentoring ? '후기 ${item.reviewCount}' : '찜 ${item.favoriteCount} · 댓글 ${item.comments.length}',
                        style: const TextStyle(fontSize: 11, color: UeColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg)),
    );
  }

  String _won(int price) {
    final s = price.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '${buf}원';
  }
}
