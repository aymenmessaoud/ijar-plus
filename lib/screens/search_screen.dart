import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/bechar_data.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../themes/app_colors.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/property_card.dart';

/// Advanced Bechar search screen with collapsible, flexible filter panel.
/// Filters remain collapsed by default so results appear immediately at the top,
/// and are applied when the user taps the Search button.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  final _neighborhoodCtrl = TextEditingController();

  bool _showFilters = false;

  // Draft filter states applied when the user clicks "بحث"
  String _draftDaira = 'الكل';
  String _draftType = 'الكل';
  int _draftRooms = 0;
  double _draftMinPrice = 0;
  double _draftMaxPrice = 150000;
  double _draftMinArea = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<PropertyProvider>();
      setState(() {
        _searchCtrl.text = provider.searchQuery;
        _neighborhoodCtrl.text = provider.neighborhoodFilter;
        _draftDaira = provider.selectedDaira;
        _draftType = provider.selectedType;
        _draftRooms = provider.selectedRooms;
        _draftMinPrice = provider.minPrice;
        _draftMaxPrice = provider.maxPrice;
        _draftMinArea = provider.minArea;
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _neighborhoodCtrl.dispose();
    super.dispose();
  }

  void _applySearch({bool closeFilters = true}) {
    final provider = context.read<PropertyProvider>();
    provider.setSearchQuery(_searchCtrl.text.trim());
    provider.setSelectedDaira(_draftDaira);
    provider.setNeighborhoodFilter(_neighborhoodCtrl.text.trim());
    provider.setSelectedType(_draftType);
    provider.setSelectedRooms(_draftRooms);
    provider.setPriceRange(_draftMinPrice, _draftMaxPrice);
    provider.setMinArea(_draftMinArea);

    FocusScope.of(context).unfocus();
    if (closeFilters && _showFilters) {
      setState(() => _showFilters = false);
    }
  }

  void _resetAll() {
    _searchCtrl.clear();
    _neighborhoodCtrl.clear();
    setState(() {
      _draftDaira = 'الكل';
      _draftType = 'الكل';
      _draftRooms = 0;
      _draftMinPrice = 0;
      _draftMaxPrice = 150000;
      _draftMinArea = 0;
      _showFilters = false;
    });
    context.read<PropertyProvider>().resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PropertyProvider>();
    final locale = context.watch<LocaleProvider>();
    final results = provider.filteredProperties;

    final dairas = ['الكل', ...BecharData.dairas];
    final types = ['الكل', ...BecharData.propertyTypes];

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(locale.tr('nav_search')),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            tooltip: locale.tr('reset_filters'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _resetAll,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () => provider.loadProperties(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar + Filter Toggle + Search Action Button
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _applySearch(closeFilters: true),
                            decoration: InputDecoration(
                              hintText: locale.tr('search_hint'),
                              prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        _applySearch(closeFilters: false);
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Flexible filter panel toggle button
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _showFilters ? AppColors.navy : AppColors.white,
                            foregroundColor: _showFilters ? AppColors.white : AppColors.navy,
                            side: const BorderSide(color: AppColors.navy),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: Icon(
                            _showFilters ? Icons.filter_list_off : Icons.tune_rounded,
                            size: 18,
                          ),
                          label: Text(
                            provider.activeFilterCount > 0
                                ? '${locale.tr('filters_btn')} (${provider.activeFilterCount})'
                                : locale.tr('filters_btn'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => setState(() => _showFilters = !_showFilters),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Quick Search & Reset row when filters are collapsed
                    if (!_showFilters)
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _applySearch(closeFilters: false),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.navy,
                                foregroundColor: AppColors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              icon: const Icon(Icons.search, size: 18, color: AppColors.softGold),
                              label: Text(locale.tr('search_btn'), style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                          if (provider.activeFilterCount > 0) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: _resetAll,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              child: Text(locale.tr('clear_all'), style: const TextStyle(fontSize: 12)),
                            ),
                          ],
                        ],
                      ),

                    // Collapsible Flexible Filter Panel
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 220),
                      crossFadeState:
                          _showFilters ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                      secondChild: const SizedBox.shrink(),
                      firstChild: Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              locale.tr('daira_bechar_label'),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.navy),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: dairas.map((daira) {
                                final selected = _draftDaira == daira;
                                return ChoiceChip(
                                  label: Text(BecharData.translateDaira(daira, locale.langCode)),
                                  selected: selected,
                                  selectedColor: AppColors.navy,
                                  backgroundColor: AppColors.beigeLight,
                                  checkmarkColor: AppColors.softGold,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    color: selected ? AppColors.white : AppColors.navy,
                                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  onSelected: (_) => setState(() => _draftDaira = daira),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),

                            TextField(
                              controller: _neighborhoodCtrl,
                              decoration: InputDecoration(
                                labelText: locale.tr('neighborhood_filter_hint'),
                                prefixIcon: const Icon(Icons.location_city_outlined, size: 20, color: AppColors.navy),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),

                            Text(
                              locale.tr('property_type'),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.navy),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: types.map((type) {
                                final selected = _draftType == type;
                                return ChoiceChip(
                                  label: Text(BecharData.translateType(type, locale.langCode)),
                                  selected: selected,
                                  selectedColor: AppColors.navy,
                                  backgroundColor: AppColors.beigeLight,
                                  checkmarkColor: AppColors.softGold,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    color: selected ? AppColors.white : AppColors.navy,
                                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  onSelected: (_) => setState(() => _draftType = type),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),

                            Text(
                              locale.tr('rooms_f_label'),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.navy),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [0, 1, 2, 3, 4, 5].map((count) {
                                final selected = _draftRooms == count;
                                final label = count == 0
                                    ? locale.tr('all')
                                    : count == 5
                                        ? 'F5+'
                                        : 'F$count';
                                return ChoiceChip(
                                  label: Text(label),
                                  selected: selected,
                                  selectedColor: AppColors.navy,
                                  backgroundColor: AppColors.beigeLight,
                                  checkmarkColor: AppColors.softGold,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    color: selected ? AppColors.white : AppColors.navy,
                                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  onSelected: (_) => setState(() => _draftRooms = count),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    locale.tr('price_range_label'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.navy),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_draftMinPrice.toInt()} - ${_draftMaxPrice.toInt()} ${locale.tr('da_short')}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy, fontSize: 12),
                                ),
                              ],
                            ),
                            RangeSlider(
                              values: RangeValues(_draftMinPrice, _draftMaxPrice),
                              min: 0,
                              max: 150000,
                              divisions: 30,
                              activeColor: AppColors.navy,
                              inactiveColor: AppColors.borderLight,
                              onChanged: (values) {
                                setState(() {
                                  _draftMinPrice = values.start;
                                  _draftMaxPrice = values.end;
                                });
                              },
                            ),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    locale.tr('min_area_label'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.navy),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _draftMinArea <= 0
                                      ? locale.tr('all')
                                      : '${_draftMinArea.toInt()} ${locale.tr('sqm_or_more')}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy, fontSize: 12),
                                ),
                              ],
                            ),
                            Slider(
                              value: _draftMinArea,
                              min: 0,
                              max: 400,
                              divisions: 20,
                              activeColor: AppColors.softGold,
                              inactiveColor: AppColors.borderLight,
                              onChanged: (val) => setState(() => _draftMinArea = val),
                            ),

                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _applySearch(closeFilters: true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.navy,
                                      foregroundColor: AppColors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    icon: const Icon(Icons.search, size: 18, color: AppColors.softGold),
                                    label: Text(locale.tr('search_apply_btn'), style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: OutlinedButton(
                                    onPressed: _resetAll,
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    child: Text(locale.tr('reset_btn')),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.list_alt_rounded, size: 20, color: AppColors.navy),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${locale.tr('search_results')} (${results.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.navy),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 14),
                  ],
                ),
              ),
            ),

            if (results.isEmpty)
              SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        const Icon(Icons.search_off_rounded, size: 48, color: AppColors.grayMedium),
                        const SizedBox(height: 8),
                        Text(locale.tr('no_results'), style: const TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => PropertyCard(property: results[index]),
                    childCount: results.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}
