import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cash_class/services/firebase_config.dart';

class TransactionService extends ChangeNotifier {
  // Singleton pattern
  static final TransactionService _instance = TransactionService._internal();
  static TransactionService get instance => _instance;

  TransactionService._internal() {
    _resetToDefaults();
    _initFirestoreListener();
  }

  // State variables
  late String _className;
  late double _startingBalance;
  late List<Map<String, dynamic>> _transactions;
  late Map<String, double> _budgets;

  // Getters
  String get className => _className;
  List<Map<String, dynamic>> get transactions => _transactions;
  Map<String, double> get budgets => _budgets;

  // Check if Firebase is configured and initialized
  bool get isFirebaseEnabled {
    try {
      return FirebaseConfig.isConfigured && Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // Set up Firebase Firestore Listener
  void _initFirestoreListener() {
    if (isFirebaseEnabled) {
      try {
        FirebaseFirestore.instance
            .collection('transaksi_kas')
            .orderBy('tanggal', descending: true)
            .snapshots()
            .listen((snapshot) {
          _loadTransactionsFromSnapshot(snapshot);
        }, onError: (e) {
          debugPrint("Error listening to Firestore: $e");
        });
      } catch (e) {
        debugPrint("Exception setting up Firestore listener: $e");
      }
    }
  }

  // Load and map Firestore documents to UI Transaction list
  void _loadTransactionsFromSnapshot(QuerySnapshot snapshot) {
    final List<Map<String, dynamic>> loadedList = [];

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) continue;

      final id = doc.id;
      final String jenis = data['jenis_transaksi'] as String? ?? 'Masuk';
      final bool isIncome = jenis == 'Masuk';
      final double nominalVal = (data['nominal'] as num? ?? 0).toDouble();
      final String keteranganVal = data['keterangan'] as String? ?? '';

      // Date parsing
      DateTime dateVal = DateTime.now();
      if (data['tanggal'] != null) {
        if (data['tanggal'] is Timestamp) {
          dateVal = (data['tanggal'] as Timestamp).toDate();
        } else if (data['tanggal'] is String) {
          dateVal = DateTime.tryParse(data['tanggal'] as String) ?? DateTime.now();
        }
      }

      // Formatting currency & date
      final formattedAmount = "${isIncome ? '+' : '-'} Rp ${nominalVal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      final formattedDate = "${dateVal.day} ${months[dateVal.month - 1]} ${dateVal.year}";

      // Match category
      String category = 'Lain-lain';
      if (data.containsKey('kategori') && data['kategori'] != null) {
        category = data['kategori'] as String;
      } else {
        // Guess category from keterangan/title
        final descLower = keteranganVal.toLowerCase();
        if (descLower.contains('iuran')) {
          category = 'Iuran Bulanan';
        } else if (descLower.contains('spidol') || descLower.contains('perlengkapan')) {
          category = 'Perlengkapan';
        } else if (descLower.contains('fotokopi')) {
          category = 'Keperluan Kelas';
        } else if (descLower.contains('makan') || descLower.contains('minum') || descLower.contains('konsumsi')) {
          category = 'Konsumsi';
        }
      }

      String title = keteranganVal;
      String subtitle = formattedDate;
      if (isIncome) {
        subtitle += " • Siswa: ${keteranganVal.isNotEmpty ? keteranganVal : 'Umum'}";
        title = category;
      } else {
        subtitle += " • $category";
      }

      IconData icon;
      switch (category) {
        case 'Konsumsi':
          icon = Icons.restaurant_menu_outlined;
          break;
        case 'Perlengkapan':
          icon = Icons.edit_outlined;
          break;
        case 'Iuran Bulanan':
          icon = Icons.account_balance_wallet_outlined;
          break;
        case 'Keperluan Kelas':
          icon = Icons.copy_all_outlined;
          break;
        default:
          icon = Icons.more_horiz_outlined;
      }

      loadedList.add({
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'amount': formattedAmount,
        'isIncome': isIncome,
        'status': isIncome ? 'Berhasil' : 'Selesai',
        'statusColor': isIncome ? const Color(0xFF34D399) : const Color(0xFF64748B),
        'icon': icon,
        'rawAmount': nominalVal,
        'rawTitle': keteranganVal,
        'category': category,
        'date': dateVal,
      });
    }

    _transactions = loadedList;
    notifyListeners();
  }

