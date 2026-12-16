enum PostType { sell, buy, mentoring }

enum ProductStatus { onSale, reserved, sold }

class ProofAttachment {
  final String tag;
  final String title;
  final String detail;

  const ProofAttachment({
    required this.tag,
    required this.title,
    required this.detail,
  });
}

class ExternalPriceInfo {
  final int newMin;
  final int usedMin;
  final int ueAvg;
  final String source;

  const ExternalPriceInfo({
    required this.newMin,
    required this.usedMin,
    required this.ueAvg,
    required this.source,
  });
}

class CommentItem {
  final int id;
  final String author;
  final String content;
  final bool isSeller;
  final bool isOffer;
  final int? offerPrice;
  final String timeLabel;

  const CommentItem({
    required this.id,
    required this.author,
    required this.content,
    this.isSeller = false,
    this.isOffer = false,
    this.offerPrice,
    required this.timeLabel,
  });
}

class MentoringReviewItem {
  final String author;
  final int rating;
  final List<String> tags;
  final String content;

  const MentoringReviewItem({
    required this.author,
    required this.rating,
    required this.tags,
    required this.content,
  });
}

class PostItem {
  final int id;
  final PostType type;
  final ProductStatus status;
  final String title;
  final int price;
  final String sellerNickname;
  final int sellerCompletedCount;
  final List<String> tags;
  final String aiBadge;
  final String description;
  final ExternalPriceInfo? externalPrice;
  final List<ProofAttachment> proofAttachments;
  final double rating;
  final int reviewCount;
  final List<MentoringReviewItem> reviews;
  final List<CommentItem> comments;
  int favoriteCount;
  bool liked;

  PostItem({
    required this.id,
    required this.type,
    required this.status,
    required this.title,
    required this.price,
    required this.sellerNickname,
    required this.sellerCompletedCount,
    required this.tags,
    required this.aiBadge,
    required this.description,
    this.externalPrice,
    this.proofAttachments = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.reviews = const [],
    List<CommentItem>? comments,
    this.favoriteCount = 0,
    this.liked = false,
  }) : comments = comments ?? [];
}

class ChatMessage {
  final String from; // 'me', 'other', 'sys'
  final String text;

  const ChatMessage({required this.from, required this.text});
}

class ChatRoomItem {
  final int id;
  final String partnerNickname;
  final String productTitle;
  final bool isMentoring;
  final int agreedPrice;
  int step; // 0: 판매중/모집중, 1: 예약요청/매칭요청, 2: 예약됨/진행중, 3: 완료
  final List<ChatMessage> messages;

  ChatRoomItem({
    required this.id,
    required this.partnerNickname,
    required this.productTitle,
    required this.isMentoring,
    required this.agreedPrice,
    required this.step,
    required this.messages,
  });
}

/// 앱 전역 샘플 & 상태 스토어 (백엔드 오프라인 시에도 UI 시연 가능 + API 연동 지원)
class UeAppStore {
  static final UeAppStore instance = UeAppStore._();
  UeAppStore._();

  String loginId = 'tuk2026';
  String nickname = '김승현';
  String universityName = '한국공학대학교';
  String status = 'UNVERIFIED'; // UNVERIFIED, ACTIVE
  int mySellCompleted = 5;
  int myBuyCompleted = 3;
  int myMentoringCompleted = 12;

  final List<String> officialTags = [
    '#전체',
    '#자료구조',
    '#컴퓨터공학부',
    '#전공교재',
    '#공학용계산기',
    '#자소서첨삭',
    '#자취가전',
  ];

  final List<String> interestTags = ['#운영체제', '#공학용계산기', '#자소서첨삭'];

