import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/bechar_data.dart';
import '../models/property.dart';
import '../models/rental_prediction.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../services/ai_assistant_service.dart';
import '../services/image_service.dart';
import '../services/rental_api_service.dart';
import '../themes/app_colors.dart';

/// Screen for Property Owners to create or edit a rental listing in Wilaya Bechar.
/// Integrates FastAPI `/predict` (with local fallback) for price estimation,
/// `/describe` (with local fallback) for smart Arabic description generation,
/// daira-dependent neighborhood dropdown, stepper room counter with F-notation,
/// condition/furnished fields, up to 6 photos, and paid promotion toggle.
class AddPropertyScreen extends StatefulWidget {
  final Property? existingProperty;

  const AddPropertyScreen({super.key, this.existingProperty});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  static const String _customNeighborhoodOption = 'أخرى (إدخال يدوي)';
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _customNeighborhoodController = TextEditingController();
  final _locationUrlController = TextEditingController();
  final _priceController = TextEditingController();
  final _areaController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedDaira = BecharData.dairas.first;
  late String _selectedNeighborhood;
  String _selectedType = BecharData.propertyTypes.first;
  String _selectedCondition = BecharData.propertyConditions.first;
  String _selectedFurnished = BecharData.furnishedOptions.last;
  int _bedrooms = 3;
  int _bathrooms = 1;
  bool _promoteListing = false;
  int _promotionDays = 15;

  final List<String> _imageUrls = [];
  final ImageService _imageService = ImageService();
  final RentalApiService _rentalApi = RentalApiService();

  bool _isSaving = false;
  bool _isPredictingPrice = false;
  bool _isGeneratingDesc = false;
  String? _priceSuggestionNote;

