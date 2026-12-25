import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../constants/bechar_data.dart';
import '../models/property.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../screens/property_detail_screen.dart';
import '../themes/app_colors.dart';

/// Displays a summary card for a Bechar property listing.
/// Highlights promoted (sponsored) listings, F-notation room count,
/// area in square meters, and monthly price in Algerian Dinars.
class PropertyCard extends StatelessWidget {
  final Property property;

  const PropertyCard({
    super.key,
    required this.property,
  });

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final isVerified = context.watch<AuthProvider>().isOwnerVerified(property.ownerId);
    final lang = locale.langCode;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PropertyDetailScreen(property: property),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: property.isPromotionActive
                ? AppColors.softGold
                : AppColors.borderLight,
            width: property.isPromotionActive ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageSection(context, locale),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  property.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.navy,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: Color(0xFF1D9BF0),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.softGold.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            BecharData.translateType(property.type, lang),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.goldDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${locale.tr('daira_prefix')} ${BecharData.translateDaira(property.daira, lang)} - ${property.neighborhood}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: AppColors.borderLight),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              BecharData.formatMonthlyPrice(property.price, lang: lang),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (BecharData.isResidentialType(property.type)) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.beigeLight,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: AppColors.borderLight),
                                ),
                                child: Text(
                                  property.roomNotation,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            if (property.area > 0) ...[
                              const Icon(Icons.square_foot_outlined, size: 14, color: AppColors.navyLight),
                              const SizedBox(width: 2),
                              Text(
                                '${property.area.toInt()} ${locale.tr('sqm_short')}',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, LocaleProvider locale) {
    final firstImage = property.images.isNotEmpty ? property.images.first : '';
    final lang = locale.langCode;

    return Stack(
      children: [
        SizedBox(
          height: 165,
          width: double.infinity,
          child: _renderImage(firstImage, locale),
        ),
        // Daira badge
        Positioned(
          top: 10,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.navy.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.place_outlined, size: 12, color: AppColors.softGold),
                const SizedBox(width: 4),
                Text(
                  '${BecharData.translateDaira('بشار', lang)} - ${BecharData.translateDaira(property.daira, lang)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Sponsored badge for promoted listings
        if (property.isPromotionActive)
          Positioned(
            bottom: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.softGold,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.campaign_outlined, size: 13, color: AppColors.navyDark),
                  const SizedBox(width: 4),
                  Text(
                    locale.tr('promoted_badge'),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navyDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Favorite button
        Positioned(
          top: 8,
          left: 8,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                context.read<PropertyProvider>().toggleFavorite(property.id);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  property.isFavorite ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: property.isFavorite ? AppColors.errorRed : AppColors.navy,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderImage(String path, LocaleProvider locale) {
    if (path.isEmpty) return _buildPlaceholder(locale);
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(locale),
      );
    }
    if (path.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: path,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: AppColors.beigeLight,
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.softGold),
          ),
        ),
        errorWidget: (_, __, ___) => _buildPlaceholder(locale),
      );
    }
    if (!kIsWeb && File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(locale),
      );
    }
    return _buildPlaceholder(locale);
  }

  Widget _buildPlaceholder(LocaleProvider locale) {
    return Container(
      color: AppColors.beigeLight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.home_work_outlined, size: 38, color: AppColors.softGold),
            const SizedBox(height: 4),
            Text(
              locale.tr('no_image'),
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
