import 'package:flutter/material.dart';
import '../themes/app_colors.dart';

class ShimmerLoading extends StatelessWidget {
  final int childCount;
  final double height;
  final String? placeholderText;

  const ShimmerLoading({
    super.key,
    required this.childCount,
    this.height = 120,
    this.placeholderText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: placeholderText != null
          ? const Center(child: Text('جاري التحميل...'))
          : ListView.builder(
              itemCount: childCount,
              itemBuilder: (context, index) {
                return _buildCardPlaceholder(index);
              },
            ),
    );
  }

  Widget _buildCardPlaceholder(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.beigeLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 140,
            height: 100,
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(Icons.image_outlined, size: 36, color: AppColors.grayMedium),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.grayLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: AppColors.softGold),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.grayLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