  bool get _isEditing => widget.existingProperty != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProperty;
    if (existing != null) {
      _titleController.text = existing.title;
      _selectedDaira = BecharData.dairas.contains(existing.daira)
          ? existing.daira
          : BecharData.dairas.first;

      final dairaList = BecharData.dairaNeighborhoods[_selectedDaira] ?? [];
      if (dairaList.contains(existing.neighborhood)) {
        _selectedNeighborhood = existing.neighborhood;
      } else {
        _selectedNeighborhood = _customNeighborhoodOption;
        _customNeighborhoodController.text = existing.neighborhood;
      }

      _locationUrlController.text = existing.locationUrl;
      _priceController.text = existing.price > 0 ? existing.price.toInt().toString() : '';
      _areaController.text = existing.area > 0 ? existing.area.toInt().toString() : '';
      _phoneController.text = existing.phone;
      _descriptionController.text = existing.description;
      _selectedType = BecharData.propertyTypes.contains(existing.type)
          ? existing.type
          : BecharData.propertyTypes.first;
      _selectedCondition = BecharData.propertyConditions.contains(existing.condition)
          ? existing.condition
          : BecharData.propertyConditions.first;
      _selectedFurnished = BecharData.furnishedOptions.contains(existing.furnished)
          ? existing.furnished
          : BecharData.furnishedOptions.last;
      _bedrooms = existing.bedrooms;
      _bathrooms = existing.bathrooms > 0 ? existing.bathrooms : 1;
      _promoteListing = existing.isPromotionActive;
      _imageUrls.addAll(existing.images.take(6));
    } else {
      _selectedNeighborhood = BecharData.dairaNeighborhoods[_selectedDaira]!.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customNeighborhoodController.dispose();
    _locationUrlController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  String get _effectiveNeighborhood {
    if (_selectedNeighborhood == _customNeighborhoodOption) {
      return _customNeighborhoodController.text.trim();
    }
    return _selectedNeighborhood;
  }

  PropertyInput _buildApiInput() {
    final area = double.tryParse(_normalizeDigits(_areaController.text)) ?? 90;
    final neighborhood = _effectiveNeighborhood.isNotEmpty
        ? _effectiveNeighborhood
        : 'وسط المدينة';
    return PropertyInput(
      type: _selectedType,
      district: neighborhood,
      area: area > 0 ? area : 90,
      rooms: _bedrooms,
      condition: _selectedCondition,
      furnished: _selectedFurnished,
    );
  }

  String _normalizeDigits(String s) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    var out = s.trim();
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(ar[i], '$i');
    }
    return out.replaceAll('٫', '.').replaceAll('،', '.').replaceAll(',', '.');
  }

  Future<void> _pickMultipleImages() async {
    final remaining = 6 - _imageUrls.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الحد الأقصى هو 6 صور للعقار الواحد')),
      );
      return;
    }

    final List<XFile> picked = await _imageService.pickMultipleImages(maxCount: remaining);
    if (picked.isNotEmpty) {
      setState(() {
        for (final file in picked) {
          if (_imageUrls.length < 6) {
            _imageUrls.add(file.path);
          }
        }
      });
    }
  }

  void _addImageUrl() {
    if (_imageUrls.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الحد الأقصى هو 6 صور للعقار الواحد')),
      );
      return;
    }
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty) {
      setState(() {
        _imageUrls.add(url);
        _imageUrlController.clear();
      });
    }
  }

  String _buildGoogleMapsSearchUrl() {
    final neighborhood = _effectiveNeighborhood;
    final query = Uri.encodeComponent(
      '${neighborhood.isNotEmpty ? "$neighborhood " : ""}$_selectedDaira Bechar Algeria',
    );
    return 'https://www.google.com/maps/search/?api=1&query=$query';
  }

  Future<void> _previewOnGoogleMaps() async {
    final raw = _locationUrlController.text.trim();
    final urlStr = raw.startsWith('http') ? raw : _buildGoogleMapsSearchUrl();
    final uri = Uri.parse(urlStr);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح خرائط غوغل على هذا الجهاز')),
      );
    }
  }

  /// Calls the FastAPI `/predict` endpoint to estimate monthly rent (price, low, high)
  /// from type, district, area, rooms, condition, and furnished status,
  /// with automatic fallback to local database analysis if offline.
  Future<void> _predictAveragePrice() async {
    final areaVal = double.tryParse(_normalizeDigits(_areaController.text)) ?? 0;
    if (areaVal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال المساحة (م²) أولاً لحساب متوسط السعر بدقة')),
      );
      return;
    }

    setState(() {
      _isPredictingPrice = true;
      _priceSuggestionNote = 'جاري تحليل المعطيات عبر خادم التنبؤ الذكي...';
    });

    final input = _buildApiInput();
    try {
      final result = await _rentalApi.predict(input);
      if (!mounted) return;
      final rounded = result.price.round();
      setState(() {
        _priceController.text = rounded.toString();
        _priceSuggestionNote =
            'السعر المتوقع: ${BecharData.formatMonthlyPrice(result.price)} '
            '(النطاق المقترح: ${result.low.round()} - ${result.high.round()} دج). يمكنك تعديله بحرية.';
        _isPredictingPrice = false;
      });
    } catch (_) {
      if (!mounted) return;
      final dbProps = context.read<PropertyProvider>().properties;
      final fallback = AiAssistantService.suggestAveragePrice(
        type: _selectedType,
        daira: _selectedDaira,
        bedrooms: _bedrooms,
        area: areaVal,
        databaseProperties: dbProps,
      );
      setState(() {
        _priceController.text = fallback.suggestedPrice.toInt().toString();
        _priceSuggestionNote = fallback.explanation;
        _isPredictingPrice = false;
      });
    }
  }

  /// Calls the FastAPI `/describe` endpoint (Qwen) first, and falls back to
  /// local description generation if the endpoint is unavailable.
  Future<void> _generateSmartDescription() async {
    setState(() => _isGeneratingDesc = true);

    final lang = context.read<LocaleProvider>().langCode;
    final price = double.tryParse(_normalizeDigits(_priceController.text)) ?? 0;
    final area = double.tryParse(_normalizeDigits(_areaController.text)) ?? 90;
    final neighborhood = _effectiveNeighborhood.isNotEmpty
        ? _effectiveNeighborhood
        : 'وسط المدينة';

    try {
      final input = _buildApiInput();
      final generated = await _rentalApi.generateDescription(
        input,
        price: price > 0 ? price : null,
      );
      if (!mounted) return;
      setState(() {
        _descriptionController.text = generated;
        _isGeneratingDesc = false;
      });
    } catch (_) {
      if (!mounted) return;
      final fallbackText = AiAssistantService.generateMarketingDescription(
        type: _selectedType,
        daira: _selectedDaira,
        neighborhood: neighborhood,
        bedrooms: _bedrooms,
        area: area,
        price: price,
        condition: _selectedCondition,
        furnished: _selectedFurnished,
        lang: lang,
      );
      setState(() {
        _descriptionController.text = fallbackText;
        _isGeneratingDesc = false;
      });
    }
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;

    final neighborhood = _effectiveNeighborhood;
    if (neighborhood.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تحديد الحي')),
      );
      return;
    }

    final price = double.tryParse(_normalizeDigits(_priceController.text)) ?? 0.0;
    final area = double.tryParse(_normalizeDigits(_areaController.text)) ?? 0.0;
    final auth = context.read<AuthProvider>();
    final ownerId = auth.currentUser?.id.toString() ?? '2';
    final phone = _phoneController.text.trim().isNotEmpty
        ? _phoneController.text.trim()
        : (auth.currentUser?.phone ?? '');

    final locationUrl = _locationUrlController.text.trim().isNotEmpty
        ? _locationUrlController.text.trim()
        : _buildGoogleMapsSearchUrl();

    setState(() => _isSaving = true);

    final property = Property(
      id: widget.existingProperty?.id ?? 'prop_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      wilaya: BecharData.wilayaName,
      daira: _selectedDaira,
      neighborhood: neighborhood,
      locationUrl: locationUrl,
      price: price,
      area: area,
      bedrooms: _bedrooms,
      bathrooms: BecharData.isResidentialType(_selectedType) ? _bathrooms : 1,
      type: _selectedType,
      condition: _selectedCondition,
      furnished: _selectedFurnished,
      description: _descriptionController.text.trim(),
      phone: phone,
      images: List<String>.from(_imageUrls.take(6)),
      createdAt: widget.existingProperty?.createdAt ?? DateTime.now(),
      ownerId: widget.existingProperty?.ownerId ?? ownerId,
      isFavorite: widget.existingProperty?.isFavorite ?? false,
      isPromoted: _promoteListing,
      promotedUntil: _promoteListing
          ? DateTime.now().add(Duration(days: _promotionDays))
          : null,
      viewsCount: widget.existingProperty?.viewsCount ?? 0,
    );

    final propProvider = context.read<PropertyProvider>();
    if (_isEditing) {
      await propProvider.updateProperty(property);
    } else {
      await propProvider.addProperty(property);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'تم تحديث الإعلان بنجاح' : 'تم نشر الإعلان في ولاية بشار بنجاح'),
        backgroundColor: AppColors.successGreen,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.navy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final lang = locale.langCode;
    final dairaNeighborhoods = [
      ...(BecharData.dairaNeighborhoods[_selectedDaira] ?? <String>[]),
      _customNeighborhoodOption,
    ];
    if (!dairaNeighborhoods.contains(_selectedNeighborhood)) {
      _selectedNeighborhood = dairaNeighborhoods.first;
    }

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(_isEditing ? locale.tr('edit_property_title') : locale.tr('add_property_title')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wilaya badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.warmBeige,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.softGold),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: AppColors.navy, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'النطاق الجغرافي المعتمد: ولاية بشار (08) - الجزائر',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.navy),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('عنوان الإعلان'),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'مثال: شقة F3 للكراء بحي البدر',
                ),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'يرجى إدخال عنوان الإعلان' : null,
              ),
              const SizedBox(height: 16),

              _buildSectionTitle(locale.tr('property_type')),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BecharData.propertyTypes.map((type) {
                  final selected = _selectedType == type;
                  return ChoiceChip(
                    label: Text(BecharData.translateType(type, lang)),
                    selected: selected,
                    selectedColor: AppColors.navy,
                    backgroundColor: AppColors.white,
                    checkmarkColor: AppColors.softGold,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.white : AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedType = type;
                        if (BecharData.isResidentialType(type) && _bedrooms < 1) {
                          _bedrooms = 1;
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Daira + Neighborhood dropdowns (hierarchical)
              _buildSectionTitle('الدائرة (ولاية بشار)'),
              DropdownButtonFormField<String>(
                initialValue: _selectedDaira,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.map_outlined, color: AppColors.navy),
                ),
                items: BecharData.dairas.map((d) {
                  return DropdownMenuItem(value: d, child: Text('دائرة $d'));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedDaira = val;
                      final list = BecharData.dairaNeighborhoods[val] ?? [];
                      _selectedNeighborhood = list.isNotEmpty ? list.first : _customNeighborhoodOption;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('الحي'),
              DropdownButtonFormField<String>(
                initialValue: _selectedNeighborhood,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.location_city_outlined, color: AppColors.navy),
                ),
                items: dairaNeighborhoods.map((n) {
                  return DropdownMenuItem(value: n, child: Text(n));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedNeighborhood = val);
                  }
                },
              ),
              if (_selectedNeighborhood == _customNeighborhoodOption) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _customNeighborhoodController,
                  decoration: const InputDecoration(
                    hintText: 'أدخل اسم الحي يدوياً...',
                    prefixIcon: Icon(Icons.edit_location_alt_outlined, color: AppColors.navy),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'يرجى كتابة اسم الحي' : null,
                ),
              ],
              const SizedBox(height: 16),

              _buildSectionTitle('الموقع الدقيق على خرائط غوغل'),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _locationUrlController,
                      decoration: const InputDecoration(
                        hintText: 'رابط Google Maps أو اتركه للتوليد التلقائي',
                        prefixIcon: Icon(Icons.pin_drop_outlined, color: AppColors.navy),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.navy),
                    tooltip: 'معاينة على خرائط غوغل',
                    icon: const Icon(Icons.open_in_new, color: AppColors.softGold),
                    onPressed: _previewOnGoogleMaps,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Condition + Furnished selectors
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('الحالة'),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedCondition,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.build_outlined, color: AppColors.navy, size: 18),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          ),
                          items: BecharData.propertyConditions
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCondition = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('مفروش'),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedFurnished,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.chair_outlined, color: AppColors.navy, size: 18),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          ),
                          items: BecharData.furnishedOptions
                              .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedFurnished = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Area + Monthly Price (with FastAPI Price Prediction button)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('المساحة (م²)'),
                        TextFormField(
                          controller: _areaController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'مثال: 90',
                            suffixText: 'م²',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                'السعر الشهري (دج)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _isPredictingPrice ? null : _predictAveragePrice,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.warmBeige,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.softGold),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_isPredictingPrice)
                                      const SizedBox(
                                        width: 11,
                                        height: 11,
                                        child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.navy),
                                      )
                                    else
                                      const Icon(Icons.auto_awesome, size: 13, color: AppColors.navy),
                                    const SizedBox(width: 3),
                                    Text(
                                      locale.tr('avg_price_btn'),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'مثال: 30000',
                            suffixText: 'دج/شهر',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_priceSuggestionNote != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warmBeige.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.softGold),
                  ),
                  child: Text(
                    _priceSuggestionNote!,
                    style: const TextStyle(fontSize: 12, color: AppColors.navy),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Rooms & Bathrooms steppers (- / +) with F-notation next to room count
              _buildSectionTitle('عدد الغرف ودورات المياه'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('عدد الغرف:', style: TextStyle(fontWeight: FontWeight.w600)),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: _bedrooms > 0 ? () => setState(() => _bedrooms--) : null,
                            ),
                            Text(
                              '$_bedrooms (${BecharData.formatRooms(_bedrooms)})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.navy,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: _bedrooms < 12 ? () => setState(() => _bedrooms++) : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (BecharData.isResidentialType(_selectedType)) ...[
                      const Divider(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('دورات المياه:', style: TextStyle(fontWeight: FontWeight.w600)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: _bathrooms > 1 ? () => setState(() => _bathrooms--) : null,
                              ),
                              Text(
                                '$_bathrooms',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.navy,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: _bathrooms < 6 ? () => setState(() => _bathrooms++) : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('رقم الهاتف للتواصل'),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  hintText: 'مثال: 0672518397',
                  prefixIcon: Icon(Icons.phone_outlined, color: AppColors.navy),
                ),
              ),
              const SizedBox(height: 16),

              // Marketing description + AI smart description button (/describe + local fallback)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'الوصف والنص التسويقي للعقار',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navy),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isGeneratingDesc ? null : _generateSmartDescription,
                    icon: _isGeneratingDesc
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.navy),
                          )
                        : const Icon(Icons.auto_awesome, size: 16, color: AppColors.goldDark),
                    label: Text(
                      _isGeneratingDesc ? '...' : locale.tr('smart_desc_btn'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.navy),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.warmBeige,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'اكتب وصفاً تفصيلياً للعقار أو اضغط "وصف ذكي" لصياغته تلقائياً...',
                ),
              ),
              const SizedBox(height: 20),

              // Photos section (up to 6)
              _buildSectionTitle('صور العقار (حتى 6 صور - الحالي: ${_imageUrls.length}/6)'),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('اختيار صور من المعرض'),
                      onPressed: _pickMultipleImages,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(
                        hintText: 'أو أضف رابط صورة مباشر (URL)',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addImageUrl,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                    child: const Text('إضافة'),
                  ),
                ],
              ),
              if (_imageUrls.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imageUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final img = _imageUrls[i];
                      return Stack(
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: img.startsWith('http')
                                  ? Image.network(img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))
                                  : (!kIsWeb && File(img).existsSync()
                                      ? Image.file(File(img), fit: BoxFit.cover)
                                      : const Icon(Icons.image, color: AppColors.navy)),
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () => setState(() => _imageUrls.removeAt(i)),
                              child: Container(
                                decoration: const BoxDecoration(color: AppColors.errorRed, shape: BoxShape.circle),
                                padding: const EdgeInsets.all(3),
                                child: const Icon(Icons.close, size: 13, color: AppColors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Paid Promotion (Sponsored Ad) Card
              Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _promoteListing ? AppColors.softGold : AppColors.borderLight),
                  ),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'ترقية إلى إعلان مدفوع (ممول)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.navy),
                      ),
                      subtitle: const Text(
                        'يرفع ظهور العقار في أعلى القائمة الرئيسية ويزيد وصوله للمستأجرين',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _promoteListing,
                      activeTrackColor: AppColors.softGold,
                      onChanged: (val) => setState(() => _promoteListing = val),
                    ),
                    if (_promoteListing) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [7, 15, 30].map((days) {
                          final selected = _promotionDays == days;
                          return ChoiceChip(
                            label: Text('$days يوم'),
                            selected: selected,
                            selectedColor: AppColors.navy,
                            backgroundColor: AppColors.beigeLight,
                            checkmarkColor: AppColors.softGold,
                            labelStyle: TextStyle(color: selected ? AppColors.white : AppColors.navy),
                            onSelected: (_) => setState(() => _promotionDays = days),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveProperty,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _isEditing ? locale.tr('save_changes') : locale.tr('publish_now'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