  // Dynamic calculations
  double get totalIncome {
    double incomeSum = 0;
    for (var tx in _transactions) {
      if (tx['isIncome'] == true) {
        incomeSum += tx['rawAmount'] as double;
      }
    }
    return incomeSum;
  }

  double get totalExpense {
    double expenseSum = 0;
    for (var tx in _transactions) {
      if (tx['isIncome'] == false) {
        expenseSum += tx['rawAmount'] as double;
      }
    }
    return expenseSum;
  }

  double get totalBalance {
    if (isFirebaseEnabled) {
      return totalIncome - totalExpense;
    }
    return _startingBalance + totalIncome - totalExpense;
  }

  // Reset to initial mock data matching Figma
  void _resetToDefaults() {
    _className = "12-IPA-1";
    _startingBalance = 275000.0; // Starting baseline
    _budgets = {
      'Konsumsi': 100000.0,
      'Perlengkapan': 150000.0,
      'Iuran Bulanan': 300000.0,
      'Keperluan Kelas': 200000.0,
      'Lain-lain': 100000.0,
    };

    _transactions = [
      {
        'id': 'default-1',
        'title': 'Iuran Bulanan',
        'subtitle': '12 Okt 2023 • Siswa: Ahmad',
        'amount': '+ Rp 20.000',
        'isIncome': true,
        'status': 'Berhasil',
        'statusColor': const Color(0xFF34D399),
        'icon': Icons.account_balance_wallet_outlined,
        'rawAmount': 20000.0,
        'rawTitle': 'Ahmad',
        'category': 'Iuran Bulanan',
        'date': DateTime(2023, 10, 12),
      },
      {
        'id': 'default-2',
        'title': 'Iuran Bulanan',
        'subtitle': '11 Okt 2023 • Siswa: Budi',
        'amount': '+ Rp 50.000',
        'isIncome': true,
        'status': 'Berhasil',
        'statusColor': const Color(0xFF34D399),
        'icon': Icons.account_balance_wallet_outlined,
        'rawAmount': 50000.0,
        'rawTitle': 'Budi',
        'category': 'Iuran Bulanan',
        'date': DateTime(2023, 10, 11),
      },
      {
        'id': 'default-3',
        'title': 'Iuran Bulanan',
        'subtitle': '11 Okt 2023 • Siswa: Citra',
        'amount': '+ Rp 50.000',
        'isIncome': true,
        'status': 'Berhasil',
        'statusColor': const Color(0xFF34D399),
        'icon': Icons.account_balance_wallet_outlined,
        'rawAmount': 50000.0,
        'rawTitle': 'Citra',
        'category': 'Iuran Bulanan',
        'date': DateTime(2023, 10, 11),
      },
      {
        'id': 'default-4',
        'title': 'Fotokopi Tugas',
        'subtitle': '10 Okt 2023 • Keperluan Kelas',
        'amount': '- Rp 15.000',
        'isIncome': false,
        'status': 'Selesai',
        'statusColor': const Color(0xFF64748B),
        'icon': Icons.copy_all_outlined,
        'rawAmount': 15000.0,
        'rawTitle': 'Fotokopi Tugas',
        'category': 'Keperluan Kelas',
        'date': DateTime(2023, 10, 10),
      },
      {
        'id': 'default-5',
        'title': 'Beli Spidol',
        'subtitle': '08 Okt 2023 • Perlengkapan',
        'amount': '- Rp 10.000',
        'isIncome': false,
        'status': '',
        'statusColor': Colors.transparent,
        'icon': Icons.edit_outlined,
        'rawAmount': 10000.0,
        'rawTitle': 'Beli Spidol',
        'category': 'Perlengkapan',
        'date': DateTime(2023, 10, 8),
      },
      {
        'id': 'default-6',
        'title': 'Konsumsi Rapat',
        'subtitle': '07 Okt 2023 • Konsumsi',
        'amount': '- Rp 20.000',
        'isIncome': false,
        'status': 'Selesai',
        'statusColor': const Color(0xFF64748B),
        'icon': Icons.restaurant_menu_outlined,
        'rawAmount': 20000.0,
        'rawTitle': 'Konsumsi Rapat',
        'category': 'Konsumsi',
        'date': DateTime(2023, 10, 7),
      },
    ];
  }

