import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../health/providers/health_provider.dart';
import '../../health/data/health_record_model.dart';

class HealthReportPage extends StatefulWidget {
  final HealthRecord? editRecord;
  const HealthReportPage({super.key, this.editRecord});

  @override
  State<HealthReportPage> createState() => _HealthReportPageState();
}

class _HealthReportPageState extends State<HealthReportPage> {
  int _selectedSegment = 0;
  HealthRecord? _editingRecord;

  @override
  void initState() {
    super.initState();
    _editingRecord = widget.editRecord;
    if (_editingRecord != null) {
      _selectedSegment = 0;
    }
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<HealthProvider>();
    await provider.fetchRecords();
    await provider.fetchFormOptions();
  }

  void _startEditing(HealthRecord record) {
    setState(() {
      _editingRecord = record;
      _selectedSegment = 0;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingRecord = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        middle: Text(_editingRecord != null ? 'Edit Laporan Kesehatan' : 'Lapor Kesehatan'),
        backgroundColor: AppColors.systemBackground.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(
            color: AppColors.separator,
            width: 0.5,
          ),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Segmented Control (only show if not editing, to focus user on edit task)
            if (_editingRecord == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<int>(
                    groupValue: _selectedSegment,
                    children: const {
                      0: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: Text('Input Baru', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      1: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: Text('Riwayat', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    },
                    onValueChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedSegment = value);
                      }
                    },
                  ),
                ),
              ),

            // Content
            Expanded(
              child: _selectedSegment == 0
                  ? _HealthReportForm(
                      editingRecord: _editingRecord,
                      onCancelEdit: _cancelEditing,
                      onSuccess: () {
                        setState(() {
                          _editingRecord = null;
                          _selectedSegment = 1; // switch to history
                        });
                        context.read<HealthProvider>().fetchRecords();
                      },
                    )
                  : _HealthReportHistory(
                      onEdit: _startEditing,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthReportForm extends StatefulWidget {
  final HealthRecord? editingRecord;
  final VoidCallback? onCancelEdit;
  final VoidCallback onSuccess;

  const _HealthReportForm({
    this.editingRecord,
    this.onCancelEdit,
    required this.onSuccess,
  });

  @override
  State<_HealthReportForm> createState() => _HealthReportFormState();
}

class _HealthReportFormState extends State<_HealthReportForm> {
  int? _selectedBirdId;
  int? _selectedCageId;
  String _selectedCondition = 'sakit'; // sakit, cedera, mati
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void didUpdateWidget(covariant _HealthReportForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editingRecord != oldWidget.editingRecord) {
      _initializeForm();
    }
  }

  void _initializeForm() {
    if (widget.editingRecord != null) {
      final rec = widget.editingRecord!;
      _selectedBirdId = rec.birdId;
      _selectedCageId = rec.cageId;
      _selectedCondition = rec.condition;
      _notesController.text = rec.notes ?? '';
    } else {
      _selectedBirdId = null;
      _selectedCageId = null;
      _selectedCondition = 'sakit';
      _notesController.clear();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedBirdId == null) {
      _showAlert('Pilih burung terlebih dahulu');
      return;
    }
    if (_selectedCageId == null) {
      _showAlert('Pilih kandang terlebih dahulu');
      return;
    }
    if (_notesController.text.trim().isEmpty) {
      _showAlert('Detail keluhan harus diisi');
      return;
    }

    setState(() => _isSubmitting = true);

    final provider = context.read<HealthProvider>();
    bool success;

    if (widget.editingRecord != null) {
      success = await provider.updateRecord(
        id: widget.editingRecord!.id,
        birdId: _selectedBirdId!,
        cageId: _selectedCageId!,
        condition: _selectedCondition,
        notes: _notesController.text.trim(),
      );
    } else {
      success = await provider.addRecord(
        birdId: _selectedBirdId!,
        cageId: _selectedCageId!,
        condition: _selectedCondition,
        notes: _notesController.text.trim(),
      );
    }

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      _showSuccessDialog();
    } else if (mounted) {
      _showAlert(provider.errorMessage ?? 'Gagal menyimpan laporan');
    }
  }

  void _showSuccessDialog() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.checkmark_circle_fill,
              color: AppColors.success,
              size: 22,
            ),
            const SizedBox(width: 8),
            const Text('Berhasil'),
          ],
        ),
        content: Text(widget.editingRecord != null
            ? 'Laporan kesehatan berhasil diperbarui!'
            : 'Laporan kesehatan berhasil dikirim!'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('OK'),
            onPressed: () {
              Navigator.pop(context);
              widget.onSuccess();
            },
          ),
        ],
      ),
    );
  }

  void _showAlert(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Peringatan'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showBirdPicker(List<Map<String, dynamic>> birds) {
    if (birds.isEmpty) {
      _showAlert('Tidak ada data burung aktif');
      return;
    }

    int initialIndex = 0;
    if (_selectedBirdId != null) {
      final index = birds.indexWhere((b) => b['id'] == _selectedBirdId);
      if (index != -1) initialIndex = index;
    } else {
      // pre-select first bird
      _selectedBirdId = birds[0]['id'];
      // auto-fill cage
      final cage = birds[0]['cage'] as Map<String, dynamic>?;
      if (cage != null) {
        _selectedCageId = cage['id'] as int?;
      }
    }

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 280,
        color: AppColors.systemBackground,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.separator, width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Batal'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CupertinoButton(
                    child: const Text('Pilih', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                scrollController: FixedExtentScrollController(initialItem: initialIndex),
                itemExtent: 44,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedBirdId = birds[index]['id'] as int?;
                    final cage = birds[index]['cage'] as Map<String, dynamic>?;
                    if (cage != null) {
                      _selectedCageId = cage['id'] as int?;
                    }
                  });
                },
                children: birds.map((bird) {
                  final cageName = bird['cage']?['name'] as String? ?? 'Kandang';
                  return Center(
                    child: Text(
                      '${bird['code']} ($cageName)',
                      style: AppTextStyles.body(color: AppColors.label),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCagePicker(List<Map<String, dynamic>> cages) {
    if (cages.isEmpty) {
      _showAlert('Tidak ada data kandang');
      return;
    }

    int initialIndex = 0;
    if (_selectedCageId != null) {
      final index = cages.indexWhere((c) => c['id'] == _selectedCageId);
      if (index != -1) initialIndex = index;
    } else {
      _selectedCageId = cages[0]['id'] as int?;
    }

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 280,
        color: AppColors.systemBackground,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.separator, width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Batal'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CupertinoButton(
                    child: const Text('Pilih', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                scrollController: FixedExtentScrollController(initialItem: initialIndex),
                itemExtent: 44,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedCageId = cages[index]['id'] as int?;
                  });
                },
                children: cages.map((cage) {
                  return Center(
                    child: Text(
                      cage['name'] as String? ?? '',
                      style: AppTextStyles.body(color: AppColors.label),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConditionPicker() {
    final conditions = [
      {'value': 'sakit', 'label': 'Sakit'},
      {'value': 'cedera', 'label': 'Cedera'},
      {'value': 'mati', 'label': 'Mati'},
    ];

    int initialIndex = conditions.indexWhere((c) => c['value'] == _selectedCondition);
    if (initialIndex == -1) initialIndex = 0;

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: AppColors.systemBackground,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.separator, width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Batal'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CupertinoButton(
                    child: const Text('Pilih', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                scrollController: FixedExtentScrollController(initialItem: initialIndex),
                itemExtent: 44,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedCondition = conditions[index]['value']!;
                  });
                },
                children: conditions.map((cond) {
                  return Center(
                    child: Text(
                      cond['label']!,
                      style: AppTextStyles.body(color: AppColors.label),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, provider, _) {
        if (provider.isOptionsLoading) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final activeBirds = provider.birds;
        final allCages = provider.cages;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Label
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.systemBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.separator, width: 0.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        CupertinoIcons.heart_fill,
                        color: AppColors.error,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.editingRecord != null ? 'Edit Laporan Kesehatan Burung' : 'Lapor Kesehatan Burung',
                            style: AppTextStyles.headline(color: AppColors.label),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Kirim data kondisi burung yang membutuhkan penanganan',
                            style: AppTextStyles.caption1(color: AppColors.secondaryLabel),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Form fields
              _buildFormField(
                label: 'PILIH BURUNG (KODE)',
                child: GestureDetector(
                  onTap: () => _showBirdPicker(activeBirds),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.systemBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.separator, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedBirdId != null
                                ? activeBirds.firstWhere(
                                    (b) => b['id'] == _selectedBirdId,
                                    orElse: () => {'code': 'Pilih Burung'},
                                  )['code'] as String
                                : 'Pilih Burung',
                            style: AppTextStyles.body(
                              color: _selectedBirdId != null ? AppColors.label : AppColors.tertiaryLabel,
                            ),
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_down,
                          size: 16,
                          color: AppColors.tertiaryLabel,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              _buildFormField(
                label: 'PILIH KANDANG',
                child: GestureDetector(
                  onTap: () => _showCagePicker(allCages),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.systemBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.separator, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedCageId != null
                                ? allCages.firstWhere(
                                    (c) => c['id'] == _selectedCageId,
                                    orElse: () => {'name': 'Pilih Kandang'},
                                  )['name'] as String
                                : 'Pilih Kandang',
                            style: AppTextStyles.body(
                              color: _selectedCageId != null ? AppColors.label : AppColors.tertiaryLabel,
                            ),
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_down,
                          size: 16,
                          color: AppColors.tertiaryLabel,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              _buildFormField(
                label: 'KONDISI',
                child: GestureDetector(
                  onTap: _showConditionPicker,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.systemBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.separator, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedCondition.toUpperCase(),
                            style: AppTextStyles.body(
                              color: AppColors.label,
                            ).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_down,
                          size: 16,
                          color: AppColors.tertiaryLabel,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              _buildFormField(
                label: 'DETAIL KELUHAN / GEJALA',
                child: CupertinoTextField(
                  controller: _notesController,
                  placeholder: 'Jelaskan kondisi klinis burung secara detail...',
                  maxLines: 4,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.systemBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.separator, width: 0.5),
                  ),
                  style: AppTextStyles.body(color: AppColors.label),
                  placeholderStyle: AppTextStyles.body(color: AppColors.tertiaryLabel),
                ),
              ),

              const SizedBox(height: 24),

              // Submit / Cancel Buttons
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                        : Text(
                            widget.editingRecord != null ? 'Perbarui Laporan' : 'Kirim Laporan',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.white,
                            ),
                          ),
                  ),
                  if (widget.editingRecord != null) ...[
                    const SizedBox(height: 10),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      color: CupertinoColors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      onPressed: widget.onCancelEdit,
                      child: Text(
                        'Batal Edit',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryLabel,
                        ),
                      ),
                    ),
                  ]
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _HealthReportHistory extends StatelessWidget {
  final Function(HealthRecord) onEdit;

  const _HealthReportHistory({required this.onEdit});

  void _showOptions(BuildContext context, HealthRecord record) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Pilihan Laporan ${record.birdCode}'),
        message: const Text('Tindakan yang dapat dilakukan pada riwayat laporan ini'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Edit Laporan'),
            onPressed: () {
              Navigator.pop(context);
              onEdit(record);
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _confirmDelete(context, record.id);
            },
            child: const Text('Hapus Laporan'),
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

  void _confirmDelete(BuildContext context, int id) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus laporan kesehatan ini secara permanen?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Batal'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Hapus'),
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<HealthProvider>().deleteRecord(id);
              if (!success && context.mounted) {
                _showErrorAlert(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showErrorAlert(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Gagal'),
        content: const Text('Terjadi kesalahan saat menghapus laporan kesehatan'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Color _getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'mati':
        return AppColors.error;
      case 'cedera':
        return AppColors.warning;
      case 'sakit':
      default:
        return AppColors.error; // or standard sakit color
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CupertinoActivityIndicator());
        }

        if (provider.records.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.heart_slash,
                  size: 54,
                  color: AppColors.tertiaryLabel,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum ada laporan',
                  style: AppTextStyles.title3(color: AppColors.label),
                ),
                const SizedBox(height: 8),
                Text(
                  'Riwayat laporan kesehatan akan muncul di sini',
                  style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
                ),
              ],
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            CupertinoSliverRefreshControl(
              onRefresh: () => provider.fetchRecords(),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _buildRecordCard(context, provider.records[index]);
                  },
                  childCount: provider.records.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecordCard(BuildContext context, HealthRecord record) {
    final conditionColor = _getConditionColor(record.condition);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.separator, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: conditionColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  CupertinoIcons.heart_fill,
                  color: conditionColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          record.birdCode,
                          style: AppTextStyles.headline(color: AppColors.label),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: conditionColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            record.condition.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: conditionColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      record.cageName,
                      style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
                    ),
                  ],
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minSize: 32,
                child: Icon(
                  CupertinoIcons.ellipsis_circle,
                  color: AppColors.secondaryLabel,
                  size: 22,
                ),
                onPressed: () => _showOptions(context, record),
              ),
            ],
          ),
          if (record.notes != null && record.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondarySystemBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.separator, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail Keluhan:',
                    style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    record.notes!,
                    style: AppTextStyles.subheadline(color: AppColors.label),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                record.createdAt != null
                    ? DateFormat('dd MMMM yyyy, HH:mm').format(record.createdAt!.toLocal())
                    : '',
                style: AppTextStyles.caption1(color: AppColors.tertiaryLabel),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondarySystemBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.separator, width: 0.5),
                ),
                child: Text(
                  record.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: record.status.toLowerCase() == 'pending' ? AppColors.warning : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}