import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/bechar_data.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../themes/app_colors.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/property_card.dart';
import 'add_property_screen.dart';

/// Main landing feed displaying Bechar rental listings with pull-to-refresh,
/// daira/type quick filters, promoted ad priority, and owner-only post button.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final propertyProvider = context.watch<PropertyProvider>();
    final authProvider = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();
    final properties = propertyProvider.filteredProperties;
    final user = authProvider.currentUser;
    final userName = user?.name ?? 'مستخدم';
    final canPost = user?.canCreateListing ?? false;

    final dairas = ['الكل', ...BecharData.dairas];
    final types = ['الكل', ...BecharData.propertyTypes];

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 24,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                locale.tr('app_title'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: locale.tr('refresh'),
            onPressed: () => propertyProvider.refreshAll(
              userId: user?.id,
              isAdmin: user?.isAdmin ?? false,
            ),
          ),
        ],
      ),
      floatingActionButton: canPost
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.navy,
              foregroundColor: AppColors.white,
              icon: const Icon(Icons.add_home_rounded, color: AppColors.softGold),
              label: Text(
                locale.tr('add_property'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
                );
              },
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () => propertyProvider.refreshAll(
          userId: user?.id,
          isAdmin: user?.isAdmin ?? false,
        ),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header & Quick Search
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(22),
                    bottomRight: Radius.circular(22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${locale.tr('welcome')} $userName',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      locale.tr('home_subtitle'),
                      style: const TextStyle(
                        color: AppColors.warmBeige,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: (val) => propertyProvider.setSearchQuery(val),
                      decoration: InputDecoration(
                        hintText: locale.tr('search_hint'),
                        prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                        suffixIcon: propertyProvider.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () => propertyProvider.setSearchQuery(''),
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Daira Chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 14, right: 16, left: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.tr('bechar_dairas'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: dairas.map((daira) {
                          final isSelected = propertyProvider.selectedDaira == daira;
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: FilterChip(
                              label: Text(BecharData.translateDaira(daira, locale.langCode)),
                              selected: isSelected,
                              selectedColor: AppColors.softGold.withValues(alpha: 0.25),
                              checkmarkColor: AppColors.navy,
                              backgroundColor: AppColors.white,
                              labelStyle: TextStyle(
                                color: isSelected ? AppColors.navy : AppColors.textSecondary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                              side: BorderSide(
                                color: isSelected ? AppColors.softGold : AppColors.borderLight,
                              ),
                              onSelected: (_) => propertyProvider.setSelectedDaira(daira),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Property Type Chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: types.map((type) {
                      final isSelected = propertyProvider.selectedType == type;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ActionChip(
                          avatar: Icon(
                            type == 'فيلا'
                                ? Icons.villa_outlined
                                : type == 'شقة'
                                    ? Icons.apartment_outlined
                                    : type == 'منزل'
                                        ? Icons.home_outlined
                                        : type == 'محل تجاري'
                                            ? Icons.storefront_outlined
                                            : type == 'مكتب'
                                                ? Icons.business_center_outlined
                                                : type == 'مستودع'
                                                    ? Icons.warehouse_outlined
                                                    : Icons.apps_outlined,
                            size: 16,
                            color: isSelected ? AppColors.white : AppColors.navy,
                          ),
                          label: Text(BecharData.translateType(type, locale.langCode)),
                          backgroundColor: isSelected ? AppColors.navy : AppColors.white,
                          side: BorderSide(
                            color: isSelected ? AppColors.navy : AppColors.borderLight,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.white : AppColors.navy,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          onPressed: () => propertyProvider.setSelectedType(type),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            // Section Title & Count
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        locale.tr('available_properties'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.warmBeige,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${properties.length} ${locale.tr('property_unit')}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navyDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Feed or Empty State
            if (propertyProvider.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(color: AppColors.navy)),
                ),
              )
            else if (properties.isEmpty)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 50, color: AppColors.grayMedium),
                      const SizedBox(height: 10),
                      Text(
                        locale.tr('no_results'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navy),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => propertyProvider.resetFilters(),
                        child: Text(locale.tr('reset_filters')),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => PropertyCard(property: properties[index]),
                    childCount: properties.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 85)),
          ],
        ),
      ),
    );
  }
}
