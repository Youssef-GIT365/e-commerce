import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:equatable/equatable.dart';

class ConciergeMessage extends Equatable {
  final bool isUser;
  final String text;
  final List<ProductModel> recommendations;

  const ConciergeMessage({
    required this.isUser,
    required this.text,
    this.recommendations = const [],
  });

  @override
  List<Object?> get props => [isUser, text, recommendations];
}

class ConciergeState extends Equatable {
  final bool isThinking;
  final List<ConciergeMessage> messages;

  const ConciergeState({
    this.isThinking = false,
    this.messages = const [],
  });

  ConciergeState copyWith({
    bool? isThinking,
    List<ConciergeMessage>? messages,
  }) {
    return ConciergeState(
      isThinking: isThinking ?? this.isThinking,
      messages: messages ?? this.messages,
    );
  }

  @override
  List<Object?> get props => [isThinking, messages];
}

class ConciergeCubit extends Cubit<ConciergeState> {
  final CatalogRepository _catalogRepository;

  ConciergeCubit(this._catalogRepository) : super(const ConciergeState());

  Future<void> ask(String rawQuery, {bool isArabic = false}) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return;

    final updated = List<ConciergeMessage>.from(state.messages)
      ..add(ConciergeMessage(isUser: true, text: query));
    emit(state.copyWith(isThinking: true, messages: updated));

    final maxBudget = _extractBudget(query);
    final lower = query.toLowerCase();
    final wantsTopRated = lower.contains('top') ||
        lower.contains('best') ||
        lower.contains('rating') ||
        query.contains('تقييم') ||
        query.contains('أفضل');

    final result = await _catalogRepository.getProducts(
      page: 1,
      limit: 30,
      filter: CatalogFilter(
        maxPrice: maxBudget,
        sort: wantsTopRated ? '-ratingsAverage' : '-sold',
      ),
    );
    if (isClosed) return;

    List<ProductModel> picks = const [];
    if (result is SuccessRequest<PaginatedProducts>) {
      final all = result.data.items;
      final keywords = _extractKeywords(query);
      if (keywords.isNotEmpty) {
        final matched = all.where((p) {
          final haystack =
              '${p.title} ${p.description} ${p.brand?.name ?? ''} ${p.category?.name ?? ''}'
                  .toLowerCase();
          return keywords.any(haystack.contains);
        }).toList();
        picks = (matched.isNotEmpty ? matched : all).take(4).toList();
      } else {
        picks = all.take(4).toList();
      }
    }

    final replyText = _buildReply(
      picks: picks,
      maxBudget: maxBudget,
      isArabic: isArabic,
    );

    final withReply = List<ConciergeMessage>.from(state.messages)
      ..add(ConciergeMessage(
        isUser: false,
        text: replyText,
        recommendations: picks,
      ));
    emit(state.copyWith(isThinking: false, messages: withReply));
  }

  double? _extractBudget(String query) {
    final cleaned = query.replaceAll(',', '');
    final match = RegExp(r'(\d{2,6})').firstMatch(cleaned);
    if (match == null) return null;
    return double.tryParse(match.group(1)!);
  }

  List<String> _extractKeywords(String query) {
    const stopWords = {
      'under', 'below', 'gift', 'for', 'best', 'top', 'rated', 'products',
      'deals', 'egp', 'find', 'me', 'a', 'the', 'show', 'want', 'buy',
      'تحت', 'أقل', 'من', 'هدية', 'أفضل', 'عروض', 'ج.م', 'جنيه', 'عاوز',
    };
    return query
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && !stopWords.contains(w) && int.tryParse(w) == null)
        .toList();
  }

  String _buildReply({
    required List<ProductModel> picks,
    required double? maxBudget,
    required bool isArabic,
  }) {
    if (picks.isEmpty) {
      return isArabic
          ? 'لم أجد منتجات مطابقة تماماً الآن — جرّب ميزانية أعلى أو كلمات بحث أخرى.'
          : 'I could not find exact matches right now — try a wider budget or different keywords.';
    }
    if (maxBudget != null) {
      return isArabic
          ? 'اخترت لك أفضل ${picks.length} منتجات ضمن ميزانية ${maxBudget.toStringAsFixed(0)} ج.م:'
          : 'Here are the top ${picks.length} curated picks under EGP ${maxBudget.toStringAsFixed(0)}:';
    }
    return isArabic
        ? 'إليك أفضل ${picks.length} ترشيحات من كتالوج فيلورا بناءً على التقييم والمبيعات:'
        : 'Here are the top ${picks.length} curated recommendations from Velora based on ratings & popularity:';
  }
}