  final List<PostItem> posts = [
    PostItem(
      id: 1,
      type: PostType.sell,
      status: ProductStatus.onSale,
      title: 'C언어로 쉽게 풀어쓴 자료구조 (개정3판)',
      price: 18000,
      sellerNickname: '공학관커피',
      sellerCompletedCount: 7,
      tags: ['#자료구조', '#컴퓨터공학부', '#전공교재'],
      aiBadge: '교내 평균보다 14% 저렴 · 필기 적음(8%)',
      description: '작년 2학기에 사용한 교재입니다. 앞부분 2장만 연필 밑줄 조금 있고 나머지는 새 책 수준입니다. 공학관 1층 직거래 선호합니다.',
      externalPrice: const ExternalPriceInfo(
        newMin: 29000,
        usedMin: 21500,
        ueAvg: 21000,
        source: '알라딘 Open API',
      ),
      favoriteCount: 6,
      comments: [
        const CommentItem(
          id: 101,
          author: '새내기26',
          content: '혹시 16,000원에 내일 오후 2시 공학관 직거래 가능할까요?',
          isOffer: true,
          offerPrice: 16000,
          timeLabel: '10분 전',
        ),
        const CommentItem(
          id: 102,
          author: '공학관커피',
          isSeller: true,
          content: '17,000원까지는 맞춰드릴 수 있습니다!',
          timeLabel: '5분 전',
        ),
      ],
    ),
    PostItem(
      id: 2,
      type: PostType.buy,
      status: ProductStatus.onSale,
      title: '[구해요] 자료구조 교재 3판 급구합니다!',
      price: 20000,
      sellerNickname: '알고리즘초보',
      sellerCompletedCount: 2,
      tags: ['#자료구조', '#컴퓨터공학부', '#전공교재'],
      aiBadge: '일치 판매글 1건 자동 매칭됨',
      description: '이번 주 금요일 수업 전까지 구합니다. 필기 조금 있어도 괜찮으니 댓글로 상태와 희망가 남겨주세요!',
      favoriteCount: 2,
      comments: [
        const CommentItem(
          id: 201,
          author: '졸업예정자',
          content: '필기 거의 없는 3판 있는데 17,000원에 오늘 도서관 앞 가능해요!',
          isOffer: true,
          offerPrice: 17000,
          timeLabel: '15분 전',
        ),
      ],
    ),
    PostItem(
      id: 3,
      type: PostType.mentoring,
      status: ProductStatus.onSale,
      title: '자료구조/알고리즘 1:1 코딩·과제 개념 멘토링',
      price: 15000,
      sellerNickname: '백준플래선배',
      sellerCompletedCount: 12,
      tags: ['#자료구조', '#컴퓨터공학부', '#멘토링'],
      aiBadge: '자격증명 2건 첨부 · 멘토링 12회 완료',
      description: '포인터, 트리, 그래프 개념이 헷갈리는 후배분들 1시간 집중 코칭해 드립니다. (대리 코딩/과제 대행은 절대 불가합니다)',
      proofAttachments: const [
        ProofAttachment(
          tag: '성적표',
          title: '자료구조 성적표 캡처',
          detail: '2025-2학기 자료구조 A+ (4.5) · 학번/이름 마스킹됨',
        ),
        ProofAttachment(
          tag: 'BOJ',
          title: '백준(BOJ) 티어 인증샷',
          detail: 'solved.ac Platinum IV · 480문제 해결',
        ),
      ],
      rating: 4.9,
      reviewCount: 12,
      favoriteCount: 14,
      reviews: const [
        MentoringReviewItem(
          author: '컴공25',
          rating: 5,
          tags: ['#설명이_명확해요', '#시간약속_잘지켜요'],
          content: '포인터랑 연결리스트 한 번에 이해됐어요! 중간고사 A 받았습니다.',
        ),
        MentoringReviewItem(
          author: '소웨24',
          rating: 5,
          tags: ['#친절해요', '#실무에_도움돼요'],
          content: '디버깅하는 습관까지 잡아주셔서 너무 유익했습니다.',
        ),
      ],
    ),
    PostItem(
      id: 4,
      type: PostType.sell,
      status: ProductStatus.reserved,
      title: '카시오 공학용 계산기 fx-570EX 미개봉',
      price: 25000,
      sellerNickname: '기계장인',
      sellerCompletedCount: 4,
      tags: ['#공학용계산기', '#컴퓨터공학부'],
      aiBadge: '신품 최저가 대비 24% 절약',
      description: '시험용으로 예비 구매해둔 미개봉 새 제품입니다. 전자/기계/컴공 모든 과목 사용 가능합니다.',
      externalPrice: const ExternalPriceInfo(
        newMin: 33000,
        usedMin: 27000,
        ueAvg: 26000,
        source: '네이버 쇼핑 API',
      ),
      favoriteCount: 11,
      liked: true,
    ),
  ];

  final List<ChatRoomItem> chats = [
    ChatRoomItem(
      id: 1,
      partnerNickname: '공학관커피',
      productTitle: '운영체제 (공룡책 10판)',
      isMentoring: false,
      agreedPrice: 19000,
      step: 2,
      messages: [
        const ChatMessage(
          from: 'sys',
          text: '19,000원 가격 제안 수락 · STOMP 채팅방이 개설되었습니다.',
        ),
        const ChatMessage(
          from: 'other',
          text: '안녕하세요! 내일 오후 3시에 E동 1층 앞에서 뵐 수 있을까요?',
        ),
        const ChatMessage(
          from: 'me',
          text: '네 좋습니다! 예약 확정 수락 완료했습니다 :)',
        ),
      ],
    ),
    ChatRoomItem(
      id: 2,
      partnerNickname: '백준플래선배',
      productTitle: '자료구조 1:1 개념 멘토링',
      isMentoring: true,
      agreedPrice: 15000,
      step: 2,
      messages: [
        const ChatMessage(
          from: 'sys',
          text: '멘토링 매칭이 확정(진행중)되었습니다.',
        ),
        const ChatMessage(
          from: 'other',
          text: '수요일 18시 중앙도서관 2층 스터디룸에서 뵙겠습니다!',
        ),
      ],
    ),
  ];
}