  // Actions
  Future<void> addTransaction({
    required String category,
    required double amount,
    required bool isIncome,
    required DateTime date,
    required String note,
  }) async {
    if (isFirebaseEnabled) {
      try {
        await FirebaseFirestore.instance.collection('transaksi_kas').add({
          'jenis_transaksi': isIncome ? 'Masuk' : 'Keluar',
          'nominal': amount.toInt(),
          'keterangan': note,
          'tanggal': Timestamp.fromDate(date),
          'kategori': category,
        });
        return;
      } catch (e) {
        debugPrint("Gagal menambahkan ke Firestore: $e");
      }
    }

    // Local Fallback
    final formattedAmount = "${isIncome ? '+' : '-'} Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final formattedDate = "${date.day} ${months[date.month - 1]} ${date.year}";

    String title = note.isNotEmpty ? note : category;
    String subtitle = formattedDate;
    if (isIncome) {
      subtitle += " • Siswa: ${note.isNotEmpty ? note : 'Umum'}";
      title = category;
    } else {
      subtitle += " • $category";
    }

    IconData icon;
    switch (category) {
      case 'Konsumsi':
        icon = Icons.restaurant_menu_outlined;
        break;
      case 'Perlengkapan':
        icon = Icons.edit_outlined;
        break;
      case 'Iuran Bulanan':
        icon = Icons.account_balance_wallet_outlined;
        break;
      case 'Keperluan Kelas':
        icon = Icons.copy_all_outlined;
        break;
      default:
        icon = Icons.more_horiz_outlined;
    }

    _transactions.insert(0, {
      'id': 'local-${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'subtitle': subtitle,
      'amount': formattedAmount,
      'isIncome': isIncome,
      'status': isIncome ? 'Berhasil' : 'Selesai',
      'statusColor': isIncome ? const Color(0xFF34D399) : const Color(0xFF64748B),
      'icon': icon,
      'rawAmount': amount,
      'rawTitle': note,
      'category': category,
      'date': date,
    });
    
    notifyListeners();
  }

  Future<void> updateTransaction(int index, {
    required String id,
    required String category,
    required double amount,
    required bool isIncome,
    required DateTime date,
    required String note,
  }) async {
    if (isFirebaseEnabled && id.isNotEmpty && !id.startsWith('local-') && !id.startsWith('default-')) {
      try {
        await FirebaseFirestore.instance.collection('transaksi_kas').doc(id).update({
          'jenis_transaksi': isIncome ? 'Masuk' : 'Keluar',
          'nominal': amount.toInt(),
          'keterangan': note,
          'tanggal': Timestamp.fromDate(date),
          'kategori': category,
        });
        return;
      } catch (e) {
        debugPrint("Gagal mengupdate Firestore: $e");
      }
    }

    // Local Fallback
    if (index < 0 || index >= _transactions.length) return;

    final formattedAmount = "${isIncome ? '+' : '-'} Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final formattedDate = "${date.day} ${months[date.month - 1]} ${date.year}";

    // Clean description to avoid nesting issues
    String cleanNote = note;
    if (isIncome) {
      if (cleanNote.contains(' - Pemasukan dari ')) {
        final parts = cleanNote.split(' - Pemasukan dari ');
        cleanNote = parts.last;
      }
      if (cleanNote.startsWith(category)) {
        cleanNote = cleanNote.replaceFirst(category, '').trim();
      }
    } else {
      if (cleanNote.contains(' (')) {
        final parts = cleanNote.split(' (');
        cleanNote = parts.first;
      }
    }

    String title = cleanNote.isNotEmpty ? cleanNote : category;
    String subtitle = formattedDate;
    if (isIncome) {
      subtitle += " • Siswa: ${cleanNote.isNotEmpty ? cleanNote : 'Umum'}";
      title = category;
    } else {
      subtitle += " • $category";
    }

    IconData icon;
    switch (category) {
      case 'Konsumsi':
        icon = Icons.restaurant_menu_outlined;
        break;
      case 'Perlengkapan':
        icon = Icons.edit_outlined;
        break;
      case 'Iuran Bulanan':
        icon = Icons.account_balance_wallet_outlined;
        break;
      case 'Keperluan Kelas':
        icon = Icons.copy_all_outlined;
        break;
      default:
        icon = Icons.more_horiz_outlined;
    }

    _transactions[index] = {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'amount': formattedAmount,
      'isIncome': isIncome,
      'status': isIncome ? 'Berhasil' : 'Selesai',
      'statusColor': isIncome ? const Color(0xFF34D399) : const Color(0xFF64748B),
      'icon': icon,
      'rawAmount': amount,
      'rawTitle': cleanNote,
      'category': category,
      'date': date,
    };

    notifyListeners();
  }

