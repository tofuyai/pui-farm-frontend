import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show LinearProgressIndicator;
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../tasks/providers/task_provider.dart';
import 'telur_page.dart';
import 'health_report_page.dart';

class EmployeeDashboardPage extends StatefulWidget {
  const EmployeeDashboardPage({super.key});

  @override
  State<EmployeeDashboardPage> createState() => _EmployeeDashboardPageState();
}

class _EmployeeDashboardPageState extends State<EmployeeDashboardPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _dashboardData;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final response = await apiService.get('/karyawan/dashboard');
      if (response.data['success'] == true) {
        setState(() {
          _dashboardData = response.data['data'];
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch dashboard: $e');
    }

    // Also fetch tasks for progress (run independently of dashboard API)
    if (mounted) {
      await context.read<TaskProvider>().fetchTasks();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    return 'Selamat Sore';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.user?.name ?? 'Karyawan';

    return CupertinoPageScaffold(
      backgroundColor: AppColors.secondarySystemBackground, // Clean grey background for iOS
      child: _isLoading
          ? const Center(child: CupertinoActivityIndicator(radius: 16))
          : SafeArea(
              bottom: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  CupertinoSliverRefreshControl(
                    onRefresh: _fetchDashboardData,
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          _buildGreetingHeader(userName),

                          const SizedBox(height: 24),

                          // Task Progress Card
                          _buildTaskProgressCard(),

                          const SizedBox(height: 24),

                          // Personal Stats
                          _buildPersonalStats(),

                          const SizedBox(height: 24),

                          // Quick Actions
                          _buildQuickActions(),

                          const SizedBox(height: 24),

                          // Pending Tasks List
                          _buildPendingTasks(),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildGreetingHeader(String userName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: CupertinoColors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                userName.isNotEmpty ? userName[0].toUpperCase() : 'K',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_getGreeting()},',
                  style: AppTextStyles.subheadline(
                    color: CupertinoColors.white.withOpacity(0.9),
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  userName,
                  style: AppTextStyles.title2(color: CupertinoColors.white).copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          const Icon(CupertinoIcons.building_2_fill, color: CupertinoColors.white, size: 36),
        ],
      ),
    );
  }

  Widget _buildTaskProgressCard() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        final totalTasks = taskProvider.totalTasksToday;
        final completedTasks = taskProvider.tasks
            .where((t) => t.isCompleted)
            .where((t) {
              final taskLocal = t.scheduledDatetime.toLocal();
              final taskDate = DateTime(
                taskLocal.year,
                taskLocal.month,
                taskLocal.day,
              );
              final today = DateTime.now();
              final todayDate = DateTime(today.year, today.month, today.day);
              return taskDate == todayDate;
            })
            .length;

        final progress = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'TUGAS HARI INI',
                style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(letterSpacing: 0.5),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.systemBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.separator.withOpacity(0.3), width: 0.5),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Penyelesaian',
                        style: AppTextStyles.headline(color: AppColors.label),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$completedTasks / $totalTasks',
                          style: AppTextStyles.subheadline(color: AppColors.primary).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Progress Bar instead of circular for a cleaner look
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 12,
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.tertiarySystemBackground,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 1.0 ? AppColors.success : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progress',
                        style: AppTextStyles.caption1(color: AppColors.secondaryLabel),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  if (progress >= 1.0 && totalTasks > 0) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.checkmark_seal_fill, color: AppColors.success, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Semua tugas telah selesai!',
                            style: AppTextStyles.subheadline(color: AppColors.success).copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPersonalStats() {
    final totalEggs = _dashboardData?['total_produksi_telur_7_hari'] as int? ?? 0;
    
    // Parse health stats
    final healthStats = _dashboardData?['health_stats'] as Map<String, dynamic>? ?? {};
    final totalSehat = healthStats['sehat'] as int? ?? 0;
    final totalSakit = healthStats['sakit'] as int? ?? 0;
    final healthLabel = totalSakit > 0 ? '$totalSakit Sakit' : '$totalSehat Sehat';
    final healthColor = totalSakit > 0 ? AppColors.error : AppColors.success;
    final healthIcon = totalSakit > 0 ? CupertinoIcons.bandage_fill : CupertinoIcons.heart_fill;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'STATISTIK PRIBADI',
            style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(letterSpacing: 0.5),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Produksi\n(7 Hari)',
                totalEggs.toString(),
                CupertinoIcons.circle_grid_hex_fill,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Kondisi\nKesehatan',
                healthLabel,
                healthIcon,
                healthColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.separator.withOpacity(0.3), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.label,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.subheadline(color: AppColors.secondaryLabel).copyWith(fontSize: 13),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'AKSI CEPAT',
            style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(letterSpacing: 0.5),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.systemBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.separator.withOpacity(0.3), width: 0.5),
          ),
          child: Column(
            children: [
              _buildActionRow(
                'Catat Produksi',
                CupertinoIcons.plus_square_fill_on_square_fill,
                AppColors.secondary,
                () => _showActionSheet('catat_produksi'),
                showBorder: true,
              ),
              _buildActionRow(
                'Lapor Kesehatan',
                CupertinoIcons.bandage_fill,
                AppColors.error,
                () => _showActionSheet('lapor_kesehatan'),
                showBorder: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow(String label, IconData icon, Color color, VoidCallback onTap, {required bool showBorder}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: showBorder
              ? Border(bottom: BorderSide(color: AppColors.separator.withOpacity(0.3), width: 0.5))
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body(color: AppColors.label),
              ),
            ),
            const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.tertiaryLabel),
          ],
        ),
      ),
    );
  }

  void _showActionSheet(String action) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(
          action == 'catat_produksi'
              ? 'Catat Produksi Telur'
              : 'Lapor Kesehatan Burung',
        ),
        message: const Text('Pilih waktu untuk input data laporan'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              if (action == 'catat_produksi') {
                Navigator.of(context, rootNavigator: true).push(
                  CupertinoPageRoute(builder: (_) => const TelurPage()), // Assuming TelurPage is exported properly
                );
              } else {
                Navigator.of(context, rootNavigator: true).push(
                  CupertinoPageRoute(builder: (_) => const HealthReportPage()),
                );
              }
            },
            child: const Text('Input Untuk Hari Ini'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showDatePicker(action);
            },
            child: const Text('Pilih Tanggal Lain'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
      ),
    );
  }

  void _showDatePicker(String action) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: AppColors.systemBackground,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text('Batal', style: TextStyle(color: AppColors.error)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Lanjut', style: TextStyle(fontWeight: FontWeight.w600)),
                    onPressed: () {
                      Navigator.pop(context);
                      // Handle date selection
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: DateTime.now(),
                maximumDate: DateTime.now(),
                onDateTimeChanged: (_) {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTasks() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        final pendingTasks = taskProvider.tasks.where((t) => t.isPending).take(3).toList();

        if (pendingTasks.isEmpty) {
          return const SizedBox.shrink(); // Hide section if no pending tasks
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TUGAS PENDING',
                    style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(letterSpacing: 0.5),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Navigate to tasks tab
                    },
                    child: Text(
                      'Lihat Semua',
                      style: AppTextStyles.caption1(color: AppColors.primary).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.systemBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.separator.withOpacity(0.3), width: 0.5),
              ),
              child: Column(
                children: pendingTasks.asMap().entries.map((entry) {
                  final index = entry.key;
                  final task = entry.value;
                  final isLast = index == pendingTasks.length - 1;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(bottom: BorderSide(color: AppColors.separator.withOpacity(0.3), width: 0.5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(CupertinoIcons.clock_fill, color: AppColors.warning, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: AppTextStyles.body(color: AppColors.label).copyWith(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${task.type} • ${task.cage?.name ?? "Tanpa Kandang"}',
                                style: AppTextStyles.caption1(color: AppColors.secondaryLabel),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}