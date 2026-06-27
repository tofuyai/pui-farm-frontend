import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../tasks/providers/task_provider.dart';
import '../../tasks/data/task_model.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    await context.read<TaskProvider>().fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.secondarySystemBackground, // Grey background for iOS inset list look
      child: Consumer<TaskProvider>(
        builder: (context, taskProvider, _) {
          final tasks = taskProvider.filteredTasks;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('Daftar Tugas'),
                backgroundColor: AppColors.secondarySystemBackground.withOpacity(0.85),
                border: Border(bottom: BorderSide(color: AppColors.separator.withOpacity(0.3), width: 0.5)),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: const Icon(CupertinoIcons.calendar, size: 24),
                  onPressed: () => _showDatePicker(),
                ),
              ),
              CupertinoSliverRefreshControl(
                onRefresh: _loadTasks,
              ),
              // Filter Section
              SliverToBoxAdapter(
                child: _buildFilters(taskProvider),
              ),
              // Content
              if (taskProvider.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CupertinoActivityIndicator(radius: 16)),
                )
              else if (tasks.isEmpty)
                SliverFillRemaining(
                  child: _buildEmptyState(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return _buildTaskCard(tasks[index], taskProvider);
                      },
                      childCount: tasks.length,
                    ),
                  ),
                ),
                
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters(TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Display
          GestureDetector(
            onTap: () => _showDatePicker(),
            child: Row(
              children: [
                Text(
                  DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(taskProvider.dateFilter),
                  style: AppTextStyles.subheadline(color: AppColors.secondaryLabel).copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(CupertinoIcons.chevron_down, size: 14, color: AppColors.secondaryLabel),
              ],
            ),
          ),
          
          const SizedBox(height: 16),

          // Status Filter
          SizedBox(
            width: double.infinity,
            child: CupertinoSlidingSegmentedControl<String>(
              groupValue: taskProvider.statusFilter,
              backgroundColor: AppColors.tertiarySystemBackground,
              thumbColor: AppColors.systemBackground,
              children: const {
                'all': Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Semua', style: TextStyle(fontSize: 13))),
                'pending': Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Pending', style: TextStyle(fontSize: 13))),
                'accepted': Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Diterima', style: TextStyle(fontSize: 13))),
                'completed': Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Selesai', style: TextStyle(fontSize: 13))),
              },
              onValueChanged: (value) {
                if (value != null) taskProvider.setStatusFilter(value);
              },
            ),
          ),
          
          const SizedBox(height: 16),

          // Type Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCategoryPill(taskProvider, 'all', 'Semua', CupertinoIcons.square_grid_2x2),
                const SizedBox(width: 8),
                _buildCategoryPill(taskProvider, 'pakan', 'Pakan', CupertinoIcons.cube_box),
                const SizedBox(width: 8),
                _buildCategoryPill(taskProvider, 'kebersihan', 'Kebersihan', CupertinoIcons.sparkles),
                const SizedBox(width: 8),
                _buildCategoryPill(taskProvider, 'kesehatan', 'Kesehatan', CupertinoIcons.heart),
                const SizedBox(width: 8),
                _buildCategoryPill(taskProvider, 'vaksin', 'Vaksin', CupertinoIcons.drop),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(TaskProvider provider, String value, String label, IconData icon) {
    final isSelected = provider.typeFilter == value;
    return GestureDetector(
      onTap: () => provider.setTypeFilter(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.systemBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.separator.withOpacity(0.3),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: isSelected ? CupertinoColors.white : AppColors.secondaryLabel),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? CupertinoColors.white : AppColors.label,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(CupertinoIcons.tray, size: 64, color: AppColors.tertiaryLabel),
          const SizedBox(height: 16),
          Text(
            'Tidak Ada Tugas',
            style: AppTextStyles.title2(color: AppColors.secondaryLabel).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task, TaskProvider taskProvider) {
    Color statusColor;
    IconData statusIcon;

    if (task.isCompleted) {
      statusColor = AppColors.success;
      statusIcon = CupertinoIcons.checkmark_circle_fill;
    } else if (task.isAccepted) {
      statusColor = AppColors.info;
      statusIcon = CupertinoIcons.play_circle_fill;
    } else {
      statusColor = AppColors.statusPending;
      statusIcon = CupertinoIcons.time_solid;
    }

    IconData typeIcon;
    switch (task.type.toLowerCase()) {
      case 'pakan': typeIcon = CupertinoIcons.cube_box_fill; break;
      case 'kebersihan': typeIcon = CupertinoIcons.sparkles; break;
      case 'kesehatan': typeIcon = CupertinoIcons.heart_fill; break;
      case 'vaksin': typeIcon = CupertinoIcons.drop_fill; break;
      default: typeIcon = CupertinoIcons.doc_text_fill;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.separator.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(typeIcon, size: 20, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 12),

              // Title and Location
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTextStyles.headline(color: AppColors.label).copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(CupertinoIcons.location_solid, size: 12, color: AppColors.tertiaryLabel),
                        const SizedBox(width: 4),
                        Text(
                          task.cage?.name ?? '-',
                          style: AppTextStyles.subheadline(color: AppColors.secondaryLabel).copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(height: 0.5, color: AppColors.separator.withOpacity(0.3)),
          ),

          // Footer Info (Status & Time)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Time
              Row(
                children: [
                  const Icon(CupertinoIcons.clock, size: 14, color: AppColors.secondaryLabel),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('HH:mm').format(task.scheduledDatetime.toLocal()),
                    style: AppTextStyles.subheadline(color: AppColors.secondaryLabel).copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              
              // Status Badge
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, size: 14, color: statusColor),
                  const SizedBox(width: 4),
                  Text(
                    task.statusLabel,
                    style: AppTextStyles.caption1(color: statusColor).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),

          // Action Buttons
          if (!task.isCompleted) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 10),
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                onPressed: () => _showCompletionSheet(task, taskProvider),
                child: const Text(
                  'Tandai Selesai', 
                  style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w600, fontSize: 15)
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }


  void _showCompletionSheet(Task task, TaskProvider taskProvider) {
    final notesController = TextEditingController();

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.only(top: 16, left: 20, right: 20, bottom: 32),
        decoration: const BoxDecoration(
          color: AppColors.systemBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.separator.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Selesaikan Tugas',
              style: AppTextStyles.title2(color: AppColors.label).copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              task.title,
              style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: AppColors.secondarySystemBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.separator.withOpacity(0.3), width: 0.5),
              ),
              child: CupertinoTextField(
                controller: notesController,
                placeholder: 'Catatan (opsional)',
                maxLines: 3,
                padding: const EdgeInsets.all(12),
                decoration: null,
                style: AppTextStyles.body(color: AppColors.label),
              ),
            ),
            const SizedBox(height: 24),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 14),
              color: AppColors.success,
              borderRadius: BorderRadius.circular(12),
              onPressed: () async {
                Navigator.pop(context);
                final success = await taskProvider.markTaskAsDone(
                  task.id,
                  notes: notesController.text.isNotEmpty ? notesController.text : null,
                );
                if (success && mounted) {
                  _showSuccessToast('Tugas selesai');
                } else if (mounted) {
                  _showErrorToast(taskProvider.errorMessage ?? 'Gagal menyelesaikan tugas');
                }
              },
              child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            ),
            const SizedBox(height: 8),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 14),
              color: AppColors.systemBackground,
              borderRadius: BorderRadius.circular(12),
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker() {
    final taskProvider = context.read<TaskProvider>();
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        decoration: const BoxDecoration(
          color: AppColors.systemBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text('Batal', style: TextStyle(color: AppColors.primary, fontSize: 16)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text('Pilih Tanggal', style: AppTextStyles.headline(color: AppColors.label)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Selesai', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Container(height: 0.5, color: AppColors.separator.withOpacity(0.3)),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: taskProvider.dateFilter,
                maximumDate: DateTime.now().add(const Duration(days: 30)),
                onDateTimeChanged: (date) {
                  taskProvider.setDateFilter(date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessToast(String message) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
        return CupertinoAlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(CupertinoIcons.checkmark_circle_fill, color: AppColors.success, size: 40),
              const SizedBox(height: 12),
              Text(message, style: AppTextStyles.subheadline(color: AppColors.label).copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        );
      },
    );
  }
  void _showErrorToast(String message) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
        return CupertinoAlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(CupertinoIcons.xmark_circle_fill, color: AppColors.error, size: 40),
              const SizedBox(height: 12),
              Text(message, style: AppTextStyles.subheadline(color: AppColors.label).copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        );
      },
    );
  }
}