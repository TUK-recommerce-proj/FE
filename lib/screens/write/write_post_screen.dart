import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ue_models.dart';

/// 06. 등록 화면 (판매글 AI OCR 자동분석 / 구해요 / 멘토링 자체 자격증명 첨부)
class WritePostScreen extends StatefulWidget {
  final VoidCallback onSubmitted;
  const WritePostScreen({super.key, required this.onSubmitted});

  @override
  State<WritePostScreen> createState() => _WritePostScreenState();
}

class _WritePostScreenState extends State<WritePostScreen> {
  PostType _type = PostType.sell;
  final _titleCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _aiAnalyzed = false;
  final List<ProofAttachment> _proofs = [];

  void _simulateAiOcr() {
    setState(() {
      _aiAnalyzed = true;
      _titleCtrl.text = '운영체제 (Operating System Concepts 10판)';
      _tagsCtrl.text = '#자료구조 #컴퓨터공학부 #전공교재';
      _priceCtrl.text = '19000';
      _descCtrl.text = '[AI 분석 초안] ISBN 979-11-5664-478-1 인식 완료. 내부 필기 비율 10% 미만으로 양호합니다.';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✨ AI Vision이 제목·태그·외부 시세를 자동으로 채웠습니다!')),
    );
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('제목을 입력해 주세요.')));
      return;
    }
    if (title.contains('대리과제') || desc.contains('대리과제') || title.contains('대리시험')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🚫 학칙 위반(대리과제/시험) 게시글은 등록할 수 없습니다.')),
      );
      return;
    }

    final rawTags = _tagsCtrl.text.trim();
    final tags = rawTags.isEmpty
        ? ['#컴퓨터공학부']
        : rawTags.split(RegExp(r'[\s,]+')).map((e) => e.startsWith('#') ? e : '#$e').toList();

    UeAppStore.instance.posts.insert(
      0,
      PostItem(
        id: DateTime.now().millisecondsSinceEpoch,
        type: _type,
        status: ProductStatus.onSale,
        title: title,
        price: int.tryParse(_priceCtrl.text.trim()) ?? 15000,
        sellerNickname: '${UeAppStore.instance.nickname}(나)',
        sellerCompletedCount: _type == PostType.mentoring
            ? UeAppStore.instance.myMentoringCompleted
            : UeAppStore.instance.mySellCompleted,
        tags: tags,
        aiBadge: _type == PostType.sell
            ? 'AI OCR 자동 등록'
            : (_type == PostType.buy ? '신규 매물 자동 알림 대기' : '자격증명 ${_proofs.length}건 첨부'),
        description: desc.isEmpty ? '교내 직거래 희망합니다.' : desc,
        externalPrice: _type == PostType.sell
            ? const ExternalPriceInfo(newMin: 38000, usedMin: 24500, ueAvg: 20000, source: '알라딘 Open API')
            : null,
        proofAttachments: List.of(_proofs),
        rating: 5.0,
      ),
    );

    _titleCtrl.clear();
    _tagsCtrl.clear();
    _priceCtrl.clear();
    _descCtrl.clear();
    _proofs.clear();
    _aiAnalyzed = false;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🎉 게시글이 등록되었습니다! (일치 구매글/관심 태그 알림 발송)')),
    );
    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('새 게시글 등록')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<PostType>(
            segments: const [
              ButtonSegment(value: PostType.sell, label: Text('판매글')),
              ButtonSegment(value: PostType.buy, label: Text('구해요')),
              ButtonSegment(value: PostType.mentoring, label: Text('멘토링')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 14),

          if (_type == PostType.sell) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: UeColors.primary, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('UE Campus AI Vision / OCR', style: TextStyle(color: UeColors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text('전공책 표지·기기 사진을 찍으면 ISBN과 모델명을 인식해 태그와 외부 시세를 자동으로 채워줍니다.',
                      style: TextStyle(color: UeColors.primaryLight, fontSize: 11)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _simulateAiOcr,
                      style: ElevatedButton.styleFrom(backgroundColor: UeColors.white, foregroundColor: UeColors.primaryDark),
                      child: const Text('📷 전공책 사진 촬영 / AI 자동 분석', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
            if (_aiAnalyzed) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: UeColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: UeColors.primaryBorder),
                ),
                child: const Text(
                  '✅ AI 인식 완료: 정가 38,000원 | 알라딘 중고 24,500원 | 교내 평균 20,000원',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UeColors.primaryDark),
                ),
              ),
            ],
          ],

          if (_type == PostType.mentoring) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: UeColors.accent, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📎 자격 증명 자료 자체 첨부 (권장)', style: TextStyle(color: UeColors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text('별도 심사 없이 학점(성적표), 백준 티어, 합격 화면을 직접 첨부해 멘티를 안심시키세요.',
                      style: TextStyle(color: UeColors.accentLight, fontSize: 11)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => _proofs.add(
                                const ProofAttachment(tag: '성적표', title: '전공 성적표 캡처', detail: '해당 과목 A+ (개인정보 마스킹)'),
                              )),
                          style: ElevatedButton.styleFrom(backgroundColor: UeColors.white, foregroundColor: UeColors.accentDark),
                          child: const Text('학점(A+) 첨부', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => _proofs.add(
                                const ProofAttachment(tag: 'BOJ', title: '백준(BOJ) 티어 인증샷', detail: 'Platinum IV · 480문제 해결'),
                              )),
                          style: ElevatedButton.styleFrom(backgroundColor: UeColors.white, foregroundColor: UeColors.accentDark),
                          child: const Text('백준 티어 첨부', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_proofs.isNotEmpty) ...[
              const SizedBox(height: 8),
              ..._proofs.asMap().entries.map((e) => ListTile(
                    dense: true,
                    tileColor: UeColors.accentLight,
                    title: Text('${e.value.title} (${e.value.detail})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => setState(() => _proofs.removeAt(e.key)),
                    ),
                  )),
            ],
          ],

          const SizedBox(height: 14),
          TextField(controller: _titleCtrl, decoration: InputDecoration(labelText: _type == PostType.buy ? '찾는 물건 제목' : (_type == PostType.mentoring ? '멘토링 주제' : '상품명'))),
          const SizedBox(height: 12),
          TextField(controller: _tagsCtrl, decoration: const InputDecoration(labelText: '태그 (동의어 자동 정규화 · 예: #자료구조 #컴공)')),
          const SizedBox(height: 12),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: _type == PostType.buy ? '희망 구매가 (원)' : (_type == PostType.mentoring ? '1회 멘토링 비용 (원)' : '판매 가격 (원)')),
          ),
          const SizedBox(height: 12),
          TextField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: '상세 설명 (학칙 위반·금지품목 필터링)')),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: UeColors.primary,
              foregroundColor: UeColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('등록 완료하기', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
