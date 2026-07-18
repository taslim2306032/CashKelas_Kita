import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cash_class/services/transaction_service.dart';
import 'package:cash_class/utils/formatters.dart';


class EditTransactionScreen extends StatefulWidget {
  const EditTransactionScreen({super.key});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nominalController;
  late TextEditingController _keteranganController;
  
  bool _isIncome = false;
  String _selectedCategory = 'Konsumsi';
  DateTime _selectedDate = DateTime.now();
  bool _isInitialized = false;
  int _transactionIndex = -1;
  String _transactionId = '';

  final List<String> _categories = [
    'Konsumsi',
    'Perlengkapan',
    'Iuran Bulanan',
    'Keperluan Kelas',
    'Lain-lain'
  ];

  @override
  void dispose() {
    _nominalController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      // Ambil data transaksi dari argumen rute
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      
      String nominalStr = '0';
      String title = '';
      String subtitle = '';
      
      if (args != null) {
        _transactionIndex = args['index'] ?? -1;
        _transactionId = args['id'] ?? '';
        _isIncome = args['isIncome'] ?? false;
        title = args['title'] ?? '';
        subtitle = args['subtitle'] ?? '';
        if (args['date'] != null) {
          _selectedDate = args['date'] as DateTime;
        }
        
        // Parsing nominal dari format text "+ Rp 20.000" atau "- Rp 15.000"
        final amountText = args['amount'] as String? ?? '';
        final cleanAmount = amountText.replaceAll(RegExp(r'[^0-9]'), '');
        nominalStr = cleanAmount.isNotEmpty ? cleanAmount : '0';
      }

      double initialVal = double.tryParse(nominalStr) ?? 0.0;
      String formattedInitial = initialVal.toInt().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
      _nominalController = TextEditingController(text: formattedInitial);
      
      // Mengisi keterangan berdasarkan subtitle/title
      String desc = title;
      if (subtitle.contains('Siswa:')) {
        final split = subtitle.split('Siswa:');
        if (split.length > 1) {
          desc = '$title - Pemasukan dari ${split[1].trim()}';
        }
      } else if (subtitle.contains('•')) {
        final split = subtitle.split('•');
        desc = '$title (${split[1].trim()})';
      }
      _keteranganController = TextEditingController(text: desc);

      // Cocokkan kategori
      if (_categories.contains(title)) {
        _selectedCategory = title;
      } else if (title.contains('Iuran')) {
        _selectedCategory = 'Iuran Bulanan';
      } else if (title.contains('Spidol') || title.contains('Beli')) {
        _selectedCategory = 'Perlengkapan';
      } else if (title.contains('Fotokopi')) {
        _selectedCategory = 'Keperluan Kelas';
      } else {
        _selectedCategory = 'Lain-lain';
      }

      _isInitialized = true;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF10B981),
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      final nominal = double.tryParse(_nominalController.text.replaceAll(',', '')) ?? 0.0;
      if (_transactionIndex != -1) {
        TransactionService.instance.updateTransaction(
          _transactionIndex,
          id: _transactionId,
          category: _selectedCategory,
          amount: nominal,
          isIncome: _isIncome,
          date: _selectedDate,
          note: _keteranganController.text,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Perubahan berhasil disimpan!',
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color(0xFF34D399),
          duration: const Duration(seconds: 2),
        ),
      );
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  void _deleteTransaction() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Hapus Transaksi',
            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus data transaksi ini? Tindakan ini tidak dapat dibatalkan.',
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Batal',
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Tutup dialog
                if (_transactionIndex != -1) {
                  TransactionService.instance.deleteTransaction(_transactionIndex, id: _transactionId);
                }
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Transaksi berhasil dihapus!',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Colors.redAccent,
                    duration: Duration(seconds: 2),
                  ),
                );
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (mounted) {
                    Navigator.pop(this.context); // Kembali ke Dashboard
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                'Hapus',
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Transaksi',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Choose Type
              Text(
                'Pilih Jenis',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Pengeluaran
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isIncome = false;
                        });
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: !_isIncome 
                              ? const Color(0xFF1E293B) 
                              : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: !_isIncome 
                                ? Colors.redAccent.withValues(alpha: 0.4) 
                                : Colors.white.withValues(alpha: 0.05),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_upward_rounded,
                              color: !_isIncome ? Colors.redAccent : const Color(0xFF94A3B8),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Pengeluaran',
                              style: GoogleFonts.plusJakartaSans(
                                color: !_isIncome ? Colors.white : const Color(0xFF94A3B8),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Pemasukan
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isIncome = true;
                        });
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _isIncome 
                              ? const Color(0xFF1E293B) 
                              : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _isIncome 
                                ? const Color(0xFF10B981).withValues(alpha: 0.6) 
                                : Colors.white.withValues(alpha: 0.05),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_downward_rounded,
                              color: _isIncome ? const Color(0xFF34D399) : const Color(0xFF94A3B8),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Pemasukan',
                              style: GoogleFonts.plusJakartaSans(
                                color: _isIncome ? Colors.white : const Color(0xFF94A3B8),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Nominal
              Text(
                'Nominal (Rp)',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsSeparatorInputFormatter()],
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.monetization_on_outlined, color: Color(0xFF10B981)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.redAccent),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1E293B).withValues(alpha: 0.5),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nominal tidak boleh kosong';
                  }
                  final cleanValue = value.replaceAll(',', '');
                  if (int.tryParse(cleanValue) == null) {
                    return 'Nominal harus berupa angka';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Kategori
              Text(
                'Kategori',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    dropdownColor: const Color(0xFF1E293B),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF10B981)),
                    isExpanded: true,
                    style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedCategory = newValue;
                        });
                      }
                    },
                    items: _categories.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Tanggal
              Text(
                'Tanggal',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _selectDate(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Icon(Icons.calendar_today_rounded, color: Color(0xFF10B981), size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Keterangan / Catatan
              Text(
                'Keterangan / Catatan',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _keteranganController,
                maxLines: 3,
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1E293B).withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 36),

              // Action Buttons: Edit & Delete
              Row(
                children: [
                  // Delete Button
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: _deleteTransaction,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Save changes Button
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: const Color(0xFF10B981).withValues(alpha: 0.4),
                      ),
                      child: Text(
                        'Simpan Perubahan',
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
