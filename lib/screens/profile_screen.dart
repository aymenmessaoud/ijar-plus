import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../themes/app_colors.dart';
import '../widgets/language_toggle_button.dart';
import 'add_property_screen.dart';
import 'login_screen.dart';
import 'properties_list_screen.dart';
import 'settings_screen.dart';

/// User profile screen enforcing role-specific capabilities:
/// - Owner: post/manage/promote properties, review incoming bookings.
/// - Tenant: view saved favorites and track submitted rental bookings.
/// - Admin: access full moderation controls and profile settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().loadBookings();
    });
  }

  void _showBookingsSheet(BuildContext context, bool isOwner) {
    final propProvider = context.read<PropertyProvider>();
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final relevantBookings = propProvider.bookings.where((b) {
      if (user.isAdmin) return true;
      if (isOwner) return b.ownerId == user.id.toString();
      return b.tenantId == user.id;
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isOwner ? 'طلبات الحجز الواردة لعقاراتي' : 'حجوزاتي وطلبات الكراء',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy),
              ),
              const Divider(),
              Expanded(
                child: relevantBookings.isEmpty
                    ? const Center(child: Text('لا توجد حجوزات حالياً'))
                    : ListView.builder(
                        itemCount: relevantBookings.length,
                        itemBuilder: (_, i) {
                          final b = relevantBookings[i];
                          return Card(
                            child: ListTile(
                              title: Text(b.propertyTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text('المدة: ${b.months} شهر | الحالة: ${b.statusLabel}'),
                              trailing: isOwner && b.status == 'pending'
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.check_circle_outline, color: AppColors.successGreen),
                                          onPressed: () {
                                            propProvider.updateBookingStatus(b.id, 'approved');
                                            Navigator.pop(ctx);
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.cancel_outlined, color: AppColors.errorRed),
                                          onPressed: () {
                                            propProvider.updateBookingStatus(b.id, 'rejected');
                                            Navigator.pop(ctx);
                                          },
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final propertyProvider = context.watch<PropertyProvider>();
    final locale = context.watch<LocaleProvider>();
    final user = authProvider.currentUser;

    final favList = propertyProvider.favoriteProperties;
    final myProps = user != null
        ? propertyProvider.getPropertiesByOwner(user.id.toString())
        : [];
    final myBookingsCount = user == null
        ? 0
        : propertyProvider.bookings.where((b) {
            if (user.isAdmin) return true;
            if (user.isOwner) return b.ownerId == user.id.toString();
            return b.tenantId == user.id;
          }).length;

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(locale.tr('nav_profile')),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => propertyProvider.refreshAll(
          userId: user?.id,
          isAdmin: user?.isAdmin ?? false,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // User Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.warmBeige,
                      child: Text(
                        user != null && user.name.isNotEmpty
                            ? user.name.substring(0, 1).toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      user?.name ?? 'مستخدم',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(fontSize: 13, color: AppColors.warmBeige),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.softGold.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user?.roleDisplayName ?? '',
                        style: const TextStyle(
                          color: AppColors.softGold,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Stats Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: locale.tr('favorites'),
                        value: '${favList.length}',
                        icon: Icons.favorite,
                        color: AppColors.errorRed,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        title: locale.tr('my_ads'),
                        value: '${myProps.length}',
                        icon: Icons.holiday_village_rounded,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        title: locale.tr('bookings'),
                        value: '$myBookingsCount',
                        icon: Icons.calendar_today_rounded,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Menu Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Material(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      children: [
                        if (user?.canCreateListing ?? false) ...[
                          ListTile(
                            leading: const Icon(Icons.add_home_work_outlined, color: AppColors.navy),
                            title: Text(locale.tr('add_new_property')),
                            trailing: const Icon(Icons.chevron_left),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.edit_note_rounded, color: AppColors.navy),
                            title: Text(locale.tr('manage_my_ads')),
                            trailing: const Icon(Icons.chevron_left),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PropertiesListScreen(
                                    title: locale.tr('my_ads'),
                                    properties: propertyProvider.getPropertiesByOwner(user!.id.toString()),
                                  ),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                        ],
                        ListTile(
                          leading: const Icon(Icons.favorite_outline, color: AppColors.navy),
                          title: Text(locale.tr('saved_favorites')),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PropertiesListScreen(
                                  title: locale.tr('favorites'),
                                  properties: favList,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.calendar_month_outlined, color: AppColors.navy),
                          title: Text((user?.isOwner ?? false)
                              ? locale.tr('incoming_bookings')
                              : locale.tr('my_bookings')),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () => _showBookingsSheet(context, user?.isOwner ?? false),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.settings_outlined, color: AppColors.navy),
                          title: Text(locale.tr('settings_and_lang')),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SettingsScreen()),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.logout_rounded, color: AppColors.errorRed),
                          title: Text(
                            locale.tr('logout'),
                            style: const TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold),
                          ),
                          onTap: () async {
                            await authProvider.logout();
                            if (!context.mounted) return;
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (route) => false,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.navy),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
