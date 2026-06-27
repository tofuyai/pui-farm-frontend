import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../production/providers/production_provider.dart';
import '../../production/data/production_record_model.dart';
import 'health_report_page.dart';

class TelurPage extends StatefulWidget {
  final ProductionRecord? editRecord;
  const TelurPage({super.key, this.editRecord});

  @override
  State<TelurPage> createState() => _TelurPageState();
}

class _TelurPageState extends State<TelurPage> {
  int _selectedSegment = 0;
  ProductionRecord? _editingRecord;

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
    final provider = context.read<ProductionProvider>();
    await provider.fetchRecords();
    await provider.fetchCages();
  }

  void _startEditing(ProductionRecord record) {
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
        middle: Text(_editingRecord != null ? 'Edit Produksi Telur' : 'Produksi Telur'),
        backgroundColor: AppColors.systemBackground.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(
            color: AppColors.separator,
            width: 0.5,
          ),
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
                        child: Text('Catat Telur', style: TextStyle(fontWeight: FontWeight.w600)),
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
                  ? _InputTelurForm(
                      editingRecord: _editingRecord,
                      onCancelEdit: _cancelEditing,
                      onSuccess: () {
                        setState(() {
                          _editingRecord = null;
                          _selectedSegment = 1; // switch to history
                        });
                        context.read<ProductionProvider>().fetchRecords();
                      },
                    )
                  : _RiwayatTelurList(
                      onEdit: _startEditing,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputTelurForm extends StatefulWidget {
  final ProductionRecord? editingRecord;
  final VoidCallback? onCancelEdit;
  final VoidCallback onSuccess;

  const _InputTelurForm({
    this.editingRecord,
    this.onCancelEdit,
    required this.onSuccess,
  });

  @override
  State<_InputTelurForm> createState() => _InputTelurFormState();
}

class _InputTelurFormState extends State<_InputTelurForm> {
  int? _selectedCageId;
  final _jumlahTelurController = TextEditingController();
  final _catatanController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void didUpdateWidget(covariant _InputTelurForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editingRecord != oldWidget.editingRecord) {
      _initializeForm();
    }
  }

  void _initializeForm() {
    if (widget.editingRecord != null) {
      final rec = widget.editingRecord!;
      _selectedCageId = rec.cageId;
      _jumlahTelurController.text = rec.eggCount.toString();
      _catatanController.text = rec.notes ?? '';
      _selectedDate = rec.date;
    } else {
      _selectedCageId = null;
      _jumlahTelurController.clear();
      _catatanController.clear();
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _jumlahTelurController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedCageId == null) {
      _showAlert('Pilih kandang terlebih dahulu');
      return;
    }

    final jumlahTelur = int.tryParse(_jumlahTelurController.text) ?? 0;

    if (jumlahTelur <= 0) {
      _showAlert('Masukkan jumlah telur yang valid (> 0)');
      return;
    }

    setState(() => _isSubmitting = true);

    final provider = context.read<ProductionProvider>();
    bool success;

    if (widget.editingRecord != null) {
      success = await provider.updateRecord(
        id: widget.editingRecord!.id,
        cageId: _selectedCageId!,
        date: _selectedDate,
        eggCount: jumlahTelur,
        notes: _catatanController.text.trim().isNotEmpty ? _catatanController.text.trim() : null,
      );
    } else {
      success = await provider.addRecord(
        cageId: _selectedCageId!,
        date: _selectedDate,
        eggCount: jumlahTelur,
        notes: _catatanController.text.trim().isNotEmpty ? _catatanController.text.trim() : null,
      );
    }

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      _showSuccessDialog();
    } else if (mounted) {
      _showAlert(provider.errorMessage ?? 'Gagal menyimpan data');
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
            ? 'Data produksi telur berhasil diperbarui!'
            : 'Data produksi telur berhasil disimpan!'),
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

  void _showDatePicker() {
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
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: _selectedDate,
                maximumDate: DateTime.now(),
                onDateTimeChanged: (date) {
                  setState(() => _selectedDate = date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, _) {
        if (provider.isCagesLoading) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final listCages = provider.cages;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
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
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        CupertinoIcons.circle_grid_3x3_fill,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.editingRecord != null ? 'Edit Produksi Telur Burung' : 'Catat Produksi Telur Burung',
                            style: AppTextStyles.headline(color: AppColors.label),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Catat jumlah hasil panen telur harian secara berkala',
                            style: AppTextStyles.caption1(color: AppColors.secondaryLabel),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Form
              _buildFormField(
                label: 'PILIH KANDANG',
                child: GestureDetector(
                  onTap: () => _showCagePicker(listCages),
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
                                ? listCages.firstWhere(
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
                label: 'TANGGAL',
                child: GestureDetector(
                  onTap: _showDatePicker,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.systemBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.separator, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.calendar,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          DateFormat('dd MMMM yyyy').format(_selectedDate),
                          style: AppTextStyles.body(color: AppColors.label),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              _buildFormField(
                label: 'JUMLAH TELUR (BUTIR)',
                child: CupertinoTextField(
                  controller: _jumlahTelurController,
                  placeholder: 'Masukkan jumlah butir telur...',
                  keyboardType: TextInputType.number,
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

              const SizedBox(height: 14),

              _buildFormField(
                label: 'CATATAN TAMBAHAN (OPSIONAL)',
                child: CupertinoTextField(
                  controller: _catatanController,
                  placeholder: 'Tambahkan catatan jika ada penemuan khusus...',
                  maxLines: 3,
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

              // Submit & Cancel Buttons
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
                            widget.editingRecord != null ? 'Perbarui Data Telur' : 'Simpan Data Telur',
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
                  ] else ...[
                    const SizedBox(height: 20),
                    // Quick Lapor Link
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).push(
                          CupertinoPageRoute(
                            builder: (_) => const HealthReportPage(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.systemBackground,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.error.withOpacity(0.3), width: 0.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.heart_fill,
                              color: AppColors.error,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Lapor Kesehatan Burung',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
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

class _RiwayatTelurList extends StatelessWidget {
  final Function(ProductionRecord) onEdit;

  const _RiwayatTelurList({required this.onEdit});

  void _showOptions(BuildContext context, ProductionRecord record) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Pilihan Produksi ${record.cageName}'),
        message: Text('Tindakan yang dapat dilakukan pada produksi ${record.eggCount} butir ini'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Edit Catatan'),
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
            child: const Text('Hapus Catatan'),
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
        content: const Text('Apakah Anda yakin ingin menghapus data produksi telur ini secara permanen?'),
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
              final success = await context.read<ProductionProvider>().deleteRecord(id);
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
        content: const Text('Terjadi kesalahan saat menghapus data produksi telur'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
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
                  CupertinoIcons.circle_grid_3x3,
                  size: 54,
                  color: AppColors.tertiaryLabel,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum ada data',
                  style: AppTextStyles.title3(color: AppColors.label),
                ),
                const SizedBox(height: 8),
                Text(
                  'Riwayat input telur akan muncul di sini',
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
                    final record = provider.records[index];
                    return _buildRecordCard(context, record);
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

  Widget _buildRecordCard(BuildContext context, ProductionRecord record) {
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
                  color: AppColors.secondary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  CupertinoIcons.circle_grid_3x3_fill,
                  color: AppColors.secondary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.cageName,
                      style: AppTextStyles.headline(color: AppColors.label),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd MMMM yyyy').format(record.date),
                      style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${record.eggCount}',
                    style: AppTextStyles.numberMedium(color: AppColors.primary).copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'butir',
                    style: AppTextStyles.caption1(color: AppColors.secondaryLabel),
                  ),
                ],
              ),
              const SizedBox(width: 8),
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
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.text_quote,
                    size: 14,
                    color: AppColors.secondaryLabel,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      record.notes!,
                      style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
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
}