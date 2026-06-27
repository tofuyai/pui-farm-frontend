import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show CircularProgressIndicator;
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../auth/providers/auth_provider.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _dashboardData;
  Map<String, dynamic>? _productionChart;

  String _selectedPeriod = 'weekly';
  String _selectedChartType = 'bar';

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final response = await apiService.get('/admin/dashboard?period=$_selectedPeriod');
      if (response.data['success'] == true) {
        setState(() {
          _dashboardData = response.data['data'];
          _productionChart = _dashboardData?['production_chart'];
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch dashboard: $e');
    }

    setState(() => _isLoading = false);
  }

  Future<void> _handleLogout() async {
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Batal'),
            onPressed: () => Navigator.pop(context, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Keluar'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      // Cukup panggil logout — Consumer<AuthProvider> di main.dart
      // akan otomatis redirect ke LoginPage saat isAuthenticated = false
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Dashboard Admin'),
        backgroundColor: AppColors.systemBackground.withOpacity(0.9),
        border: null,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {},
          child: const Icon(CupertinoIcons.person_circle_fill, size: 28),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _handleLogout,
          child: const Icon(CupertinoIcons.square_arrow_right),
        ),
      ),
      child: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  CupertinoSliverRefreshControl(
                    onRefresh: _fetchDashboardData,
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildWelcomeHeader(),
                          const SizedBox(height: 24),
                          _buildWeeklyProductionChart(),
                          const SizedBox(height: 24),
                          _buildTaskRatioSection(),
                          const SizedBox(height: 24),
                          _buildHealthStatusSection(),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildWelcomeHeader() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Selamat Pagi';
    } else if (hour < 17) {
      greeting = 'Selamat Siang';
    } else {
      greeting = 'Selamat Malam';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: CupertinoColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Center(
              child: Icon(CupertinoIcons.chart_bar_alt_fill, size: 32, color: CupertinoColors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, Admin!',
                  style: AppTextStyles.title2(color: CupertinoColors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
                  style: AppTextStyles.subheadline(
                    color: CupertinoColors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyProductionChart() {
    // Guard: jangan render chart jika data belum siap (cegah type error)
    if (_productionChart == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.systemBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.separator, width: 0.5),
        ),
        child: const SizedBox(
          height: 200,
          child: Center(child: CupertinoActivityIndicator()),
        ),
      );
    }

    final labels = List<String>.from(_productionChart!['labels'] ?? []);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.separator, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Produksi Telur',
                  style: AppTextStyles.headline(color: AppColors.label),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Hari ini: ${_dashboardData?['egg_production_today'] ?? 0}',
                  style: AppTextStyles.caption1(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Period Selector
          SizedBox(
            width: double.infinity,
            child: CupertinoSegmentedControl<String>(
              groupValue: _selectedPeriod,
              selectedColor: AppColors.primary,
              borderColor: AppColors.primary,
              pressedColor: AppColors.primary.withOpacity(0.2),
              children: const {
                'weekly': Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('7 Hari', style: TextStyle(fontSize: 12))),
                'fortnightly': Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('14 Hari', style: TextStyle(fontSize: 12))),
                'monthly': Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('30 Hari', style: TextStyle(fontSize: 12))),
              },
              onValueChanged: (value) {
                setState(() => _selectedPeriod = value);
                _fetchDashboardData();
              },
            ),
          ),
          const SizedBox(height: 12),
          // Chart Type Selector
          SizedBox(
            width: double.infinity,
            child: CupertinoSegmentedControl<String>(
              groupValue: _selectedChartType,
              selectedColor: AppColors.secondaryLabel,
              borderColor: AppColors.secondaryLabel,
              pressedColor: AppColors.secondaryLabel.withOpacity(0.2),
              children: const {
                'bar': Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('Bar', style: TextStyle(fontSize: 12))),
                'line': Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('Line', style: TextStyle(fontSize: 12))),
                'area': Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('Area', style: TextStyle(fontSize: 12))),
              },
              onValueChanged: (value) {
                setState(() => _selectedChartType = value);
              },
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: labels.isEmpty
                ? _buildEmptyChartPlaceholder()
                : _selectedChartType == 'bar'
                    ? _buildBarChart()
                    : _buildLineChart(isArea: _selectedChartType == 'area'),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    final labels = List<String>.from(_productionChart?['labels'] ?? []);
    final data = (_productionChart?['data'] as List? ?? []).map((e) => num.tryParse(e.toString()) ?? 0).toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: _getMaxProduction() * 1.2,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.label,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()} telur\n${labels[group.x.toInt()]}',
                AppTextStyles.caption1(color: CupertinoColors.white),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < 0 || value.toInt() >= labels.length) return const SizedBox();
                // Show fewer labels if too many days
                if (labels.length > 14 && value.toInt() % 3 != 0) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    labels[value.toInt()],
                    style: AppTextStyles.caption2(color: AppColors.secondaryLabel),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barGroups: List.generate(data.length, (index) {
          final isToday = index == data.length - 1;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data[index].toDouble(),
                color: isToday ? AppColors.primary : AppColors.primary.withOpacity(0.5),
                width: labels.length > 14 ? 8 : 16,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLineChart({required bool isArea}) {
    final labels = List<String>.from(_productionChart?['labels'] ?? []);
    final data = (_productionChart?['data'] as List? ?? []).map((e) => num.tryParse(e.toString()) ?? 0).toList();

    List<FlSpot> spots = [];
    for (int i = 0; i < data.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[i].toDouble()));
    }

    return LineChart(
      LineChartData(
        maxY: _getMaxProduction() * 1.2,
        minY: 0,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.label,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${spot.y.toInt()} telur\n${labels[spot.x.toInt()]}',
                  AppTextStyles.caption1(color: CupertinoColors.white),
                );
              }).toList();
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: _getMaxProduction() > 0 ? (_getMaxProduction() / 4) : 10,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: AppColors.separator.withOpacity(0.5), strokeWidth: 1);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < 0 || value.toInt() >= labels.length) return const SizedBox();
                if (labels.length > 14 && value.toInt() % 3 != 0) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    labels[value.toInt()],
                    style: AppTextStyles.caption2(color: AppColors.secondaryLabel),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: isArea,
              color: AppColors.primary.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  double _getMaxProduction() {
    final data = (_productionChart?['data'] as List? ?? []).map((e) => num.tryParse(e.toString()) ?? 0).toList();
    if (data.isEmpty) return 100;
    num max = 0;
    for (var val in data) {
      if (val > max) max = val;
    }
    return max.toDouble() == 0 ? 100 : max.toDouble();
  }

  Widget _buildEmptyChartPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            CupertinoIcons.chart_bar,
            size: 48,
            color: AppColors.tertiaryLabel,
          ),
          const SizedBox(height: 8),
          Text(
            'Grafik produksi telur',
            style: AppTextStyles.subheadline(color: AppColors.tertiaryLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskRatioSection() {
    final totalTasks = _dashboardData?['total_tasks_today'] as int? ?? 0;
    final completedTasks = _dashboardData?['completed_tasks'] as int? ?? 0;
    final pendingTasks = _dashboardData?['pending_tasks'] as int? ?? 0;
    final ratio = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.separator, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rasio Tugas Karyawan',
            style: AppTextStyles.headline(color: AppColors.label),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 10,
                        backgroundColor: AppColors.tertiaryLabel.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.success,
                        ),
                      ),
                    ),
                    Text(
                      '${(ratio * 100).toInt()}%',
                      style: AppTextStyles.title3(color: AppColors.label),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatRow(
                      'Total Tugas',
                      totalTasks.toString(),
                      AppColors.info,
                    ),
                    const SizedBox(height: 8),
                    _buildStatRow(
                      'Selesai',
                      completedTasks.toString(),
                      AppColors.success,
                    ),
                    const SizedBox(height: 8),
                    _buildStatRow(
                      'Pending',
                      pendingTasks.toString(),
                      AppColors.warning,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.headline(color: AppColors.label),
        ),
      ],
    );
  }

  Widget _buildHealthStatusSection() {
    final sickBirds = _dashboardData?['sick_birds_count'] as int? ?? 0;
    final deadBirds = _dashboardData?['dead_birds_count'] as int? ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.separator, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // FIX: Wrapped with Expanded to prevent RenderFlex overflow!
              Expanded(
                child: Text(
                  'Status Kesehatan Burung',
                  style: AppTextStyles.headline(color: AppColors.label),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (sickBirds > 0 || deadBirds > 0)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.exclamationmark_triangle_fill,
                        color: AppColors.error,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Perlu Perhatian',
                        style: AppTextStyles.caption1(color: AppColors.error),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildHealthCard(
                  'Sakit',
                  sickBirds.toString(),
                  CupertinoIcons.heart_fill,
                  AppColors.warning,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildHealthCard(
                  'Mati',
                  deadBirds.toString(),
                  CupertinoIcons.xmark_circle_fill,
                  AppColors.error,
                ),
              ),
            ],
          ),
          if (sickBirds == 0 && deadBirds == 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    color: AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Semua burung dalam kondisi sehat hari ini',
                      style: AppTextStyles.subheadline(color: AppColors.success),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHealthCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.numberMedium(color: color),
          ),
          Text(
            label,
            style: AppTextStyles.caption1(color: AppColors.secondaryLabel),
          ),
        ],
      ),
    );
  }
}