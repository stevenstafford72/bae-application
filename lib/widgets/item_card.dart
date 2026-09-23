import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/services/shared_items_service.dart';

const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
const _weekdays = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];

String _formatDate(DateTime d) {
  final month = _months[d.month - 1];
  return '$month ${d.day}';
}

String _formatWeekday(DateTime d) => _weekdays[d.weekday - 1];

class ItemCard extends StatelessWidget {
  final SharedItem item;
  final String type;
  final VoidCallback? onToggleDone;
  final VoidCallback? onTap;

  const ItemCard({super.key, required this.item, required this.type, this.onToggleDone, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (type == 'reminder') return _buildReminder();
    final child = type == 'date' ? _buildDate() : _buildEvent();
    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }

  Widget _buildEvent() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Icon(Icons.event, color: AppColors.textPrimary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                if (item.notes != null && item.notes!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(item.notes!, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ],
            ),
          ),
          if (item.itemDate != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(_formatDate(item.itemDate!), style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                Text(
                  item.timeRange ?? _formatWeekday(item.itemDate!),
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDate() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFE8879A), Color(0xFFFDF0EC)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
              ),
              if (item.itemDate != null)
                Text(_formatDate(item.itemDate!), style: const TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
          if (item.timeRange != null) ...[
            const SizedBox(height: 4),
            Text(item.timeRange!, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ],
          if (item.notes != null && item.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(item.notes!, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ],
          if (item.location != null && item.location!.isNotEmpty) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () async {
                final uri = Uri.parse('https://maps.apple.com/?q=${Uri.encodeComponent(item.location!)}');
                await launchUrl(uri);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.directions, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(item.location!, style: const TextStyle(color: Colors.white, fontSize: 13, decoration: TextDecoration.underline)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReminder() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggleDone,
            child: Icon(
              item.isDone ? Icons.check_circle : Icons.circle_outlined,
              color: item.isDone ? Colors.green.shade600 : AppColors.textSecondary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.title,
              style: TextStyle(
                color: item.isDone ? AppColors.textSecondary : AppColors.textPrimary,
                decoration: item.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}