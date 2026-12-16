import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../domain/entities/notice.dart';
import '../controllers/notices_controller.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final isBn = context.locale.languageCode == 'bn';

    const tealPrimary = Color(0xFF089182);
    const softAqua = Color(0xFFE6F6FA);
    const deepNavy = Color(0xFF0F2530);
    const alertRed = Color(0xFFE5484D);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? deepNavy : Colors.white;
    final cardReadBg = isDark
        ? const Color(0xFF132E3B)
        : const Color(0xFFF8FAFB);
    final cardUnreadBg = isDark ? const Color(0xFF173A4A) : softAqua;
    final primaryText = isDark ? const Color(0xFFF3F8FA) : deepNavy;
    final mutedText = isDark
        ? const Color(0xFF9BB2BD)
        : const Color(0xFF5C737E);

    void showRollbackSnack(String message, VoidCallback onRetry) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: deepNavy,
            content: Text(message, style: const TextStyle(color: Colors.white)),
            action: SnackBarAction(
              label: 'retry'.tr().toUpperCase(),
              textColor: const Color(0xFF5EEAD4),
              onPressed: onRetry,
            ),
          ),
        );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Text(
              'notices_title'.tr(),
              style: TextStyle(
                color: primaryText,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 10),
            if (state.unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: tealPrimary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${state.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'switch_language'.tr(),
            icon: Icon(Icons.translate_rounded, color: primaryText),
            onPressed: () {
              context.setLocale(isBn ? const Locale('en') : const Locale('bn'));
            },
          ),
          IconButton(
            tooltip: 'debug_fail_next_save'.tr(),
            icon: Icon(Icons.bug_report_outlined, color: mutedText),
            onPressed: () {
              ref.read(mockApiProvider).failNextSave = true;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text('debug_save_armed'.tr()),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter chips + Mark all read bar (matches wireframe layout)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                _FilterPill(
                  label: 'filter_all'.tr(),
                  selected: !state.unreadOnly,
                  accentColor: tealPrimary,
                  selectedBg: softAqua,
                  unselectedBg: isDark
                      ? const Color(0xFF163240)
                      : const Color(0xFFF1F5F7),
                  textColor: primaryText,
                  onTap: () => controller.setUnreadOnly(false),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'filter_unread'.tr(),
                  selected: state.unreadOnly,
                  accentColor: tealPrimary,
                  selectedBg: softAqua,
                  unselectedBg: isDark
                      ? const Color(0xFF163240)
                      : const Color(0xFFF1F5F7),
                  textColor: primaryText,
                  onTap: () => controller.setUnreadOnly(true),
                ),
                const Spacer(),
                TextButton(
                  onPressed: state.unreadCount == 0 || state.isMarkingAll
                      ? null
                      : () => controller.markAllAsRead(
                          onSaveFailed: () => showRollbackSnack(
                            'could_not_mark_read'.tr(),
                            () => controller.markAllAsRead(onSaveFailed: () {}),
                          ),
                        ),
                  style: TextButton.styleFrom(
                    foregroundColor: tealPrimary,
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  child: Text('mark_all_read'.tr()),
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildBody(
              context: context,
              state: state,
              controller: controller,
              isBn: isBn,
              isDark: isDark,
              tealPrimary: tealPrimary,
              softAqua: softAqua,
              alertRed: alertRed,
              cardReadBg: cardReadBg,
              cardUnreadBg: cardUnreadBg,
              primaryText: primaryText,
              mutedText: mutedText,
              showRollbackSnack: showRollbackSnack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required NoticesUiState state,
    required NoticesController controller,
    required bool isBn,
    required bool isDark,
    required Color tealPrimary,
    required Color softAqua,
    required Color alertRed,
    required Color cardReadBg,
    required Color cardUnreadBg,
    required Color primaryText,
    required Color mutedText,
    required void Function(String, VoidCallback) showRollbackSnack,
  }) {
    // 1. Loading State: Skeleton placeholders
    // 1. Loading State: Shimmer skeleton placeholders
    if (state.isLoading) {
      final baseColor = isDark
          ? const Color(0xFF183645)
          : const Color(0xFFE6EEF2);
      final highlightColor = isDark
          ? const Color(0xFF255066)
          : const Color(0xFFF6FAFC);
      final blockColor = isDark ? const Color(0xFF1D4153) : Colors.white;

      return Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: blockColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: blockColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: blockColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            height: 11,
                            width: 70,
                            decoration: BoxDecoration(
                              color: blockColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            height: 11,
                            width: 56,
                            decoration: BoxDecoration(
                              color: blockColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Error State: Soft alert badge + message + Retry button
    if (state.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: alertRed.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 38,
                  color: alertRed,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'could_not_load'.tr(),
                style: TextStyle(
                  color: primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'check_connection_retry'.tr(),
                style: TextStyle(color: mutedText, fontSize: 14, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: controller.loadNotices,
                style: FilledButton.styleFrom(
                  backgroundColor: tealPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'retry'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final items = state.visibleNotices;

    // 3. Empty State: Friendly empty view
    if (items.isEmpty) {
      return RefreshIndicator(
        color: tealPrimary,
        onRefresh: controller.loadNotices,
        child: ListView(
          children: [
            const SizedBox(height: 110),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: softAqua,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        state.unreadOnly
                            ? Icons.mark_email_read_outlined
                            : Icons.campaign_rounded,
                        size: 36,
                        color: tealPrimary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      state.unreadOnly
                          ? 'all_caught_up'.tr()
                          : 'no_notices_yet'.tr(),
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.unreadOnly
                          ? 'all_caught_up_subtitle'.tr()
                          : 'no_notices_subtitle'.tr(),
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 4. Notices List: Unread stands out ("New" + tint + bold), Read fades back
    return RefreshIndicator(
      color: tealPrimary,
      onRefresh: controller.loadNotices,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final notice = items[index];
          final isExpanded = state.expandedId == notice.id;
          final isUnread = !notice.isRead;
          final title = isBn ? notice.titleBn : notice.titleEn;
          final body = isBn ? notice.bodyBn : notice.bodyEn;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isUnread ? cardUnreadBg : cardReadBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isUnread
                    ? tealPrimary.withValues(alpha: 0.45)
                    : (isDark
                          ? const Color(0xFF214252)
                          : const Color(0xFFE6EEF2)),
                width: isUnread ? 1.4 : 1.0,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => controller.onNoticeTap(
                notice,
                onSaveFailed: (failed) => showRollbackSnack(
                  'could_not_mark_read'.tr(),
                  () => controller.onNoticeTap(
                    failed.copyWith(isRead: false),
                    onSaveFailed: (_) {},
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              color: isUnread ? primaryText : mutedText,
                              fontSize: 16,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (isUnread)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tealPrimary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'new_badge'.tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          notice.publishedAt,
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 12,
                            fontWeight: isUnread
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isUnread
                                ? tealPrimary.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _categoryLabel(notice.category),
                            style: TextStyle(
                              color: isUnread ? tealPrimary : mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: mutedText,
                        ),
                      ],
                    ),
                    if (isExpanded) ...[
                      const SizedBox(height: 10),
                      Divider(
                        height: 1,
                        color: isDark
                            ? const Color(0xFF284D5F)
                            : const Color(0xFFDCE7EC),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        body,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _categoryLabel(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.classes:
        return 'cat_classes'.tr();
      case NoticeCategory.exams:
        return 'cat_exams'.tr();
      case NoticeCategory.general:
        return 'cat_general'.tr();
    }
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.selectedBg,
    required this.unselectedBg,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final Color selectedBg;
  final Color unselectedBg;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accentColor : unselectedBg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
