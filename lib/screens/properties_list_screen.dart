import 'package:flutter/material.dart';
import '../models/property.dart';
import '../themes/app_colors.dart';
import '../widgets/property_card.dart';

class PropertiesListScreen extends StatelessWidget {
  final List<Property> properties;
  final String title;

  const PropertiesListScreen({
    super.key,
    this.properties = const [],
    this.title = 'قائمة العقارات',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(title),
      ),
      body: properties.isEmpty
          ? const Center(
              child: Text(
                'لا توجد عقارات في هذه القائمة',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: properties.length,
              itemBuilder: (context, index) {
                return PropertyCard(property: properties[index]);
              },
            ),
    );
  }
}
