import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/bechar_data.dart';
import '../models/booking.dart';
import '../models/message.dart';
import '../models/property.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../services/ai_assistant_service.dart';
import '../themes/app_colors.dart';
import 'add_property_screen.dart';

/// Detailed property view with up to 6-image gallery, Google Maps link launch,
/// AI price evaluation against the live Bechar database, booking submission,
/// direct owner messaging, and owner/admin moderation controls.
class PropertyDetailScreen extends StatefulWidget {
  final Property property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  int _selectedImageIndex = 0;
  bool _showTranslated = false;
  String? _translatedLang;

  Future<void> _openGoogleMaps(Property property) async {
    final fallbackUrl =
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent("${property.neighborhood} ${property.daira} Bechar Algeria")}';
    final url = property.locationUrl.startsWith('http') ? property.locationUrl : fallbackUrl;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح خرائط غوغل')),
      );
    }
  }

  Future<void> _callOwner(Property property) async {
    final phone = property.phone.replaceAll(' ', '');
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رقم الهاتف غير متوفر لهذا الإعلان')),
      );
      return;
    }
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('رقم الهاتف: ${property.phone}')),
      );
    }
  }

  void _showBookingDialog(Property property) {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    int months = 1;
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('طلب حجز عقار'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(property.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('مدة الكراء (بالأشهر):'),
                  DropdownButton<int>(
                    value: months,
                    items: [1, 3, 6, 12]
                        .map((m) => DropdownMenuItem(value: m, child: Text('$m شهر')))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => months = val);
                    },
                  ),
                ],
              ),
              if (property.price > 0)
                Text(
                  'الإجمالي التقديري: ${(property.price * months).toInt()} دج',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy),
                ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات للمالك (اختياري)',
                  isDense: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                final booking = Booking(
                  id: 0,
                  propertyId: property.id,
                  propertyTitle: property.title,
                  tenantId: user.id,
                  tenantName: user.name,
                  ownerId: property.ownerId,
                  startDate: DateTime.now().add(const Duration(days: 1)),
                  months: months,
                  totalPrice: property.price * months,
                  notes: notesCtrl.text.trim(),
                  status: 'pending',
                  createdAt: DateTime.now(),
                );
                await context.read<PropertyProvider>().createBooking(booking);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إرسال طلب الحجز بنجاح'),
                      backgroundColor: AppColors.successGreen,
                    ),
                  );
                }
              },
              child: const Text('تأكيد الطلب'),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessageDialog(Property property) {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final msgCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مراسلة صاحب العقار'),
        content: TextField(
          controller: msgCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتب رسالتك أو استفسارك عن المعاينة والسعر...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final content = msgCtrl.text.trim();
              if (content.isEmpty) return;
              final receiverId = int.tryParse(property.ownerId) ?? 2;
              final msg = ChatMessage(
                id: 0,
                propertyId: property.id,
                propertyTitle: property.title,
                senderId: user.id,
                senderName: user.name,
                receiverId: receiverId,
                receiverName: 'صاحب العقار',
                content: content,
                createdAt: DateTime.now(),
              );
              await context.read<PropertyProvider>().sendMessage(msg);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم إرسال الرسالة بنجاح'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              }
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final propertyProvider = context.watch<PropertyProvider>();
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();
    final lang = locale.langCode;

    final property = propertyProvider.properties.firstWhere(
      (p) => p.id == widget.property.id,
      orElse: () => widget.property,
    );

    final currentUser = auth.currentUser;
    final isOwnerVerified = auth.isOwnerVerified(property.ownerId);
    final isAdmin = currentUser?.isAdmin ?? false;
    final isOwner = currentUser != null &&
        currentUser.isOwner &&
        property.ownerId == currentUser.id.toString();
    final canManage = isAdmin || isOwner;

    final priceAnalysis = AiAssistantService.analyzePropertyPrice(
      property,
      propertyProvider.properties,
    );

    final activeTranslationLang = _translatedLang ?? lang;
    final translatedPost = _showTranslated
        ? AiAssistantService.translateListing(property, activeTranslationLang)
        : null;
    final displayTitle = translatedPost?.title ?? property.title;
    final displayDescription = translatedPost?.description ??
        (property.description.isNotEmpty ? property.description : 'لا يوجد وصف إضافي.');

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(
          property.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          IconButton(
            icon: Icon(
              property.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: property.isFavorite ? AppColors.errorRed : AppColors.white,
            ),
            onPressed: () => propertyProvider.toggleFavorite(property.id),
          ),
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'تعديل الإعلان',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddPropertyScreen(existingProperty: property),
                  ),
                );
              },
            ),
          if (canManage)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'حذف الإعلان',
              onPressed: () async {
                await propertyProvider.deleteProperty(property.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                  icon: const Icon(Icons.calendar_month_outlined, size: 18, color: AppColors.softGold),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(locale.tr('request_booking'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  onPressed: () => _showBookingDialog(property),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.navy, width: 1.4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppColors.navy),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(locale.tr('message_owner'), style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold)),
                  ),
                  onPressed: () => _showMessageDialog(property),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.softGold, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _callOwner(property),
                  child: const Icon(Icons.phone_outlined, color: AppColors.navy, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageGallery(property),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            if (isOwnerVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified,
                                size: 20,
                                color: Color(0xFF1D9BF0),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          BecharData.translateType(property.type, lang),
                          style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.softGold, size: 18),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${BecharData.translateDaira('بشار', lang)} - ${locale.tr('daira_prefix')} ${BecharData.translateDaira(property.daira, lang)}، ${property.neighborhood}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Open exact location on Google Maps + Post translation button (like X/Twitter)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _openGoogleMaps(property),
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: Text(locale.tr('open_maps')),
                      ),
                      if (_showTranslated)
                        OutlinedButton.icon(
                          onPressed: () => setState(() => _showTranslated = false),
                          icon: const Icon(Icons.g_translate_rounded, size: 18),
                          label: Text(locale.tr('show_original')),
                        )
                      else
                        PopupMenuButton<String>(
                          onSelected: (targetLang) {
                            setState(() {
                              _translatedLang = targetLang;
                              _showTranslated = true;
                            });
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'fr', child: Text('Traduire en Francais')),
                            PopupMenuItem(value: 'en', child: Text('Translate to English')),
                            PopupMenuItem(value: 'ar', child: Text('ترجمة إلى العربية')),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.navy.withValues(alpha: 0.45)),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.g_translate_rounded, size: 18, color: AppColors.navy),
                                const SizedBox(width: 8),
                                Text(
                                  locale.tr('translate_post'),
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Monthly DZD Price Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(locale.tr('monthly_rent'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              const SizedBox(height: 2),
                              Text(locale.tr('bechar_dzd'), style: const TextStyle(color: AppColors.goldDark, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              BecharData.formatMonthlyPrice(property.price, lang: lang),
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.navy),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // AI Price Analysis Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.softGold),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.analytics_outlined, size: 18, color: AppColors.navy),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                locale.tr('smart_price_analysis'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.navy),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          priceAnalysis.getSummary(lang),
                          style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Property Specs
                  Text(locale.tr('specs_title'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navy)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.meeting_room_outlined,
                          title: locale.tr('rooms_notation_label'),
                          value: property.roomNotation,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.chair_outlined,
                          title: locale.tr('furnished_label'),
                          value: BecharData.translateFurnished(property.furnished, lang),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.build_outlined,
                          title: locale.tr('condition_label'),
                          value: BecharData.translateCondition(property.condition, lang),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSpecCard(
                          icon: Icons.square_foot_rounded,
                          title: locale.tr('area_label'),
                          value: property.area > 0 ? '${property.area.toInt()} ${locale.tr('sqm_short')}' : locale.tr('area_unspecified'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Description
                  Text(locale.tr('detailed_desc'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navy)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Text(
                      displayDescription,
                      style: const TextStyle(height: 1.6, color: AppColors.textPrimary, fontSize: 13),
                    ),
                  ),

                  if (property.phone.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.warmBeige,
                            child: Icon(Icons.phone_in_talk_outlined, color: AppColors.navy),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('رقم هاتف المعلن', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                Text(property.phone, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.navy)),
                              ],
                            ),
                          ),
                          if (canManage)
                            TextButton(
                              onPressed: () {
                                propertyProvider.setPromotionStatus(
                                  property.id,
                                  promote: !property.isPromotionActive,
                                );
                              },
                              child: Text(property.isPromotionActive ? 'إيقاف الترويج' : 'ترويج الإعلان'),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery(Property property) {
    final images = property.images;
    if (images.isEmpty) {
      return Container(
        height: 210,
        width: double.infinity,
        color: AppColors.warmBeige,
        child: const Center(
          child: Icon(Icons.home_work_outlined, size: 56, color: AppColors.navyLight),
        ),
      );
    }

    final safeIndex = _selectedImageIndex < images.length ? _selectedImageIndex : 0;
    final currentImg = images[safeIndex];

    return Column(
      children: [
        SizedBox(
          height: 240,
          width: double.infinity,
          child: _renderSingleImage(currentImg),
        ),
        if (images.length > 1)
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: AppColors.white,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final isSelected = i == safeIndex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedImageIndex = i),
                  child: Container(
                    width: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.softGold : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: _renderSingleImage(images[i]),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _renderSingleImage(String img) {
    if (img.startsWith('assets/')) {
      return Image.asset(
        img,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: AppColors.beigeLight,
          child: const Icon(Icons.broken_image, size: 40, color: AppColors.grayMedium),
        ),
      );
    }
    if (img.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: img,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(color: AppColors.beigeLight),
        errorWidget: (_, __, ___) => Container(
          color: AppColors.beigeLight,
          child: const Icon(Icons.broken_image, size: 40, color: AppColors.grayMedium),
        ),
      );
    }
    if (!kIsWeb && File(img).existsSync()) {
      return Image.file(File(img), fit: BoxFit.cover);
    }
    return Container(
      color: AppColors.warmBeige,
      child: const Icon(Icons.image, size: 40, color: AppColors.navy),
    );
  }

  Widget _buildSpecCard({required IconData icon, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.navy, size: 22),
          const SizedBox(height: 6),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.navy)),
        ],
      ),
    );
  }
}
