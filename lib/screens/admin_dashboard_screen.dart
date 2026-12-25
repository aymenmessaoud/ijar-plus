import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/property_provider.dart';
import '../themes/app_colors.dart';
import '../widgets/language_toggle_button.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

/// Full-control moderation dashboard reserved for the Admin (app owner) role.
/// Enables monitoring and managing all properties, paid promotions, user accounts,
/// rental bookings, and platform messages.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAdminData();
    });
  }

  Future<void> _refreshAdminData() async {
    final auth = context.read<AuthProvider>();
    final prop = context.read<PropertyProvider>();
    await Future.wait([
      auth.loadAllUsers(),
      prop.refreshAll(userId: auth.currentUser?.id, isAdmin: true),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();
    final propProvider = context.watch<PropertyProvider>();
    final props = propProvider.properties;
    final users = auth.allUsers;
    final bookings = propProvider.bookings;
    final messages = propProvider.messages;

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(locale.tr('admin_dashboard')),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            tooltip: locale.tr('refresh'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshAdminData,
          ),
          IconButton(
            tooltip: locale.tr('settings_title'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            tooltip: locale.tr('logout'),
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await auth.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.softGold,
          unselectedLabelColor: AppColors.white,
          indicatorColor: AppColors.softGold,
          tabs: [
            Tab(text: '${locale.tr('tab_properties')} (${props.length})'),
            Tab(text: '${locale.tr('tab_users')} (${users.length})'),
            Tab(text: '${locale.tr('tab_bookings')} (${bookings.length})'),
            Tab(text: '${locale.tr('tab_messages')} (${messages.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Properties & Sponsored Ads Moderation
          RefreshIndicator(
            onRefresh: _refreshAdminData,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: props.length,
              itemBuilder: (_, i) {
                final p = props[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('دائرة ${p.daira} - ${p.neighborhood} | ${p.isPromotionActive ? "ممول" : "عادي"}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: p.isPromotionActive ? 'إيقاف الترويج' : 'تفعيل الترويج',
                          icon: Icon(
                            p.isPromotionActive ? Icons.campaign : Icons.campaign_outlined,
                            color: p.isPromotionActive ? AppColors.softGold : AppColors.grayDark,
                          ),
                          onPressed: () => propProvider.setPromotionStatus(
                            p.id,
                            promote: !p.isPromotionActive,
                          ),
                        ),
                        IconButton(
                          tooltip: 'حذف المنشور',
                          icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
                          onPressed: () => propProvider.deleteProperty(p.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 2. Users Management
          RefreshIndicator(
            onRefresh: _refreshAdminData,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                final isSelf = u.id == auth.currentUser?.id;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.navy,
                      child: Icon(
                        u.isAdmin
                            ? Icons.admin_panel_settings
                            : u.isOwner
                                ? Icons.real_estate_agent
                                : Icons.person,
                        color: AppColors.softGold,
                      ),
                    ),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            u.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (u.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, size: 16, color: Color(0xFF1D9BF0)),
                        ],
                      ],
                    ),
                    subtitle: Text('${u.email}\nالدور: ${u.roleDisplayName}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: u.isVerified ? 'إلغاء التوثيق' : 'توثيق الحساب',
                          icon: Icon(
                            u.isVerified ? Icons.verified : Icons.verified_outlined,
                            color: u.isVerified ? const Color(0xFF1D9BF0) : AppColors.grayDark,
                          ),
                          onPressed: () => auth.toggleUserVerification(u.id),
                        ),
                        if (isSelf)
                          const Chip(label: Text('أنت', style: TextStyle(fontSize: 11)))
                        else
                          IconButton(
                            tooltip: 'حذف الحساب',
                            icon: const Icon(Icons.person_remove_outlined, color: AppColors.errorRed),
                            onPressed: () => auth.deleteUserById(u.id),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Rental Bookings Monitoring
          RefreshIndicator(
            onRefresh: _refreshAdminData,
            child: bookings.isEmpty
                ? const Center(child: Text('لا توجد طلبات حجز مسجلة حالياً'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: bookings.length,
                    itemBuilder: (_, i) {
                      final b = bookings[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(b.propertyTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('المستأجر: ${b.tenantName} | المدة: ${b.months} شهر | الحالة: ${b.statusLabel}'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (val) => propProvider.updateBookingStatus(b.id, val),
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'approved', child: Text('قبول الحجز')),
                              PopupMenuItem(value: 'rejected', child: Text('رفض الحجز')),
                              PopupMenuItem(value: 'cancelled', child: Text('إلغاء')),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // 4. Platform Messages Overview
          RefreshIndicator(
            onRefresh: _refreshAdminData,
            child: messages.isEmpty
                ? const Center(child: Text('لا توجد رسائل مسجلة حالياً'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (_, i) {
                      final m = messages[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text('${m.senderName} -> ${m.receiverName}'),
                          subtitle: Text('${m.propertyTitle}\n${m.content}'),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
