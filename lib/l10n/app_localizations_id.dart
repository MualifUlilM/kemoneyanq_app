// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Kemoneyanq';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get summaryThisMonth => 'Ringkasan Bulan Ini';

  @override
  String get incomeLabel => 'Pemasukan';

  @override
  String get expenseLabel => 'Pengeluaran';

  @override
  String get compareLastMonth => 'Perbandingan Bulan Lalu';

  @override
  String get recommendationTitle => 'Rekomendasi';

  @override
  String get recommendationEmpty =>
      'Belum ada rekomendasi. Tambahkan transaksi untuk memulai.';

  @override
  String get categoryBreakdownTitle => 'Pengeluaran per Kategori';

  @override
  String get categoryNoData => 'Belum ada data kategori.';

  @override
  String get trendTitle => 'Tren 6 Bulan';

  @override
  String get trendNoData => 'Belum ada data tren.';

  @override
  String get stableLabel => 'Stabil';

  @override
  String get loadingLabel => 'Memuat...';

  @override
  String get loadFailed => 'Gagal memuat.';

  @override
  String get transactionsTitle => 'Transaksi';

  @override
  String get noTransactions => 'Belum ada transaksi bulan ini.';

  @override
  String get searchTransactions => 'Cari transaksi';

  @override
  String get filterAll => 'Semua';

  @override
  String get filterIncome => 'Pemasukan';

  @override
  String get filterExpense => 'Pengeluaran';

  @override
  String get filterTransfer => 'Transfer';

  @override
  String get allWallets => 'Semua Wallet';

  @override
  String monthPickerLabel(Object month) {
    return '$month';
  }

  @override
  String get transactionDetailTitle => 'Detail Transaksi';

  @override
  String get transactionNotFound => 'Transaksi tidak ditemukan.';

  @override
  String get typeLabel => 'Jenis';

  @override
  String get dateLabel => 'Tanggal';

  @override
  String get amountLabel => 'Jumlah';

  @override
  String get transactionDeleteTitle => 'Hapus Transaksi';

  @override
  String get transactionDeleteMessage =>
      'Transaksi ini akan dihapus permanen. Lanjutkan?';

  @override
  String get addTransactionTitle => 'Tambah Transaksi';

  @override
  String get editTransactionTitle => 'Edit Transaksi';

  @override
  String get saveLabel => 'Simpan';

  @override
  String get updateLabel => 'Perbarui';

  @override
  String get descriptionLabel => 'Deskripsi';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get walletLabel => 'Wallet';

  @override
  String get selectWalletFirst => 'Pilih wallet terlebih dahulu.';

  @override
  String get amountRequired => 'Jumlah transaksi wajib diisi.';

  @override
  String get amountInvalid => 'Jumlah transaksi tidak valid.';

  @override
  String get saveFailed => 'Gagal menyimpan data.';

  @override
  String get loadCategoryFailed => 'Gagal memuat kategori.';

  @override
  String get loadWalletFailed => 'Gagal memuat wallet.';

  @override
  String get noWallets => 'Belum ada wallet.';

  @override
  String get createMainWallet => 'Buat Dompet Utama';

  @override
  String get walletsTitle => 'Wallets';

  @override
  String get addWalletFirst => 'Tambah wallet pertama';

  @override
  String get walletNameLabel => 'Nama Wallet';

  @override
  String get currencyCodeLabel => 'Kode Mata Uang';

  @override
  String get initialBalanceLabel => 'Saldo Awal';

  @override
  String get walletDeleteTitle => 'Hapus Wallet';

  @override
  String walletDeleteMessage(Object name) {
    return 'Wallet $name akan dihapus permanen.';
  }

  @override
  String get walletHasTransactions =>
      'Wallet ini masih punya transaksi. Hapus dulu transaksinya.';

  @override
  String get needTwoWallets =>
      'Butuh minimal 2 wallet untuk melakukan transfer.';

  @override
  String get walletsMustDiffer => 'Wallet asal dan tujuan harus berbeda.';

  @override
  String get transferTitle => 'Transfer Antar Wallet';

  @override
  String get transferShort => 'Transfer';

  @override
  String get noCategoryLabel => 'Tanpa kategori';

  @override
  String get editTransferTitle => 'Edit Transfer';

  @override
  String get fromWalletLabel => 'Dari Wallet';

  @override
  String get toWalletLabel => 'Ke Wallet';

  @override
  String get transferAmountLabel => 'Jumlah Transfer';

  @override
  String get transferButton => 'Transfer';

  @override
  String get savingsTitle => 'Tabungan';

  @override
  String get addSavingsGoal => 'Buat target tabungan';

  @override
  String get savingsGoalTitle => 'Target Tabungan Baru';

  @override
  String get savingsTargetLabel => 'Target Nominal';

  @override
  String get savingsNoteLabel => 'Catatan (opsional)';

  @override
  String savingsRemainingLabel(Object value) {
    return 'Sisa: $value';
  }

  @override
  String get savingsAddDepositTitle => 'Tambah Tabungan';

  @override
  String get savingsDepositAmountLabel => 'Nominal';

  @override
  String get savingsEditTitle => 'Edit Target Tabungan';

  @override
  String get savingsDeleteTitle => 'Hapus Target Tabungan';

  @override
  String get savingsDeleteMessage =>
      'Target ini akan dihapus permanen. Lanjutkan?';

  @override
  String get savingsNeedWallet => 'Tambahkan wallet terlebih dahulu.';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get dailyNotificationTitle => 'Notifikasi Harian';

  @override
  String get dailyNotificationLoading => 'Memuat...';

  @override
  String dailyNotificationTime(Object time) {
    return 'Pengingat pukul $time';
  }

  @override
  String get changeReminderTime => 'Ubah Jam Pengingat';

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get currencyDefaultLabel => 'Mata Uang Default';

  @override
  String get securityLabel => 'Keamanan';

  @override
  String get appLockTitle => 'Masukkan PIN';

  @override
  String get biometricTitle => 'Gunakan Biometrik';

  @override
  String get biometricPrompt => 'Aktifkan biometrik untuk unlock lebih cepat?';

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get categoriesSubtitle => 'Kelola kategori & keyword';

  @override
  String get insightsTitle => 'Insight';

  @override
  String get insightsSubtitle => 'Grafik & tren keuangan';

  @override
  String get backupTitle => 'Backup Terenkripsi';

  @override
  String get backupSubtitle => 'Simpan file backup di perangkat';

  @override
  String get restoreTitle => 'Restore Backup';

  @override
  String get restoreSubtitle => 'Pilih file backup terenkripsi';

  @override
  String backupSaved(Object path) {
    return 'Backup tersimpan: $path';
  }

  @override
  String get backupFailed => 'Gagal membuat backup.';

  @override
  String get restoreSuccess => 'Restore berhasil.';

  @override
  String get restoreFailed => 'Restore gagal.';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusInactive => 'Nonaktif';

  @override
  String get optionalIfAvailable => 'Opsional jika tersedia';

  @override
  String get onboardingTitle => 'Kelola keuanganmu secara offline';

  @override
  String get onboardingSubtitle =>
      'Pantau pemasukan, pengeluaran, tabungan, dan wallet tanpa koneksi internet.';

  @override
  String get onboardingCard1Title => 'Catat transaksi harian';

  @override
  String get onboardingCard1Desc =>
      'Input cepat dengan auto kategori berbasis keyword.';

  @override
  String get onboardingCard2Title => 'Pantau tabungan & wallet';

  @override
  String get onboardingCard2Desc =>
      'Multi wallet dan target tabungan selalu terukur.';

  @override
  String get onboardingCard3Title => 'Notifikasi pengingat';

  @override
  String get onboardingCard3Desc =>
      'Atur jam pengingat agar tidak lupa mencatat.';

  @override
  String get onboardingStart => 'Mulai Sekarang';

  @override
  String get onboardingSetupPin => 'Atur PIN & Biometrik';

  @override
  String get setPinTitle => 'Set PIN';

  @override
  String get appLockSubtitle => 'Untuk menjaga keamanan data keuanganmu.';

  @override
  String get pinLabel => 'PIN';

  @override
  String get confirmPinLabel => 'Konfirmasi PIN';

  @override
  String get unlockButton => 'Buka Aplikasi';

  @override
  String get biometricButton => 'Gunakan Biometrik';

  @override
  String get pinWrong => 'PIN salah';

  @override
  String get pinTooShort => 'PIN minimal 4 digit.';

  @override
  String get pinMismatch => 'PIN tidak sama.';

  @override
  String get biometricFailed => 'Biometrik gagal';

  @override
  String get categoriesEmpty => 'Tambah kategori';

  @override
  String get categoryTypeExpense => 'Pengeluaran';

  @override
  String get categoryTypeIncome => 'Pemasukan';

  @override
  String get keywordLabel => 'Keyword (pisah dengan koma)';

  @override
  String get nameLabel => 'Nama';

  @override
  String get deleteCategoryTitle => 'Hapus Kategori';

  @override
  String deleteCategoryMessage(Object name) {
    return 'Kategori $name akan dihapus permanen.';
  }

  @override
  String get insightTrendTitle => 'Income vs Expense (6 bulan)';

  @override
  String get insightCategoryTitle => 'Pengeluaran per Kategori';

  @override
  String get insightNoTrend => 'Belum ada data tren.';

  @override
  String get insightNoCategory => 'Belum ada data kategori.';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Tambah';

  @override
  String get commonYes => 'Ya';

  @override
  String get commonNo => 'Tidak';

  @override
  String get commonStart => 'Mulai';

  @override
  String get commonContinue => 'Lanjut';
}
