import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/firestore_service.dart';

/// صفحة الإشعارات (مشتركة لكل المستخدمين)
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('الإشعارات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
          actions: [
            TextButton(
              onPressed: () => FirestoreService.markAllNotifsRead(),
              child: const Text('تعليم الكل كمقروء', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white)),
            ),
          ],
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.myNotifications(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
            final notifs = snap.data!;
            if (notifs.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.notifications_off_outlined, size: 64, color: textColor.withOpacity(0.3)),
                const SizedBox(height: 14),
                Text('ما عندك إشعارات', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: textColor.withOpacity(0.5))),
              ]));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifs.length,
              itemBuilder: (context, i) => _notifCard(notifs[i], isDark, textColor),
            );
          },
        ),
      ),
    );
  }

  Widget _notifCard(Map<String, dynamic> n, bool isDark, Color textColor) {
    final read = n['read'] == true;
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    return GestureDetector(
      onTap: read ? null : () => FirestoreService.markNotifRead(n['id']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: read ? cardBg : const Color(0xFF16336B).withOpacity(isDark ? 0.12 : 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: read ? Colors.transparent : const Color(0xFF16336B).withOpacity(0.25)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 8)]),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 42, height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
              borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.notifications, color: Colors.white, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(n['title'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: textColor))),
              if (!read)
                Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFF2C5AAB), shape: BoxShape.circle)),
            ]),
            const SizedBox(height: 4),
            Text(n['body'] ?? '', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withOpacity(0.7))),
          ])),
        ]),
      ),
    );
  }
}
