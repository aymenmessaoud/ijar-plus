import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/bechar_data.dart';
import '../models/property.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../services/ai_assistant_service.dart';
import '../themes/app_colors.dart';
import '../widgets/language_toggle_button.dart';
import 'property_detail_screen.dart';

class _AiChatTurn {
  final bool isUser;
  final String text;
  final List<Property> properties;

  const _AiChatTurn({
    required this.isUser,
    required this.text,
    this.properties = const [],
  });
}

/// Interactive AI assistant screen connected directly to the live Bechar database.
/// Answers user queries about price ranges, areas, F-notation rooms, and dairas,
/// and provides market price analysis based on stored listings.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_AiChatTurn> _turns = [];

  @override
  void initState() {
    super.initState();
    _turns.add(
      const _AiChatTurn(
        isUser: false,
        text:
            'مرحباً بك في المساعد الذكي لمنصة IJAR+ في ولاية بشار.\nيمكنك سؤالي عن الشقق أو المنازل حسب السعر الشهري (بالدينار)، المساحة، صيغة الغرف (مثل F3)، أو طلب تحليل متوسط الأسعار في قاعدة البيانات.',
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendPrompt(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final propProvider = context.read<PropertyProvider>();
    final lang = context.read<LocaleProvider>().langCode;

    final reply = AiAssistantService.processQuery(
      clean,
      propProvider.properties,
      lang: lang,
    );

    setState(() {
      _turns.add(_AiChatTurn(isUser: true, text: clean));
      _turns.add(
        _AiChatTurn(
          isUser: false,
          text: reply.text,
          properties: reply.suggestedProperties,
        ),
      );
    });

    _inputController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final lang = locale.langCode;

    final quickPrompts = [
      'تحليل الأسعار في بشار',
      'شقة F3 في بشار',
      'فيلا مساحة فوق 100 متر',
      'سكن في تاغيت',
      'أقل من 40000 دج',
    ];

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(locale.tr('ai_assistant')),
        actions: const [LanguageToggleButton()],
      ),
      body: Column(
        children: [
          // Quick suggestion chips
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: AppColors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: quickPrompts.map((prompt) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ActionChip(
                      label: Text(prompt, style: const TextStyle(fontSize: 11)),
                      backgroundColor: AppColors.beigeLight,
                      side: const BorderSide(color: AppColors.borderLight),
                      onPressed: () => _sendPrompt(prompt),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1),

          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: _turns.length,
              itemBuilder: (context, index) {
                final turn = _turns[index];
                return Align(
                  alignment: turn.isUser
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.85,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: turn.isUser ? AppColors.navy : AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: turn.isUser ? null : Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (index == 0 && !turn.isUser)
                          Text(
                            locale.tr('ai_welcome'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          )
                        else
                          Text(
                            turn.text,
                            style: TextStyle(
                              color: turn.isUser ? AppColors.white : AppColors.textPrimary,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        if (turn.properties.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ...turn.properties.map((p) => _buildSuggestedPropertyTile(p, lang)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Input Bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: _sendPrompt,
                      decoration: InputDecoration(
                        hintText: locale.tr('ai_input_hint'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.navy),
                    icon: const Icon(Icons.send_rounded, color: AppColors.softGold),
                    onPressed: () => _sendPrompt(_inputController.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedPropertyTile(Property p, String lang) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PropertyDetailScreen(property: p)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.beigeLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            const Icon(Icons.home_work_outlined, color: AppColors.navy, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.navy),
                  ),
                  Text(
                    'دائرة ${p.daira} - ${p.neighborhood} | ${p.roomNotation}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  Text(
                    BecharData.formatMonthlyPrice(p.price, lang: lang),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.goldDark),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left, color: AppColors.navy, size: 18),
          ],
        ),
      ),
    );
  }
}
