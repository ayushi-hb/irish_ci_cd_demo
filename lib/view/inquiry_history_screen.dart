import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/provider/inquiry_history_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';

class InquiryHistoryScreen extends StatelessWidget {
  const InquiryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InquiryHistoryProvider()..load(),
      child: const _InquiryHistoryView(),
    );
  }
}

class _InquiryHistoryView extends StatelessWidget {
  const _InquiryHistoryView();

  @override
  Widget build(BuildContext context) {
    final history = context.watch<InquiryHistoryProvider>();
    return Scaffold(
      body: MainImage(
        child: Column(
          children: [
            MainAppbar(title: 'Saved inquiries'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: TextField(
                controller: history.searchController,
                onChanged: history.setSearch,
                decoration: InputDecoration(
                  hintText: 'Search destination or name',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: history.search.isEmpty
                      ? null
                      : IconButton(
                          onPressed: history.clearSearch,
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: ['All', 'Hotels', 'Packages'].map((filter) {
                  final selected = history.filter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) => history.setFilter(filter),
                      selectedColor: AppColors.apppdarkGreenColor,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            10.sbh,
            Expanded(
              child: Builder(
                builder: (context) {
                  if (history.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (history.hasError) {
                    return _ErrorState(onRetry: history.load);
                  }
                  final items = history.items;
                  if (items.isEmpty) {
                    return _EmptyState(
                      hasSearch: history.hasActiveFilter,
                      onClear: history.clearFilters,
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: history.load,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => 12.sbh,
                      itemBuilder: (_, index) => _InquiryCard(
                        item: items[index],
                        onOpen: () => _showDetails(context, items[index]),
                        onDelete: () => _confirmDelete(context, items[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Map<String, dynamic> item,
  ) async {
    final history = context.read<InquiryHistoryProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete saved inquiry?'),
        content: const Text(
          'This removes the saved record from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await history.delete(item);
      if (context.mounted) {
        Services.snackBarSuccess(context, 'Inquiry deleted.');
      }
    } catch (_) {
      if (context.mounted) {
        Services.snackBarError(context, 'Unable to delete inquiry.');
      }
    }
  }

  Future<void> _openPdf(
    BuildContext context,
    Map<String, dynamic> item,
  ) async {
    final path = item['pdf_path']?.toString() ?? '';
    if (path.isEmpty || !await File(path).exists()) {
      if (context.mounted) {
        Services.snackBarError(context, 'Saved PDF is not available.');
      }
      return;
    }
    await OpenFilex.open(path);
  }

  void _showDetails(BuildContext context, Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailsSheet(
        item: item,
        onOpenPdf: () => _openPdf(context, item),
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _InquiryCard({
    required this.item,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isHotel = item['type'] == 'hotel';
    final date = DateTime.tryParse(item['created_at'].toString());
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isHotel ? Icons.hotel_rounded : Icons.luggage_rounded,
                  color: AppColors.apppdarkGreenColor,
                ),
              ),
              14.sbw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.textMbold(),
                    ),
                    4.sbh,
                    Text(
                      item['subtitle']?.toString().isNotEmpty == true
                          ? item['subtitle'].toString()
                          : 'Destination not specified',
                      style: AppTextStyles.textSGrey(),
                    ),
                    7.sbh,
                    Text(
                      date == null
                          ? 'Saved offline'
                          : 'Saved ${DateFormat('dd MMM, hh:mm a').format(date)}',
                      style: AppTextStyles.textSGrey(),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    onDelete();
                  } else {
                    onOpen();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'details', child: Text('Details')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailsSheet extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onOpenPdf;

  const _DetailsSheet({required this.item, required this.onOpenPdf});

  @override
  Widget build(BuildContext context) {
    final fields = item.entries
        .where((entry) =>
            !['id', 'type', 'title', 'subtitle', 'photos', 'pdf_path']
                .contains(entry.key) &&
            entry.value != null &&
            entry.value.toString().isNotEmpty)
        .toList();
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          10.sbh,
          Container(
            width: 42,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          16.sbh,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item['title'].toString(),
                    style: AppTextStyles.textXLBoldGreen(),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                for (final field in fields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _label(field.key),
                          style: AppTextStyles.textSGrey(),
                        ),
                        3.sbh,
                        Text(
                          field.value.toString(),
                          style: AppTextStyles.textM(),
                        ),
                      ],
                    ),
                  ),
                FilledButton.icon(
                  onPressed: onOpenPdf,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Open saved PDF'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _label(String key) {
    return key
        .split('_')
        .map((part) =>
            part.isEmpty ? '' : '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasSearch;
  final VoidCallback onClear;

  const _EmptyState({required this.hasSearch, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined,
                size: 58, color: AppColors.apppdarkGreenColor),
            16.sbh,
            Text(
              hasSearch ? 'No matching inquiries' : 'No saved inquiries yet',
              style: AppTextStyles.textMbold(),
            ),
            8.sbh,
            Text(
              hasSearch
                  ? 'Try another search or clear the filters.'
                  : 'Create a hotel or package inquiry to save it offline.',
              textAlign: TextAlign.center,
              style: AppTextStyles.textSGrey(),
            ),
            if (hasSearch) ...[
              16.sbh,
              TextButton(
                  onPressed: onClear, child: const Text('Clear filters')),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48),
          12.sbh,
          const Text('Unable to load saved inquiries'),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
