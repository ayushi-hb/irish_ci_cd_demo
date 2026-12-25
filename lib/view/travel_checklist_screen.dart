import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/custom_widget/outfit_mood_board_card.dart';
import 'package:irish_holiday/provider/checklist_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:provider/provider.dart';

class TravelChecklistScreen extends StatelessWidget {
  const TravelChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChecklistProvider()..load(),
      child: const _TravelChecklistView(),
    );
  }
}

class _TravelChecklistView extends StatelessWidget {
  const _TravelChecklistView();

  Future<void> _addItem(BuildContext context) async {
    final added = await context.read<ChecklistProvider>().addItem();
    if (!added && context.mounted) {
      Services.snackBarError(context, 'Enter a checklist item.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final checklist = context.watch<ChecklistProvider>();
    return Scaffold(
      body: MainImage(
        child: Column(
          children: [
            MainAppbar(title: 'Smart travel checklist'),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: checklist.itemController,
                      focusNode: checklist.itemFocusNode,
                      onSubmitted: (_) => _addItem(context),
                      decoration: InputDecoration(
                        hintText: 'Add passport, charger, tickets...',
                        prefixIcon: Icon(Icons.add_task_rounded),
                      ),
                    ),
                  ),
                  10.sbw,
                  IconButton.filled(
                    onPressed: () => _addItem(context),
                    icon: Icon(Icons.add_rounded),
                    tooltip: 'Add item',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.apppdarkGreenColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.all(15),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (checklist.loading) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (checklist.isEmpty) {
                    return _EmptyChecklist(
                      onAdd: checklist.itemFocusNode.requestFocus,
                    );
                  }
                  final destinations = checklist.destinations;
                  final visibleItems = checklist.visibleItems;
                  final completed = checklist.completedCount;
                  final profile = checklist.activeProfile;
                  final progress = visibleItems.isEmpty
                      ? 0.0
                      : completed / visibleItems.length;
                  return RefreshIndicator(
                    onRefresh: checklist.load,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        Container(
                          padding: EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '$completed of ${visibleItems.length} ready',
                                      style: AppTextStyles.textMbold(),
                                    ),
                                  ),
                                  if (completed > 0)
                                    TextButton(
                                      onPressed: checklist.clearCompleted,
                                      child: Text('Clear completed'),
                                    ),
                                ],
                              ),
                              10.sbh,
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 8,
                                  backgroundColor: AppColors.softGreen,
                                  color: AppColors.apppLightGreenColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        16.sbh,
                        if (destinations.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final destination in [
                                ChecklistProvider.allDestinations,
                                ...destinations,
                              ])
                                ChoiceChip(
                                  label: Text(destination),
                                  selected: checklist.destinationFilter ==
                                      destination,
                                  onSelected: (_) =>
                                      checklist.selectDestination(destination),
                                  selectedColor: AppColors.apppdarkGreenColor,
                                  labelStyle: TextStyle(
                                    color: checklist.destinationFilter ==
                                            destination
                                        ? Colors.white
                                        : AppColors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  side: BorderSide.none,
                                ),
                            ],
                          ),
                        16.sbh,
                        if (profile != null) ...[
                          OutfitMoodBoardCard(
                            destination: profile['destination'].toString(),
                            gender: profile['gender'].toString(),
                            age: profile['age'] as int,
                          ),
                          16.sbh,
                        ],
                        for (final item in visibleItems)
                          _ChecklistTile(
                            item: item,
                            onToggle: (value) =>
                                checklist.toggleItem(item['id'] as int, value),
                            onDelete: () =>
                                checklist.deleteItem(item['id'] as int),
                          ),
                      ],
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
}

class _ChecklistTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  _ChecklistTile({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final completed = item['completed'] == 1;
    final destination = item['destination']?.toString() ?? 'General';
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: CheckboxListTile(
          value: completed,
          onChanged: (value) => onToggle(value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppColors.apppdarkGreenColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: AppColors.line),
          ),
          title: Text(
            item['title'].toString(),
            style: TextStyle(
              decoration: completed ? TextDecoration.lineThrough : null,
              color: completed ? AppColors.grey : AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            'For $destination${item['reason']?.toString().isNotEmpty == true ? ' • ${item['reason']}' : ''}',
            style: AppTextStyles.textSGrey(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          secondary: IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete',
          ),
        ),
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  final VoidCallback onAdd;

  _EmptyChecklist({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist_rounded,
              size: 64,
              color: AppColors.apppdarkGreenColor,
            ),
            16.sbh,
            Text('Your trip checklist is empty',
                style: AppTextStyles.textMbold()),
            8.sbh,
            Text(
              'Add items such as passport, tickets, charger, medicines or camera.',
              textAlign: TextAlign.center,
              style: AppTextStyles.textSGrey(),
            ),
            18.sbh,
            FilledButton.icon(
              onPressed: onAdd,
              icon: Icon(Icons.add_rounded),
              label: Text('Add first item'),
            ),
          ],
        ),
      ),
    );
  }
}
