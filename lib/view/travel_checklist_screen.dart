import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/custom_widget/outfit_mood_board_card.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';

class TravelChecklistScreen extends StatefulWidget {
  TravelChecklistScreen({super.key});

  @override
  State<TravelChecklistScreen> createState() => _TravelChecklistScreenState();
}

class _TravelChecklistScreenState extends State<TravelChecklistScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late Future<List<Map<String, dynamic>>> _itemsFuture;
  List<Map<String, dynamic>> _profiles = [];
  String _destinationFilter = 'All';
  String _currentDestination = 'General';

  @override
  void initState() {
    super.initState();
    _reload();
    _loadCurrentDestination();
    _loadProfiles();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _reload() {
    _itemsFuture = LocalDatabase.instance.getChecklist();
  }

  Future<void> _loadCurrentDestination() async {
    final plan = await LocalDatabase.instance.getTripPlan();
    if (!mounted) {
      return;
    }
    setState(() {
      _currentDestination =
          plan?['destination']?.toString().trim().isNotEmpty == true
              ? plan!['destination'].toString()
              : 'General';
    });
  }

  Future<void> _loadProfiles() async {
    final profiles = await LocalDatabase.instance.getChecklistProfiles();
    if (mounted) {
      setState(() => _profiles = profiles);
    }
  }

  /// Profile of the selected destination, or the newest one under "All".
  Map<String, dynamic>? _activeProfile(List<String> destinations) {
    for (final profile in _profiles) {
      final destination = profile['destination'];
      if (_destinationFilter == 'All'
          ? destinations.contains(destination)
          : destination == _destinationFilter) {
        return profile;
      }
    }
    return null;
  }

  Future<void> _refresh() async {
    setState(_reload);
    await _itemsFuture;
  }

  Future<void> _addItem() async {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      Services.snackBarError(context, 'Enter a checklist item.');
      return;
    }
    await LocalDatabase.instance.addChecklistItem(
      title,
      destination: _currentDestination,
    );
    _controller.clear();
    await _refresh();
  }

  Future<void> _clearCompleted() async {
    await LocalDatabase.instance.clearCompletedChecklist(
      destination: _destinationFilter,
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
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
                      controller: _controller,
                      focusNode: _focusNode,
                      onSubmitted: (_) => _addItem(),
                      decoration: InputDecoration(
                        hintText: 'Add passport, charger, tickets...',
                        prefixIcon: Icon(Icons.add_task_rounded),
                      ),
                    ),
                  ),
                  10.sbw,
                  IconButton.filled(
                    onPressed: _addItem,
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
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _itemsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return _EmptyChecklist(
                      onAdd: () => _focusNode.requestFocus(),
                    );
                  }
                  final destinations = items
                      .map((item) => item['destination'].toString())
                      .toSet()
                      .toList()
                    ..sort();
                  final visibleItems = _destinationFilter == 'All'
                      ? items
                      : items
                          .where(
                            (item) => item['destination'] == _destinationFilter,
                          )
                          .toList();
                  final profile = _activeProfile(destinations);
                  final completed = visibleItems
                      .where((item) => item['completed'] == 1)
                      .length;
                  final progress = visibleItems.isEmpty
                      ? 0.0
                      : completed / visibleItems.length;
                  return RefreshIndicator(
                    onRefresh: _refresh,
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
                                      onPressed: _clearCompleted,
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
                                'All',
                                ...destinations,
                              ])
                                ChoiceChip(
                                  label: Text(destination),
                                  selected: _destinationFilter == destination,
                                  onSelected: (_) => setState(
                                    () => _destinationFilter = destination,
                                  ),
                                  selectedColor: AppColors.apppdarkGreenColor,
                                  labelStyle: TextStyle(
                                    color: _destinationFilter == destination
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
                            onToggle: (value) async {
                              await LocalDatabase.instance.toggleChecklistItem(
                                item['id'] as int,
                                value,
                              );
                              await _refresh();
                            },
                            onDelete: () async {
                              await LocalDatabase.instance
                                  .deleteChecklistItem(item['id'] as int);
                              await _refresh();
                            },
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