  Future<void> deleteTransaction(int index, {required String id}) async {
    if (isFirebaseEnabled && id.isNotEmpty && !id.startsWith('local-') && !id.startsWith('default-')) {
      try {
        await FirebaseFirestore.instance.collection('transaksi_kas').doc(id).delete();
        return;
      } catch (e) {
        debugPrint("Gagal menghapus dari Firestore: $e");
      }
    }

    // Local Fallback
    if (index < 0 || index >= _transactions.length) return;
    _transactions.removeAt(index);
    notifyListeners();
  }

  void updateClassName(String newName) {
    _className = newName;
    notifyListeners();
  }

  void updateCategoryBudget(String category, double amount) {
    if (_budgets.containsKey(category)) {
      _budgets[category] = amount;
      notifyListeners();
    }
  }

  Future<void> resetData() async {
    if (isFirebaseEnabled) {
      try {
        final collection = FirebaseFirestore.instance.collection('transaksi_kas');
        final snapshot = await collection.get();
        for (var doc in snapshot.docs) {
          await doc.reference.delete();
        }

        final List<Map<String, dynamic>> defaultItems = [
          {
            'jenis_transaksi': 'Masuk',
            'nominal': 20000,
            'keterangan': 'Ahmad',
            'tanggal': Timestamp.fromDate(DateTime(2023, 10, 12)),
            'kategori': 'Iuran Bulanan',
          },
          {
            'jenis_transaksi': 'Masuk',
            'nominal': 50000,
            'keterangan': 'Budi',
            'tanggal': Timestamp.fromDate(DateTime(2023, 10, 11)),
            'kategori': 'Iuran Bulanan',
          },
          {
            'jenis_transaksi': 'Masuk',
            'nominal': 50000,
            'keterangan': 'Citra',
            'tanggal': Timestamp.fromDate(DateTime(2023, 10, 11)),
            'kategori': 'Iuran Bulanan',
          },
          {
            'jenis_transaksi': 'Keluar',
            'nominal': 15000,
            'keterangan': 'Fotokopi Tugas',
            'tanggal': Timestamp.fromDate(DateTime(2023, 10, 10)),
            'kategori': 'Keperluan Kelas',
          },
          {
            'jenis_transaksi': 'Keluar',
            'nominal': 10000,
            'keterangan': 'Beli Spidol',
            'tanggal': Timestamp.fromDate(DateTime(2023, 10, 8)),
            'kategori': 'Perlengkapan',
          },
          {
            'jenis_transaksi': 'Keluar',
            'nominal': 20000,
            'keterangan': 'Konsumsi Rapat',
            'tanggal': Timestamp.fromDate(DateTime(2023, 10, 7)),
            'kategori': 'Konsumsi',
          },
        ];

        for (var item in defaultItems) {
          await collection.add(item);
        }
        return;
      } catch (e) {
        debugPrint("Gagal mereset Firestore: $e");
      }
    }

    _resetToDefaults();
    notifyListeners();
  }
}
