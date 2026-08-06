import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

/// بوب التحديث (إجباري أو اختياري)
class UpdateDialog extends StatelessWidget {
  final bool force;
  final String storeUrl;
  final String message;

  const UpdateDialog({
    super.key,
    required this.force,
    required this.storeUrl,
    required this.message,
  });

  /// عرض البوب — إذا إجباري ما ينسكّر
  static Future<void> show(BuildContext context, Map<String, dynamic> info) {
    return showDialog(
      context: context,
      barrierDismissible: !(info['force'] == true),
      builder: (_) => UpdateDialog(
        force: info['force'] == true,
        storeUrl: info['storeUrl'] ?? '',
        message: info['message'] ?? '',
      ),
    );
  }

  Future<void> _openStore() async {
    if (storeUrl.isEmpty) return;
    final uri = Uri.parse(storeUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: !force, // إجباري = ما يقدر يرجع
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                  shape: BoxShape.circle),
                child: const Icon(Icons.system_update, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(force ? 'تحديث مطلوب' : 'تحديث متوفر',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, height: 1.6, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
                onPressed: _openStore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16336B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
                child: const Text('تحديث الآن', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              )),
              if (!force) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('لاحقاً', style: TextStyle(fontFamily: 'Cairo', color: Colors.grey)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
