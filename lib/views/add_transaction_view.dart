import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/transaction_controller.dart';
import '../models/transaction_item.dart';
import '../services/location_service.dart';
import '../services/receipt_service.dart';
import '../theme/app_theme.dart';
import '../utils/categories.dart';
import '../utils/format.dart';
import '../widgets/receipt_image.dart';

class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final _transactions = Get.find<TransactionController>();
  final _receiptService = ReceiptService();
  final _locationService = LocationService();
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  bool _isIncome = false;
  String _category = expenseCategories.first;
  DateTime _date = DateTime.now();
  String? _receiptPath;
  bool _busy = false;
  double? _lat;
  double? _lng;
  String? _address;
  bool _locating = false;

  List<String> get _categories =>
      _isIncome ? incomeCategories : expenseCategories;

  @override
  void initState() {
    super.initState();
    // Aksi cepat "Pemasukan" mengirim arguments: true.
    _isIncome = Get.arguments == true;
    _category = _categories.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _setType(bool income) {
    setState(() {
      _isIncome = income;
      _category = _categories.first;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
      );
    });
  }

  Future<void> _pickReceipt(ImageSource source) async {
    setState(() => _busy = true);
    final result = await _receiptService.pick(source);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result.status) {
      case ReceiptStatus.picked:
        setState(() => _receiptPath = result.path);
        break;
      case ReceiptStatus.cancelled:
        break;
      case ReceiptStatus.denied:
        _notify(
          'Izin kamera ditolak',
          'Foto struk tidak bisa diambil. Coba lagi dan izinkan kamera, atau pilih dari galeri.',
          error: true,
        );
        break;
      case ReceiptStatus.permanentlyDenied:
        _showSettingsDialog(
          title: 'Izin kamera diperlukan',
          message:
              'Izin kamera ditolak secara permanen. Buka pengaturan aplikasi untuk mengaktifkannya, atau pilih foto dari galeri.',
          onOpen: _receiptService.openSettings,
        );
        break;
      case ReceiptStatus.error:
        _notify(
          'Foto gagal diambil',
          'Fitur ini tidak tersedia di perangkat ini. Coba pilih dari galeri.',
          error: true,
        );
        break;
    }
  }

  void _showSettingsDialog({
    required String title,
    required String message,
    required VoidCallback onOpen,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Nanti'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onOpen();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLocation() async {
    setState(() => _locating = true);
    final result = await _locationService.getCurrent();
    if (!mounted) return;
    setState(() => _locating = false);

    switch (result.status) {
      case LocationStatus.found:
        setState(() {
          _lat = result.latitude;
          _lng = result.longitude;
          _address = result.address;
        });
        break;
      case LocationStatus.denied:
        _notify(
          'Izin lokasi ditolak',
          'Lokasi tidak bisa ditandai. Transaksi tetap bisa disimpan tanpa lokasi.',
          error: true,
        );
        break;
      case LocationStatus.permanentlyDenied:
        _showSettingsDialog(
          title: 'Izin lokasi diperlukan',
          message:
              'Izin lokasi ditolak secara permanen. Buka pengaturan aplikasi untuk mengaktifkannya, atau simpan transaksi tanpa lokasi.',
          onOpen: _locationService.openAppSettings,
        );
        break;
      case LocationStatus.serviceOff:
        _showSettingsDialog(
          title: 'GPS belum aktif',
          message: 'Aktifkan layanan lokasi (GPS) di perangkat, lalu coba lagi.',
          onOpen: _locationService.openLocationSettings,
        );
        break;
      case LocationStatus.error:
        _notify(
          'Lokasi gagal didapat',
          'Pastikan GPS aktif dan sinyal baik, lalu coba lagi.',
          error: true,
        );
        break;
    }
  }

  void _notify(String title, String message, {bool error = false}) {
    Get.snackbar(
      title,
      message,
      backgroundColor:
          error ? const Color(0xFFFFDAD6) : const Color(0xFFDCFCE7),
      colorText: error ? const Color(0xFF93000A) : const Color(0xFF14532D),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    _transactions.add(
      TransactionItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        isIncome: _isIncome,
        amount: int.parse(_amountController.text),
        category: _category,
        date: _date,
        note: _noteController.text.trim(),
        receiptPath: _receiptPath,
        latitude: _lat,
        longitude: _lng,
        address: _address,
      ),
    );
    Get.back();
    _notify('Tersimpan', 'Transaksi berhasil dicatat');
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildReceipt() {
    final path = _receiptPath;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (path != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ReceiptImage(path: path, height: 180),
            ),
            const SizedBox(height: 8),
          ] else ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Lampirkan foto struk sebagai bukti transaksi.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _busy ? null : () => _pickReceipt(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _busy ? null : () => _pickReceipt(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
          if (path != null)
            TextButton.icon(
              onPressed: () => setState(() => _receiptPath = null),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus foto'),
            ),
        ],
      ),
    );
  }

  Widget _buildLocation() {
    final hasLocation = _lat != null && _lng != null;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasLocation) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _address ?? 'Alamat tidak ditemukan',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ] else ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Tandai tempat transaksi dengan GPS. Koordinat akan diubah menjadi alamat.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
          OutlinedButton.icon(
            onPressed: _locating ? null : _pickLocation,
            icon: _locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(
              _locating
                  ? 'Mencari lokasi...'
                  : (hasLocation ? 'Perbarui Lokasi' : 'Gunakan Lokasi Saat Ini'),
            ),
          ),
          if (hasLocation)
            TextButton.icon(
              onPressed: () => setState(() {
                _lat = null;
                _lng = null;
                _address = null;
              }),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus lokasi'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Transaksi'),
        backgroundColor: AppColors.surface,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Pengeluaran'),
                          icon: Icon(Icons.north_east),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Pemasukan'),
                          icon: Icon(Icons.south_west),
                        ),
                      ],
                      selected: {_isIncome},
                      onSelectionChanged: (s) => _setType(s.first),
                    ),
                    _label('Nominal'),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 12,
                      decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        hintText: '125000',
                        counterText: '',
                      ),
                      validator: (value) {
                        final amount = int.tryParse(value ?? '');
                        if (amount == null || amount <= 0) {
                          return 'Masukkan nominal lebih dari 0';
                        }
                        return null;
                      },
                    ),
                    _label('Kategori'),
                    DropdownButtonFormField<String>(
                      key: ValueKey(_isIncome),
                      initialValue: _category,
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    _label('Tanggal'),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(16),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(formatDate(_date)),
                      ),
                    ),
                    _label('Catatan'),
                    TextFormField(
                      controller: _noteController,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Makan siang bersama tim',
                        counterText: '',
                      ),
                    ),
                    _label('Foto Struk (opsional)'),
                    _buildReceipt(),
                    _label('Lokasi Transaksi (opsional)'),
                    _buildLocation(),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _save,
                      child: const Text('Simpan Transaksi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
