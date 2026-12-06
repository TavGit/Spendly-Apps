class AppStrings {
  final String lang;

  const AppStrings(this.lang);

  bool get isEn => lang == 'en';

  // Navigation
  String get navDashboard => 'Dashboard';
  String get navRecurring => isEn ? 'Recurring' : 'Pos Rutin';
  String get navSettings => isEn ? 'Settings' : 'Pengaturan';

  // Hero Card
  String get remainingBalance => isEn ? 'Remaining Balance' : 'Sisa Saldo';
  String get left => isEn ? 'left' : 'tersisa';
  String get noIncomeYet => isEn ? 'No income yet' : 'Belum ada pemasukan';
  String get income => isEn ? 'Income' : 'Pemasukan';
  String get spent => isEn ? 'Spent' : 'Terpakai';
  String get savings => isEn ? 'Savings' : 'Tabungan';
  String get history => isEn ? 'History' : 'Riwayat';
  String get transactions => isEn ? 'Transactions' : 'Transaksi';
  String get tapToView => isEn ? 'Tap to view' : 'Ketuk untuk lihat';
  String get salaryShort => isEn ? 'Salary' : 'Gaji';
  String get otherShort => isEn ? 'Other' : 'Lain';

  // Quick Actions
  String get salaryIn => isEn ? 'Salary' : 'Gaji Masuk';
  String get otherIncome => isEn ? 'Other Income' : 'Uang Masuk';
  String get expense => isEn ? 'Expense' : 'Pengeluaran';
  String get saving => isEn ? 'Savings' : 'Tabungan';

  // Chart & History
  String get chartTitle =>
      isEn ? 'Expense & Savings Allocation' : 'Alokasi Pengeluaran & Tabungan';
  String get noChartData => isEn
      ? 'No expenses or savings in this cycle yet'
      : 'Belum ada pengeluaran atau tabungan di siklus ini';
  String get transactionHistory =>
      isEn ? 'Transaction History' : 'Riwayat Transaksi';
  String get all => isEn ? 'All' : 'Semua';
  String get emptyHistoryTitle =>
      isEn ? 'No Transactions Yet' : 'Belum Ada Transaksi';
  String get emptyHistorySubtitle => isEn
      ? 'Transactions you record on the Dashboard will appear neatly here.'
      : 'Transaksi yang kamu catat di Dashboard akan muncul rapi di sini.';
  String get deleted => isEn ? 'deleted' : 'dihapus';
  String get undo => isEn ? 'Undo' : 'Urungkan';

  // Pos Rutin (Payday Blueprint)
  String get blueprintSubtitle => isEn
      ? 'Allocate mandatory funds every payday'
      : 'Alokasikan dana wajib setiap gajian';
  String get addShort => isEn ? 'Add' : 'Tambah';
  String get totalMandatoryPerCycle =>
      isEn ? 'Total Mandatory / Cycle' : 'Total Alokasi Wajib / Siklus';
  String percentOfSalary(int pct) =>
      isEn ? '$pct% of Salary' : '$pct% dari Gaji';
  String get noSalaryYet => isEn ? 'No salary yet' : 'Belum ada gaji';
  String get mandatoryExpense =>
      isEn ? 'Mandatory Expense' : 'Pengeluaran Wajib';
  String get savingsTarget => isEn ? 'Savings Target' : 'Target Tabungan';
  String get selectAll => isEn ? 'Select All' : 'Pilih Semua';
  String get resetSelection => 'Reset';
  String get appliedBadge => isEn ? 'Applied' : 'Sudah diterapkan';
  String get emptyRecurringTitle =>
      isEn ? 'No Recurring Items Yet' : 'Belum Ada Pos Rutin';
  String get emptyRecurringSubtitle => isEn
      ? 'Set up your monthly fund allocation so you never miss a bill or savings goal.'
      : 'Buat alokasi dana bulananmu agar tagihan dan tabungan wajib tidak pernah terlewat.';
  String get createFirstRecurring =>
      isEn ? 'Create First Recurring Item' : 'Buat Pos Rutin Pertama';
  String applySelectedLabel(int count, String formattedTotal) => isEn
      ? 'Apply $count Selected Items ($formattedTotal)'
      : 'Terapkan $count Pos Terpilih ($formattedTotal)';
  String get editRecurringTemplate =>
      isEn ? 'Edit Recurring Template' : 'Edit Template Pos Rutin';
  String get quickPresets => isEn ? 'Quick Presets' : 'Pilihan Cepat';
  String get presetMandatorySavings =>
      isEn ? 'Mandatory Savings' : 'Tabungan Wajib';
  String get presetFamilySupport => isEn ? 'Family Support' : 'Kirim Orang Tua';
  String get presetInternetBill => isEn ? 'Internet Bill' : 'Tagihan Internet';
  String get presetUtilities => isEn ? 'Utilities' : 'Listrik & Air';
  String applySelectedOverbudgetBody(
    int count,
    String cycle,
    String projectedMinus,
  ) =>
      isEn
          ? '$count selected items will be added to "$cycle". Your remaining balance will become negative ($projectedMinus). Continue?'
          : 'Sebanyak $count pos terpilih akan ditambahkan ke siklus "$cycle". Sisa saldo akan menjadi minus ($projectedMinus). Tetap terapkan?';
  String get recurringBanner => isEn
      ? 'Recurring items are fixed monthly allocations (like savings, bills, or allowances) so you do not have to re-enter them one by one each month.'
      : 'Pos Rutin adalah template potongan wajib tiap gajian (seperti tabungan, tagihan, atau uang bulanan) agar kamu tidak perlu input ulang satu per satu setiap bulan.';
  String get applyAllRecurring => isEn
      ? 'Apply All Recurring Items to Active Cycle'
      : 'Terapkan Semua Pos Rutin ke Siklus Aktif';
  String get addRecurringTemplate =>
      isEn ? 'Add Recurring Template' : 'Tambah Template Pos Rutin';
  String get itemName => isEn ? 'Item Name' : 'Nama Pos';
  String get itemNameHint => isEn
      ? 'e.g. Electricity, Internet, Emergency Fund'
      : 'Misal: Listrik, Internet, Dana Darurat';
  String get amount => isEn ? 'Amount' : 'Nominal';
  String get category => isEn ? 'Category' : 'Kategori';
  String get saveToRecurringList =>
      isEn ? 'Save to Recurring List' : 'Simpan ke Daftar Pos Rutin';
  String get recurringListTitle => isEn ? 'Recurring List' : 'Daftar Pos Rutin';
  String get noRecurringYet =>
      isEn ? 'No recurring items saved yet.' : 'Belum ada Pos Rutin tersimpan.';
  String get noRecurringToApply => isEn
      ? 'No recurring items to apply yet.'
      : 'Belum ada Pos Rutin untuk diterapkan.';
  String get applyRecurringTitle =>
      isEn ? 'Apply Recurring Items?' : 'Terapkan Pos Rutin?';
  String applyRecurringBody(int count, String cycle) => isEn
      ? '$count recurring items will be added to cycle "$cycle".'
      : 'Sebanyak $count item Pos Rutin akan ditambahkan ke siklus "$cycle".';
  String appliedSuccess(int count) => isEn
      ? '$count recurring items applied to active cycle'
      : '$count Pos Rutin berhasil diterapkan ke siklus aktif';

  // Settings
  String get paydayCycleAndSummary =>
      isEn ? 'Payday Cycle & Summary' : 'Siklus Gajian & Rekap';
  String get activePaydayCycle =>
      isEn ? 'Active Payday Cycle' : 'Siklus Gajian Aktif';
  String get addNewCycle => isEn ? 'Add New Cycle' : 'Tambah Siklus Baru';
  String get deleteActiveCycle =>
      isEn ? 'Delete Active Cycle' : 'Hapus Siklus Aktif';
  String get copyCycleSummary =>
      isEn ? 'Copy Cycle Summary' : 'Salin Rekap Siklus Ini';
  String get summaryCopied => isEn
      ? 'Cycle summary copied to clipboard'
      : 'Rekap siklus berhasil disalin ke clipboard';
  String get appearance => isEn ? 'Appearance' : 'Tampilan';
  String get darkMode => isEn ? 'Dark Mode' : 'Mode Gelap';
  String get darkThemeActive => isEn ? 'Dark theme active' : 'Tema gelap aktif';
  String get lightThemeActive =>
      isEn ? 'Light theme active' : 'Tema terang aktif';
  String get languageLabel =>
      isEn ? 'Language & Currency' : 'Bahasa & Mata Uang';
  String get langOptionId => 'Bahasa Indonesia (IDR • Rp)';
  String get langOptionEn => 'English (USD • \$)';
  String get userGuide => isEn ? 'User Guide' : 'Panduan Penggunaan';
  String get howToUseSpendly =>
      isEn ? 'How to Use Spendly' : 'Cara Pakai Spendly';
  String get guide1Title =>
      isEn ? '1. Record Daily Transactions' : '1. Catat Transaksi Harian';
  String get guide1Desc => isEn
      ? 'Tap the 4 quick-action buttons (Salary, Other Income, Expense, or Savings) on the Dashboard to log your cash flow instantly.'
      : 'Ketuk 4 menu cepat (Gaji Masuk, Uang Masuk, Pengeluaran, atau Tabungan) di Dashboard untuk mencatat arus uangmu secara instan.';
  String get guide2Title =>
      isEn ? '2. How Recurring Items Work' : '2. Cara Kerja Pos Rutin';
  String get guide2Desc => isEn
      ? 'Save your mandatory allocations once in the Recurring tab, then tap \'Apply All\' whenever a new paycheck arrives.'
      : 'Simpan daftar alokasi wajib sekali saja di tab Pos Rutin, lalu tekan \'Terapkan Semua\' setiap kali gajian baru masuk.';
  String get guide3Title =>
      isEn ? '3. Manage History & Cycles' : '3. Kelola Riwayat & Siklus';
  String get guide3Desc => isEn
      ? 'Tap the History card to edit or swipe to delete transactions, and manage pay cycles or copy summaries in Settings.'
      : 'Ketuk kartu Riwayat untuk mengedit atau menghapus transaksi (geser ke samping), dan atur periode siklus serta salin rekap di tab Pengaturan.';
  String get aboutApp => isEn ? 'About App' : 'Tentang Aplikasi';
  String get version => isEn ? 'Version 1.0' : 'Versi 1.0';
  String get credit => isEn ? 'Crafted by GustavDev' : 'Dibuat oleh GustavDev';

  // Dialogs & Forms
  String get newCycleTitle => isEn ? 'New Payday Cycle' : 'Siklus Gajian Baru';
  String get cycleName => isEn ? 'Cycle Name' : 'Nama Siklus';
  String get cycleNameHint =>
      isEn ? 'e.g. January 2027' : 'Misal: Januari 2027';
  String get cancel => isEn ? 'Cancel' : 'Batal';
  String get add => isEn ? 'Add' : 'Tambah';
  String get delete => isEn ? 'Delete' : 'Hapus';
  String get minOneCycle => isEn
      ? 'At least 1 active cycle is required'
      : 'Minimal harus ada 1 siklus aktif';
  String get deleteCycleTitle =>
      isEn ? 'Delete Active Cycle?' : 'Hapus Siklus Aktif?';
  String deleteCycleBody(String title) => isEn
      ? 'Deleting cycle "$title" will permanently delete all transactions inside it.'
      : 'Menghapus siklus "$title" akan menghapus seluruh riwayat transaksi di dalamnya secara permanen.';
  String cycleDeleted(String title) =>
      isEn ? 'Cycle "$title" deleted' : 'Siklus "$title" telah dihapus';

  // Transaction Form
  String get addTransaction => isEn ? 'Add Transaction' : 'Tambah Transaksi';
  String get editTransaction => isEn ? 'Edit Transaction' : 'Edit Transaksi';
  String get amountLabel => isEn ? 'Amount (\$)' : 'Nominal (Rp)';
  String get invalidAmount =>
      isEn ? 'Enter a valid amount' : 'Masukkan nominal yang valid';
  String get transactionTitle => isEn ? 'Transaction Title' : 'Judul Transaksi';
  String get transactionTitleHint => isEn
      ? 'e.g. Lunch, Monthly salary'
      : 'Misal: Makan siang, Gaji bulan ini';
  String get requiredField => isEn ? 'Required' : 'Wajib diisi';
  String get date => isEn ? 'Date' : 'Tanggal';
  String get noteOptional => isEn ? 'Note (Optional)' : 'Catatan (Opsional)';
  String get saveTransaction => isEn ? 'Save Transaction' : 'Simpan Transaksi';
  String get update => isEn ? 'Update' : 'Perbarui';
  String get deleteTransaction =>
      isEn ? 'Delete Transaction' : 'Hapus Transaksi';
  String get deleteTransactionTitle =>
      isEn ? 'Delete Transaction?' : 'Hapus Transaksi?';
  String deleteTransactionBody(String title) => isEn
      ? 'Are you sure you want to delete "$title"?'
      : 'Yakin ingin menghapus transaksi "$title"?';
  String deleteAllTransactionsTitle(String cycle) => isEn
      ? 'Delete all transactions in $cycle cycle?'
      : 'Hapus semua transaksi pada siklus $cycle?';
  String get deleteAllTransactionsBody => isEn
      ? 'All transaction history in this cycle will be permanently deleted.'
      : 'Seluruh riwayat transaksi di siklus ini akan dihapus secara permanen.';
  String get deleteAll => isEn ? 'Delete All' : 'Hapus Semua';
  String get allTransactionsCleared => isEn
      ? 'All transactions in active cycle deleted'
      : 'Semua transaksi pada siklus aktif dihapus';
  String get overbudgetTitle =>
      isEn ? 'Insufficient Balance' : 'Sisa Saldo Tidak Mencukupi';
  String overbudgetBody(String projectedMinus) => isEn
      ? 'This transaction will make your active cycle balance negative ($projectedMinus). Record anyway?'
      : 'Transaksi ini akan membuat sisa saldo siklus aktif menjadi minus ($projectedMinus). Tetap catat?';
  String get recordAnyway => isEn ? 'Record Anyway' : 'Tetap Catat';
  String get apply => isEn ? 'Apply' : 'Terapkan';

  String translateCategory(String rawCategory) {
    if (!isEn) return rawCategory;
    const map = {
      'Gaji Pokok': 'Base Salary',
      'Tunjangan': 'Allowance',
      'Bonus Gaji': 'Salary Bonus',
      'Hasil Jualan': 'Sales',
      'Freelance': 'Freelance',
      'Bonus / Hadiah': 'Bonus / Gift',
      'Tagihan & Kewajiban': 'Bills & Obligations',
      'Makan & Minum': 'Food & Drinks',
      'Transportasi': 'Transportation',
      'Belanja': 'Shopping',
      'Hiburan': 'Entertainment',
      'Kesehatan': 'Health',
      'Dana Darurat': 'Emergency Fund',
      'Investasi': 'Investment',
      'Tabungan Tujuan': 'Goal Savings',
      'Lainnya': 'Others',
    };
    return map[rawCategory] ?? rawCategory;
  }

  String getTransactionTitleHint(String typeValue) {
    switch (typeValue) {
      case 'salary':
        return isEn
            ? 'e.g., Monthly salary, Performance bonus'
            : 'Misal: Gaji bulanan, THR, Bonus kinerja';
      case 'other_income':
        return isEn
            ? 'e.g., Freelance project, Cashback'
            : 'Misal: Hasil freelance, Cashback';
      case 'saving':
        return isEn
            ? 'e.g., Emergency fund, Investment'
            : 'Misal: Dana darurat, Investasi';
      case 'expense':
      default:
        return isEn
            ? 'e.g., Lunch, Electricity bill, Groceries'
            : 'Misal: Makan siang, Bayar listrik, Bensin';
    }
  }

  String getRecurringTitleHint(String typeValue) {
    if (typeValue == 'saving') {
      return isEn
          ? 'e.g., Mandatory savings, Monthly emergency fund'
          : 'Misal: Tabungan wajib, Dana darurat bulanan';
    }
    return isEn
        ? 'e.g., Internet bill, Monthly rent, Electricity'
        : 'Misal: Tagihan internet, Uang bulanan, Listrik';
  }
}
