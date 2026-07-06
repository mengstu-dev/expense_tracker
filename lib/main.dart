import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:abushakir/abushakir.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart' show kIsWeb;

// PDF Export packages
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Analytics Package
import 'package:fl_chart/fl_chart.dart';

// Firebase Cloud Plugins
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

part 'main.g.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// A global stream controller to notify the app whenever user interaction happens
final StreamController<void> userActivityStreamController = StreamController<void>.broadcast();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase Initialization Failure: $e");
  }

  Hive.registerAdapter(TransactionAdapter());
  await Hive.openBox<Transaction>('personal_box');
  await Hive.openBox<Transaction>('company_box');

  if (!kIsWeb) {
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Africa/Addis_Ababa'));
      await _initializeNotifications();

      final prefs = await SharedPreferences.getInstance();
      final bool notificationsEnabled = prefs.getBool('notif_enabled') ?? true;
      final int savedHour = prefs.getInt('notif_hour') ?? 20;
      final int savedMinute = prefs.getInt('notif_minute') ?? 0;

      if (notificationsEnabled) {
        scheduleDailyReminder(savedHour, savedMinute);
      }
    } catch (e) {
      debugPrint("Notification Setup Error: $e");
    }
  }

  runApp(const ExpenseTrackerApp());
}

Future<void> _initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
}

void scheduleDailyReminder(int hour, int minute) async {
  await flutterLocalNotificationsPlugin.cancel(0);

  final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
  tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
  }

  await flutterLocalNotificationsPlugin.zonedSchedule(
    0,
    'Time to log your expenses! 🇪🇹',
    'Keep your budget on track. Add your expenses for today.',
    scheduledDate,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'nightly_reminder_channel',
        'Daily Financial Reminders',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

@HiveType(typeId: 0)
class Transaction extends HiveObject {
  @HiveField(0)
  final String title;
  @HiveField(1)
  final double amount;
  @HiveField(2)
  final String category;
  @HiveField(3)
  final DateTime date;
  @HiveField(4)
  final bool isIncome;
  @HiveField(5)
  final bool displayAsEthiopian;
  @HiveField(6)
  bool isDeleted;

  Transaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.isIncome = false,
    this.displayAsEthiopian = true,
    this.isDeleted = false,
  });
}

// Comprehensive multi-language localization map supporting expanded selections
final Map<String, Map<String, String>> localizedValues = {
  'en': {
    'app_title': 'Expense Tracker',
    'total_balance': 'Total Balance',
    'income': 'Income',
    'expense': 'Expense',
    'search_hint': 'Search transactions...',
    'history': 'Transactions History:',
    'no_matching_results': 'No results match your requirements!',
    'add_tx_title': 'Add Transaction',
    'amount': 'Amount',
    'description': 'Description',
    'category': 'Category',
    'save_btn': 'Save Transaction',
    'form_error': 'Please complete all form fields before saving!',
    'all_pill': 'All',
    'delete_confirm_title': 'Move to Recycle Bin',
    'delete_confirm_msg': 'Are you sure you want to move this transaction to the Recycle Bin?',
    'cancel': 'Cancel',
    'delete': 'Move to Trash',
    'choose_date': 'Choose Date',
    'selected_date': 'Selected Date',
    'recycle_bin_title': 'Recycle Bin',
    'recycle_empty': 'Recycle Bin is empty',
    'restored_msg': 'Transaction restored successfully!',
    'perm_deleted_msg': 'Permanently deleted!',
    'personal_profile': 'Personal Finances',
    'company_profile': 'Company Finances',
    'budget_warning_title': 'Monthly Budget Breached!',
    'budget_warning_msg': 'Warning! Total monthly expenses have hit placeholder1, exceeding your target of placeholder2.',
    'budget_understand': 'I Understand',
  },
  'am': {
    'app_title': 'የወጪ መከታተያ',
    'total_balance': 'ጠቅላላ ቀሪ ሂሳብ',
    'income': 'ገቢ',
    'expense': 'ወጪ',
    'search_hint': 'ግብይቶችን ይፈልጉ...',
    'history': 'የግብይት ታሪክ:',
    'no_matching_results': 'ምንም ማዛመጃ አልተገኘም!',
    'add_tx_title': 'ግብይት ያክሉ',
    'amount': 'የገንዘብ መጠን',
    'description': 'መግለጫ',
    'category': 'ምድብ',
    'save_btn': 'ግብይቱን አስቀምጥ',
    'form_error': 'እባክዎ ሁሉንም ቅጾች በትክክል ያሟሉ!',
    'all_pill': 'ሁሉም',
    'delete_confirm_title': 'ወደ ሪሳይክል ቢን ውሰድ',
    'delete_confirm_msg': 'ይህንን ግይት ወደ ሪሳይክል ቢን መውሰድ እንደሚፈልጉ እርግጠኛ ነዎት?',
    'cancel': 'ሰርዝ',
    'delete': 'ወደ ቆሻሻ መጣያ ውሰድ',
    'choose_date': 'ቀን ይምረጡ',
    'selected_date': 'የተመረጠው ቀን',
    'recycle_bin_title': 'ሪሳይክል ቢን',
    'recycle_empty': 'ሪሳይክል ቢን ውስጥ ምንም ነገር የለም',
    'restored_msg': 'ግብይቱ በተሳካ ሁኔታ ተመልሷል!',
    'perm_deleted_msg': 'በቋሚነት ተሰርዟል!',
    'personal_profile': 'የግል ፋይናንስ',
    'company_profile': 'የድርጅት ፋይናንስ',
    'budget_warning_title': 'የወርሃዊ በጀት ወሰን አልፏል!',
    'budget_warning_msg': 'ማስጠንቀቂያ! የወር ወጪዎ placeholder1 ደርሷል፣ ይህም ከ placeholder2 በላይ ነው።',
    'budget_understand': 'ተረድቻለሁ',
  },
  'om': {
    'app_title': 'Hordoftuu Baasii',
    'total_balance': 'Harka-salphaa Waliigalaa',
    'income': 'Galii',
    'expense': 'Baasii',
    'search_hint': 'Daldala barbaadi...',
    'history': 'Seenaa Daldalaa:',
    'no_matching_results': 'Bu' 'aan walsaxalu hin argamne!',
    'add_tx_title': 'Daldala Idduu Teessi',
    'amount': 'Hanga Maallaqaa',
    'description': 'Ibsa',
    'category': 'Ramaddii',
    'save_btn': 'Daldala Olkaayi',
    'form_error': 'Maaloo guutummaa unkaa guutaa!',
    'all_pill': 'Hunda',
    'delete_confirm_title': 'Gara Qodaa Deebisutti Seeni',
    'delete_confirm_msg': 'Daldala kana gara Qodaa Deebisutti dabarsuu mirkaneessitaa?',
    'cancel': 'Haqi',
    'delete': 'Gara Kufaatiitti Geessi',
    'choose_date': 'Guyyaa Filadhu',
    'selected_date': 'Guyyaa Filatame',
    'recycle_bin_title': 'Qodaa Deebisuu',
    'recycle_empty': 'Qodaan Deebisuu duwwaadha',
    'restored_msg': 'Daldalli milkiin deebifameera!',
    'perm_deleted_msg': 'Dhaabbataaf haqameera!',
    'personal_profile': 'Finansii Dhuunfaa',
    'company_profile': 'Finansii Dhaabbata',
    'budget_warning_title': 'Baajiin Ji' 'aa Darbeera!',
    'budget_warning_msg': 'Akeekkachiisa! Baasiin kee placeholder1 gaheera, kunis baajii kee placeholder2 irra caala.',
    'budget_understand': 'Hubadheera',
  },
  'ti': {
    'app_title': 'ተኸታተሊ ወጻኢ',
    'total_balance': 'ጠቕላላ ተረፍ ሒሳብ',
    'income': 'ኣታዊ',
    'expense': 'ወጻኢ',
    'search_hint': 'ግብይታት ድለ...',
    'history': 'ታሪክ ግብይት:',
    'no_matching_results': 'ዝሰማማዕ ውጽኢት ኣይተረኽበን!',
    'add_tx_title': 'ግብይት ወስኽ',
    'amount': 'መጠንን ገንዘብ',
    'description': 'መግለጺ',
    'category': 'ዓይነት',
    'save_btn': 'ዕቅብ ኣቢልካ አስቀምጥ',
    'form_error': 'በጃኹም ኩሉ ቅጺ ብትኽክል መልኡ!',
    'all_pill': 'ኩሉ',
    'delete_confirm_title': 'ናብ ሪሳይክል ቢን ውሰድ',
    'delete_confirm_msg': 'ነዚ ግብይትናብ ሪሳይክል ቢን ክትወስዶ ርግጸኛ ዲኻ?',
    'cancel': 'ሰርዝ',
    'delete': 'ናብ ጓሓፍ ውሰድ',
    'choose_date': 'ዕለት ምረጽ',
    'selected_date': 'እተመርጸ ዕለት',
    'recycle_bin_title': 'ሪሳይክል ቢን',
    'recycle_empty': 'ሪሳይክል ቢን ባዶ እዩ',
    'restored_msg': 'ግብይት ብዓወት ተመሊሱ ኣሎ!',
    'perm_deleted_msg': 'ንሓዋሩ ተሰሪዙ!',
    'personal_profile': 'ብሕታዊ ፋይናንስ',
    'company_profile': 'ትካላዊ ፋይናንስ',
    'budget_warning_title': 'ወርሓዊ በጀት ሓሊፉ!',
    'budget_warning_msg': 'ተጠንቀቕ! ወጻኢታትካ placeholder1 በጺሑ ኣሎ፣ እዚ ድማ ካብ በጀትካ placeholder2 ንላዕሊ እዩ።',
    'budget_understand': 'ተረዲኡኒ',
  },
  'ar': {
    'app_title': 'متبع المصاريف',
    'total_balance': 'إجمالي الرصيد',
    'income': 'الدخل',
    'expense': 'المصاريف',
    'search_hint': 'بحث عن المعاملات...',
    'history': 'سجل المعاملات:',
    'no_matching_results': 'لا توجد نتائج مطابقة!',
    'add_tx_title': 'إضافة معاملة',
    'amount': 'المبلغ',
    'description': 'الوصف',
    'category': 'الفئة',
    'save_btn': 'حفظ المعاملة',
    'form_error': 'يرجى إكمال جميع الحقول قبل الحفظ!',
    'all_pill': 'الكل',
    'delete_confirm_title': 'نقل إلى سلة المهملات',
    'delete_confirm_msg': 'هل أنت متأكد من نقل هذه المعاملة إلى سلة المهملات？',
    'cancel': 'إلغاء',
    'delete': 'نقل للمهملات',
    'choose_date': 'اختر التاريخ',
    'selected_date': 'التاريخ المحدد',
    'recycle_bin_title': 'سلة المهملات',
    'recycle_empty': 'سلة المهملات فارغة',
    'restored_msg': 'تم استعادة المعاملة بنجاح!',
    'perm_deleted_msg': 'تم الحذف نهائياً!',
    'personal_profile': 'المالية الشخصية',
    'company_profile': 'مالية الشركة',
    'budget_warning_title': 'تم تجاوز الميزانية الشهرية!',
    'budget_warning_msg': 'تحذير! بلغ إجمالي مصاريفك placeholder1، وهو ما يتجاوز الحد المسموح placeholder2.',
    'budget_understand': 'مفهوم',
  },
  'zh': {
    'app_title': '记账记账宝',
    'total_balance': '总余额',
    'income': '收入',
    'expense': '支出',
    'search_hint': '搜索交易...',
    'history': '交易历史:',
    'no_matching_results': '未找到匹配结果！',
    'add_tx_title': '添加交易',
    'amount': '金额',
    'description': '描述',
    'category': '类别',
    'save_btn': '保存交易',
    'form_error': '请在保存前填写所有字段！',
    'all_pill': '全部',
    'delete_confirm_title': '移至回收站',
    'delete_confirm_msg': '您确定要将此交易移至回收站吗？',
    'cancel': '取消',
    'delete': '移至垃圾桶',
    'choose_date': '选择日期',
    'selected_date': '选定日期',
    'recycle_bin_title': '回收站',
    'recycle_empty': '回收站是空的',
    'restored_msg': '交易恢复成功！',
    'perm_deleted_msg': '永久删除！',
    'personal_profile': '个人财务',
    'company_profile': '公司财务',
    'budget_warning_title': '超出每月预算！',
    'budget_warning_msg': '警告！本月总支出已达到 placeholder1，超过了您设定的预算上限 placeholder2。',
    'budget_understand': '我理解',
  }
};

String formatToEthiopian(DateTime date) {
  EtDatetime ethiopianDate = EtDatetime.fromMillisecondsSinceEpoch(date.millisecondsSinceEpoch);
  return '${ethiopianDate.day}/${ethiopianDate.month}/${ethiopianDate.year} EC';
}

String formatToGregorian(DateTime date) {
  return '${date.day}/${date.month}/${date.year} GC';
}

Color getCategoryColor(String category) {
  switch (category) {
    case 'Food': return Colors.orangeAccent;
    case 'Transport': return Colors.blueAccent;
    case 'Shopping': return Colors.purpleAccent;
    case 'Salary': return Colors.green;
    case 'Freelance': return Colors.indigo;
    case 'Gift': return Colors.pinkAccent;
    case 'Investment': return Colors.teal;
    case 'Sales Revenue': return Colors.teal.shade700;
    case 'Service Income': return Colors.cyan.shade600;
    case 'Investment Income': return Colors.green.shade700;
    case 'Employee Salaries': return Colors.indigoAccent;
    case 'Operating Expenses': return Colors.deepOrange;
    case 'Inventory / Purchases': return Colors.brown;
    case 'Marketing & Other': return Colors.pinkAccent.shade700;
    case 'Other Income': return Colors.lightGreen;
    case 'Other':
    default: return Colors.blueGrey;
  }
}

IconData getCategoryIcon(String category) {
  switch (category) {
    case 'Food': return Icons.fastfood;
    case 'Transport': return Icons.directions_car;
    case 'Shopping': return Icons.shopping_bag;
    case 'Salary': return Icons.work;
    case 'Freelance': return Icons.computer;
    case 'Gift': return Icons.card_giftcard;
    case 'Investment': return Icons.trending_up;
    case 'Sales Revenue': return Icons.point_of_sale;
    case 'Service Income': return Icons.design_services;
    case 'Investment Income': return Icons.storefront;
    case 'Employee Salaries': return Icons.people_alt;
    case 'Operating Expenses': return Icons.business;
    case 'Inventory / Purchases': return Icons.inventory;
    case 'Marketing & Other': return Icons.campaign;
    case 'Other Income': return Icons.add_circle_outline;
    case 'Other':
    default: return Icons.more_horiz;
  }
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00796B)),
        useMaterial3: true,
      ),
      home: const LockScreen(),
    );
  }
}

class ActivityWatcher extends StatelessWidget {
  final Widget child;
  const ActivityWatcher({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => userActivityStreamController.add(null),
      onPointerMove: (_) => userActivityStreamController.add(null),
      child: child,
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _storage = const FlutterSecureStorage();
  final _passcodeController = TextEditingController();
  bool _hasSavedPasscode = false;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _checkPasscodeStatus();
  }

  Future<void> _checkPasscodeStatus() async {
    final savedCode = await _storage.read(key: "app_passcode");
    setState(() {
      _hasSavedPasscode = savedCode != null;
      _isLoading = false;
    });
  }

  Future<void> _handleSubmitPasscode() async {
    final enteredText = _passcodeController.text.trim();
    if (enteredText.length < 4) {
      setState(() => _errorMessage = "Passcode must be at least 4 digits");
      return;
    }

    if (!_hasSavedPasscode) {
      await _storage.write(key: "app_passcode", value: enteredText);
      _navigateToHome();
    } else {
      final savedCode = await _storage.read(key: "app_passcode");
      if (enteredText == savedCode) {
        _navigateToHome();
      } else {
        setState(() {
          _errorMessage = "Incorrect Passcode. Try again.";
          _passcodeController.clear();
        });
      }
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => const ActivityWatcher(child: HomeScreen())),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF00796B))));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFF00796B).withOpacity(0.15),
                child: const Icon(Icons.lock_outline, size: 40, color: Color(0xFF00796B)),
              ),
              const SizedBox(height: 24),
              Text(
                _hasSavedPasscode ? "Enter App Passcode" : "Create Security Passcode",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _hasSavedPasscode ? "Secure your financial balance logs" : "Set a passcode to lock your app metrics",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _passcodeController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: "••••",
                    hintStyle: const TextStyle(color: Colors.grey, letterSpacing: 4),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00796B), width: 2)),
                  ),
                ),
              ),
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(_errorMessage, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500)),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _handleSubmitPasscode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(_hasSavedPasscode ? "Unlock App" : "Save & Open", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BudgetProgressBar extends StatelessWidget {
  final double totalSpent;
  final double budgetLimit;
  final String currency;

  const BudgetProgressBar({
    super.key,
    required this.totalSpent,
    required this.budgetLimit,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    if (budgetLimit <= 0) return const SizedBox.shrink();

    double percentSpent = totalSpent / budgetLimit;
    double displayPercent = percentSpent > 1.0 ? 1.0 : percentSpent;
    int displayIntegerPercent = (percentSpent * 100).toInt();

    Color progressColor = Colors.green;
    if (percentSpent >= 0.9) {
      progressColor = Colors.redAccent;
    } else if (percentSpent >= 0.7) {
      progressColor = Colors.orangeAccent;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Monthly Budget Utilization",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                ),
                Text(
                  "$displayIntegerPercent%",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: progressColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: displayPercent,
                minHeight: 10,
                backgroundColor: Colors.grey.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Used: ${totalSpent.toStringAsFixed(2)} $currency",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  "Limit: ${budgetLimit.toStringAsFixed(2)} $currency",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isPersonalProfile = true;
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _currentLanguage = 'en';
  String _currentCurrency = 'Br';

  double _personalBudgetLimit = 2000.00;
  double _companyBudgetLimit = 15000.00;

  Timer? _inactivityTimer;
  int _logoutMinutes = 5;
  StreamSubscription? _activitySubscription;

  Box<Transaction> _getBoxForProfile(bool isPersonal) {
    return isPersonal ? Hive.box<Transaction>('personal_box') : Hive.box<Transaction>('company_box');
  }

  double get _activeBudgetLimit => _isPersonalProfile ? _personalBudgetLimit : _companyBudgetLimit;

  @override
  void initState() {
    super.initState();
    _loadStoredPreferences();
    _startInactivityMonitoring();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    _activitySubscription?.cancel();
    super.dispose();
  }

  void _startInactivityMonitoring() {
    _resetInactivityTimer();
    _activitySubscription = userActivityStreamController.stream.listen((_) {
      _resetInactivityTimer();
    });
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    if (_logoutMinutes > 0) {
      _inactivityTimer = Timer(Duration(minutes: _logoutMinutes), _executeAutoLogout);
    }
  }

  void _executeAutoLogout() {
    if (!mounted) return;
    _inactivityTimer?.cancel();
    _activitySubscription?.cancel();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (ctx) => const LockScreen()),
          (route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out automatically due to inactivity security lock.')),
    );
  }

  Future<void> _loadStoredPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLanguage = prefs.getString('app_lang') ?? 'en';
      _currentCurrency = prefs.getString('app_currency') ?? 'Br';
      _personalBudgetLimit = prefs.getDouble('budget_personal') ?? 2000.00;
      _companyBudgetLimit = prefs.getDouble('budget_company') ?? 15000.00;
      _logoutMinutes = prefs.getInt('auto_logout_time') ?? 5;
      _resetCategoryPills();
      _resetInactivityTimer();
    });
  }

  void _resetCategoryPills() {
    setState(() {
      _selectedFilter = localizedValues[_currentLanguage]?['all_pill'] ?? 'All';
    });
  }

  double _calculateCurrentMonthExpenses() {
    final now = DateTime.now();
    return _getBoxForProfile(_isPersonalProfile).values
        .where((tx) => !tx.isDeleted && !tx.isIncome && tx.date.year == now.year && tx.date.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  void _showBudgetWarning(double currentMonthExpenses) {
    final strings = localizedValues[_currentLanguage]!;
    String message = strings['budget_warning_msg']!
        .replaceAll('placeholder1', '${currentMonthExpenses.toStringAsFixed(2)} $_currentCurrency')
        .replaceAll('placeholder2', '${_activeBudgetLimit.toStringAsFixed(2)} $_currentCurrency');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 28),
            const SizedBox(width: 8),
            Text(strings['budget_warning_title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Text(message, style: const TextStyle(fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings['budget_understand']!, style: const TextStyle(color: Color(0xFF00796B), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> syncDataToFirebaseCloud() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final personalBox = Hive.box<Transaction>('personal_box');
      final companyBox = Hive.box<Transaction>('company_box');

      final syncBatchRef = firestore.collection('sync_profiles').doc('device_user_sync');

      List<Map<String, dynamic>> personalData = personalBox.values.map((tx) => {
        'title': tx.title,
        'amount': tx.amount,
        'category': tx.category,
        'date': tx.date.toIso8601String(),
        'isIncome': tx.isIncome,
        'isDeleted': tx.isDeleted,
      }).toList();

      List<Map<String, dynamic>> companyData = companyBox.values.map((tx) => {
        'title': tx.title,
        'amount': tx.amount,
        'category': tx.category,
        'date': tx.date.toIso8601String(),
        'isIncome': tx.isIncome,
        'isDeleted': tx.isDeleted,
      }).toList();

      await syncBatchRef.set({
        'last_synchronized': FieldValue.serverTimestamp(),
        'personal_ledger': personalData,
        'company_ledger': companyData,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Financial ledgers pushed to Firebase Cloud successfully! 🚀')),
        );
      }
    } catch (e) {
      debugPrint("Cloud Sync Connection Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync Failed: $e')),
        );
      }
    }
  }

  Future<void> _generateAndDownloadPDF(List<Transaction> filteredTransactions) async {
    final pdf = pw.Document();
    final String activeProfileName = _isPersonalProfile ? "Personal Finance Report" : "Company Finance Report";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(activeProfileName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.teal)),
                  pw.Text(formatToGregorian(DateTime.now()), style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: ['Description', 'Category', 'Date', 'Type', 'Amount'],
              data: filteredTransactions.map((tx) {
                final dateStr = tx.displayAsEthiopian ? formatToEthiopian(tx.date) : formatToGregorian(tx.date);
                return [
                  tx.title,
                  tx.category,
                  dateStr,
                  tx.isIncome ? 'Income' : 'Expense',
                  '${tx.amount.toStringAsFixed(2)} $_currentCurrency',
                ];
              }).toList(),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.teal700),
              rowDecoration: const pw.BoxDecoration(color: PdfColors.grey50),
              cellAlignment: pw.Alignment.centerLeft,
              cellAlignments: {4: pw.Alignment.centerRight},
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${activeProfileName.replaceAll(" ", "_")}_History.pdf',
    );
  }

  void _addNewTransaction(String title, double amount, String category, bool isIncome, DateTime chosenDate, bool isEthiopian) {
    final newTx = Transaction(
      title: title,
      amount: amount,
      category: category,
      date: chosenDate,
      isIncome: isIncome,
      displayAsEthiopian: isEthiopian,
    );

    setState(() {
      _getBoxForProfile(_isPersonalProfile).add(newTx);
    });

    if (!isIncome) {
      double monthlyExpenses = _calculateCurrentMonthExpenses();
      if (monthlyExpenses > _activeBudgetLimit) {
        Future.delayed(Duration.zero, () => _showBudgetWarning(monthlyExpenses));
      }
    }
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> transactions) {
    return transactions.where((tx) {
      if (tx.isDeleted) return false;
      final matchesSearch = tx.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final isAllFilter = _selectedFilter == 'All' || _selectedFilter == 'ሁሉም' || _selectedFilter == 'Hunda' || _selectedFilter == 'ኩሉ' || _selectedFilter == 'الكل' || _selectedFilter == '全部';
      return matchesSearch && (isAllFilter || tx.category == _selectedFilter);
    }).toList();
  }

  List<PieChartSectionData> _generateChartSections(List<Transaction> transactions) {
    final Map<String, double> categoryTotals = {};
    double totalChartVolume = 0.0;

    for (var tx in transactions) {
      if (!tx.isDeleted && !tx.isIncome) {
        categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0.0) + tx.amount;
        totalChartVolume += tx.amount;
      }
    }

    if (totalChartVolume == 0.0) return [];

    return categoryTotals.entries.map((entry) {
      final double percentage = (entry.value / totalChartVolume) * 100;
      return PieChartSectionData(
        color: getCategoryColor(entry.key),
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 32,
        showTitle: true,
        titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  List<BarChartGroupData> _generateWeeklyBarGroups(List<Transaction> transactions) {
    List<double> weeklySums = [0.0, 0.0, 0.0, 0.0];
    final now = DateTime.now();

    for (var tx in transactions) {
      if (!tx.isDeleted && !tx.isIncome && tx.date.year == now.year && tx.date.month == now.month) {
        int day = tx.date.day;
        if (day <= 7) {
          weeklySums[0] += tx.amount;
        } else if (day <= 14) {
          weeklySums[1] += tx.amount;
        } else if (day <= 21) {
          weeklySums[2] += tx.amount;
        } else {
          weeklySums[3] += tx.amount;
        }
      }
    }

    return List.generate(4, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: weeklySums[index],
            color: index == 3 ? Colors.orangeAccent : const Color(0xFF00796B),
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          )
        ],
      );
    });
  }

  Future<void> _confirmAndTrash(Transaction tx, Map<String, String> strings) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings['delete_confirm_title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(strings['delete_confirm_msg']!),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(strings['cancel']!, style: const TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent, foregroundColor: Colors.white),
            child: Text(strings['delete']!),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        tx.isDeleted = true;
        tx.save();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${tx.title}" moved to Recycle Bin!')));
      }
    }
  }

  void _showAddTransactionBottomSheet() {
    final strings = localizedValues[_currentLanguage]!;
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    bool isIncomeSelected = false;
    DateTime selectedDate = DateTime.now();
    bool displayAsEthiopianCalendar = true;

    List<String> getTargetCategories(bool isPersonal, bool isIncome) {
      if (isPersonal) {
        return isIncome
            ? ['Salary', 'Investment', 'Gift', 'Freelance', 'Other']
            : ['Food', 'Transport', 'Shopping', 'Other'];
      } else {
        return isIncome
            ? ['Sales Revenue', 'Service Income', 'Investment Income', 'Other Income']
            : ['Employee Salaries', 'Operating Expenses', 'Inventory / Purchases', 'Marketing & Other'];
      }
    }

    String activeSelectedCategory = getTargetCategories(_isPersonalProfile, isIncomeSelected).first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final operationalCategories = getTargetCategories(_isPersonalProfile, isIncomeSelected);

          if (!operationalCategories.contains(activeSelectedCategory)) {
            activeSelectedCategory = operationalCategories.first;
          }

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(strings['add_tx_title']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(strings['expense']!)),
                          selected: !isIncomeSelected,
                          selectedColor: Colors.redAccent,
                          labelStyle: TextStyle(color: !isIncomeSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
                          onSelected: (val) {
                            setModalState(() {
                              isIncomeSelected = false;
                              activeSelectedCategory = getTargetCategories(_isPersonalProfile, false).first;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(strings['income']!)),
                          selected: isIncomeSelected,
                          selectedColor: Colors.green,
                          labelStyle: TextStyle(color: isIncomeSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
                          onSelected: (val) {
                            setModalState(() {
                              isIncomeSelected = true;
                              activeSelectedCategory = getTargetCategories(_isPersonalProfile, true).first;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(labelText: strings['description']!, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.description)),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: strings['amount']!, prefixText: "$_currentCurrency ", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.attach_money)),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: activeSelectedCategory,
                    decoration: InputDecoration(labelText: strings['category']!, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.category)),
                    items: operationalCategories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                    onChanged: (val) => setModalState(() => activeSelectedCategory = val!),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(strings['selected_date']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(
                            displayAsEthiopianCalendar ? formatToEthiopian(selectedDate) : formatToGregorian(selectedDate),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF00796B)),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(strings['choose_date']!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Display Calendar Mode:", style: TextStyle(fontWeight: FontWeight.w500)),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text("🇪🇹 Local EC"),
                            selected: displayAsEthiopianCalendar,
                            onSelected: (val) => setModalState(() => displayAsEthiopianCalendar = true),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text("🌐 Global GC"),
                            selected: !displayAsEthiopianCalendar,
                            onSelected: (val) => setModalState(() => displayAsEthiopianCalendar = false),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00796B), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        final titleStr = titleController.text.trim();
                        final parsedAmount = double.tryParse(amountController.text.trim());

                        if (titleStr.isEmpty || parsedAmount == null || parsedAmount <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings['form_error']!)));
                          return;
                        }

                        _addNewTransaction(titleStr, parsedAmount, activeSelectedCategory, isIncomeSelected, selectedDate, displayAsEthiopianCalendar);
                        Navigator.pop(context);
                      },
                      child: Text(strings['save_btn']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = localizedValues[_currentLanguage] ?? localizedValues['en']!;
    final currentBox = _getBoxForProfile(_isPersonalProfile);

    double totalIncome = 0.0;
    double totalExpenses = 0.0;
    for (var tx in currentBox.values) {
      if (!tx.isDeleted) {
        if (tx.isIncome) {
          totalIncome += tx.amount;
        } else {
          totalExpenses += tx.amount;
        }
      }
    }
    double totalBalance = totalIncome - totalExpenses;

    final allFilteredList = _getFilteredTransactions(currentBox.values.toList()).reversed.toList();
    final chartSections = _generateChartSections(currentBox.values.toList());
    final currentMonthExpenses = _calculateCurrentMonthExpenses();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(strings['app_title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: Color(0xFF00796B)),
            onPressed: syncDataToFirebaseCloud,
            tooltip: 'Sync Cloud',
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
            onPressed: () => _generateAndDownloadPDF(allFilteredList),
            tooltip: 'Export PDF',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.blueGrey),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => RecycleBinScreen(isPersonalProfile: _isPersonalProfile, currentLanguage: _currentLanguage))),
            tooltip: 'Recycle Bin',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black87),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (ctx) => const SettingsScreen()));
              _loadStoredPreferences();
            },
            tooltip: 'App Settings',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _isPersonalProfile = !_isPersonalProfile;
                        _resetCategoryPills();
                      });
                    },
                    icon: Icon(_isPersonalProfile ? Icons.person_pin : Icons.domain, color: const Color(0xFF00796B)),
                    label: Text(
                      _isPersonalProfile ? strings['personal_profile']! : strings['company_profile']!,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00796B), fontSize: 15),
                    ),
                  ),
                  Chip(
                    label: Text("Target Limit: ${_activeBudgetLimit.toStringAsFixed(0)} $_currentCurrency"),
                    backgroundColor: Colors.grey.shade100,
                    side: BorderSide(color: Colors.grey.shade300),
                  )
                ],
              ),
            ),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00796B), Color(0xFF004D40)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: const Color(0xFF00796B).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  Text(strings['total_balance']!, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('${totalBalance.toStringAsFixed(2)} $_currentCurrency', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Icon(Icons.arrow_downward, color: Colors.greenAccent, size: 18)),
                          const SizedBox(width: 8),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(strings['income']!, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                            Text('${totalIncome.toStringAsFixed(1)} $_currentCurrency', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ]),
                        ],
                      ),
                      Row(
                        children: [
                          const CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Icon(Icons.arrow_upward, color: Colors.redAccent, size: 18)),
                          const SizedBox(width: 8),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(strings['expense']!, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                            Text('${totalExpenses.toStringAsFixed(1)} $_currentCurrency', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ]),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),

            BudgetProgressBar(
              totalSpent: currentMonthExpenses,
              budgetLimit: _activeBudgetLimit,
              currency: _currentCurrency,
            ),

            if (currentBox.values.where((tx) => !tx.isDeleted && !tx.isIncome).isNotEmpty)
              DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      indicatorColor: Color(0xFF00796B),
                      labelColor: Color(0xFF00796B),
                      unselectedLabelColor: Colors.grey,
                      tabs: [
                        Tab(icon: Icon(Icons.pie_chart), text: "Breakdown"),
                        Tab(icon: Icon(Icons.bar_chart), text: "Trends Analysis"),
                      ],
                    ),
                    SizedBox(
                      height: 140,
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          // TAB 1: PIE CHART
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 85,
                                  height: 85,
                                  child: PieChart(
                                    PieChartData(
                                      sections: chartSections,
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 24),
                                const Text(
                                  "Monthly Outflow\nBreakdown",
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                              ],
                            ),
                          ),

                          // TAB 2: BAR CHART (WEEKLY TREND ANALYSIS)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(32, 16, 32, 4),
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: currentBox.values
                                    .where((tx) => !tx.isDeleted && !tx.isIncome)
                                    .fold<double>(0, (max, tx) => tx.amount > max ? tx.amount : max) * 1.2,
                                barTouchData: BarTouchData(enabled: true),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (double value, TitleMeta meta) {
                                        const style = TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 11);
                                        switch (value.toInt()) {
                                          case 0: return const Text('Wk 1', style: style);
                                          case 1: return const Text('Wk 2', style: style);
                                          case 2: return const Text('Wk 3', style: style);
                                          case 3: return const Text('Wk 4', style: style);
                                          default: return const Text('', style: style);
                                        }
                                      },
                                    ),
                                  ),
                                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barGroups: _generateWeeklyBarGroups(currentBox.values.toList()),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: strings['search_hint']!,
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF00796B)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    strings['all_pill']!,
                    ...(_isPersonalProfile
                        ? ['Food', 'Transport', 'Shopping', 'Salary', 'Freelance', 'Gift', 'Investment', 'Other']
                        : ['Sales Revenue', 'Service Income', 'Investment Income', 'Other Income', 'Employee Salaries', 'Operating Expenses', 'Inventory / Purchases', 'Marketing & Other', 'Other'])
                  ].map((category) {
                    final bool isSelected = _selectedFilter == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(category, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600, fontSize: 13)),
                        selected: isSelected,
                        selectedColor: const Color(0xFF00796B),
                        backgroundColor: Colors.white,
                        showCheckmark: true,
                        checkmarkColor: Colors.white,
                        side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey.shade300, width: 1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                        onSelected: (bool selected) {
                          if (selected) setState(() => _selectedFilter = category);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            allFilteredList.isEmpty
                ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Center(child: Text(strings['no_matching_results']!, style: const TextStyle(color: Colors.grey, fontSize: 15))),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              itemCount: allFilteredList.length,
              itemBuilder: (ctx, idx) {
                final tx = allFilteredList[idx];
                final dateString = tx.displayAsEthiopian ? formatToEthiopian(tx.date) : formatToGregorian(tx.date);

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.only(left: 14, right: 6, top: 4, bottom: 4),
                    leading: CircleAvatar(
                      backgroundColor: getCategoryColor(tx.category).withOpacity(0.12),
                      child: Icon(getCategoryIcon(tx.category), color: getCategoryColor(tx.category)),
                    ),
                    title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$dateString • ${tx.category}', style: const TextStyle(fontSize: 12, color: Colors.grey)),

                    // --- UPDATED: Combined trailing row that contains the amount AND the requested delete trash button button ---
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${tx.isIncome ? '+' : '-'}${tx.amount.toStringAsFixed(2)} $_currentCurrency',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: tx.isIncome ? Colors.green : Colors.redAccent),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                          tooltip: 'Move to Trash',
                          onPressed: () => _confirmAndTrash(tx, strings),
                        ),
                      ],
                    ),
                    onLongPress: () => _confirmAndTrash(tx, strings),
                  ),
                );
              },
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        onPressed: _showAddTransactionBottomSheet,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SharedPreferences _prefs;
  bool _isLoading = true;

  bool _notificationsEnabled = true;
  int _reminderHour = 20;
  int _reminderMinute = 0;
  String _selectedLanguage = 'en';
  String _selectedCurrency = 'Br';
  int _logoutMinutes = 5;

  final _personalBudgetController = TextEditingController();
  final _companyBudgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettingsData();
  }

  Future<void> _loadSettingsData() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = _prefs.getBool('notif_enabled') ?? true;
      _reminderHour = _prefs.getInt('notif_hour') ?? 20;
      _reminderMinute = _prefs.getInt('notif_minute') ?? 0;
      _selectedLanguage = _prefs.getString('app_lang') ?? 'en';
      _selectedCurrency = _prefs.getString('app_currency') ?? 'Br';
      _logoutMinutes = _prefs.getInt('auto_logout_time') ?? 5;

      double personalVal = _prefs.getDouble('budget_personal') ?? 2000.00;
      double companyVal = _prefs.getDouble('budget_company') ?? 15000.00;

      _personalBudgetController.text = personalVal.toStringAsFixed(0);
      _companyBudgetController.text = companyVal.toStringAsFixed(0);
      _isLoading = false;
    });
  }

  Future<void> _saveAndApplySettings() async {
    await _prefs.setBool('notif_enabled', _notificationsEnabled);
    await _prefs.setInt('notif_hour', _reminderHour);
    await _prefs.setInt('notif_minute', _reminderMinute);
    await _prefs.setString('app_lang', _selectedLanguage);
    await _prefs.setString('app_currency', _selectedCurrency);
    await _prefs.setInt('auto_logout_time', _logoutMinutes);

    final parsedPersonal = double.tryParse(_personalBudgetController.text) ?? 2000.00;
    final parsedCompany = double.tryParse(_companyBudgetController.text) ?? 15000.00;

    await _prefs.setDouble('budget_personal', parsedPersonal);
    await _prefs.setDouble('budget_company', parsedCompany);

    if (!kIsWeb) {
      if (_notificationsEnabled) {
        scheduleDailyReminder(_reminderHour, _reminderMinute);
      } else {
        await flutterLocalNotificationsPlugin.cancel(0);
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuration settings saved successfully!')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _handleDataWipe() async {
    bool? confirmWipe = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear Ledger Databases?", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
        content: const Text("This action will erase ALL logged transactions permanently across both profiles. This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Wipe Everything", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmWipe == true) {
      await Hive.box<Transaction>('personal_box').clear();
      await Hive.box<Transaction>('company_box').clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All database logs cleared completely.")));
        Navigator.pop(context);
      }
    }
  }

  String _formatTimeDisplay(int hour, int minute) {
    final String minStr = minute < 10 ? '0$minute' : '$minute';
    final String period = hour >= 12 ? 'PM' : 'AM';
    final int displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minStr $period';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF00796B))));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Preferences & Settings", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Reminder Notifications", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00796B), letterSpacing: 1)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text("Daily Expense Reminder", style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text("Receive alerts to log transaction history entries daily"),
                      value: _notificationsEnabled,
                      activeColor: const Color(0xFF00796B),
                      onChanged: (val) => setState(() => _notificationsEnabled = val),
                    ),
                    if (_notificationsEnabled) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        title: const Text("Reminder Time Scheduled", style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text("Notification rings at: ${_formatTimeDisplay(_reminderHour, _reminderMinute)}"),
                        trailing: const Icon(Icons.access_time, color: Color(0xFF00796B)),
                        onTap: () async {
                          final TimeOfDay? pickedTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
                          );
                          if (pickedTime != null) {
                            setState(() {
                              _reminderHour = pickedTime.hour;
                              _reminderMinute = pickedTime.minute;
                            });
                          }
                        },
                      )
                    ]
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text("Security Settings", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00796B), letterSpacing: 1)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: DropdownButtonFormField<int>(
                  value: _logoutMinutes,
                  decoration: const InputDecoration(
                    labelText: "Auto-Logout Session Lockout",
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.security, color: Color(0xFF00796B)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text("1 Minute Inactivity")),
                    DropdownMenuItem(value: 3, child: Text("3 Minutes Inactivity")),
                    DropdownMenuItem(value: 5, child: Text("5 Minutes Inactivity")),
                    DropdownMenuItem(value: 10, child: Text("10 Minutes Inactivity")),
                    DropdownMenuItem(value: 0, child: Text("Never Lock Automatically")),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _logoutMinutes = val);
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text("Profile Target Spending Budgets", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00796B), letterSpacing: 1)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _personalBudgetController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Personal Monthly Budget Limit ($_selectedCurrency)",
                        prefixIcon: const Icon(Icons.person, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _companyBudgetController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Company Monthly Budget Limit ($_selectedCurrency)",
                        prefixIcon: const Icon(Icons.domain, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text("Language Localization", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00796B), letterSpacing: 1)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: DropdownButtonFormField<String>(
                  value: _selectedLanguage,
                  decoration: const InputDecoration(border: InputBorder.none, prefixIcon: Icon(Icons.g_translate, color: Color(0xFF00796B))),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text("English")),
                    DropdownMenuItem(value: 'am', child: Text("አማርኛ (Amharic)")),
                    DropdownMenuItem(value: 'om', child: Text("Afaan Oromoo")),
                    DropdownMenuItem(value: 'ti', child: Text("ትግርኛ (Tigrinya)")),
                    DropdownMenuItem(value: 'ar', child: Text("العربية (Arabic)")),
                    DropdownMenuItem(value: 'zh', child: Text("中文 (Chinese)")),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedLanguage = val);
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text("Base Currency Unit", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00796B), letterSpacing: 1)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: DropdownButtonFormField<String>(
                  value: _selectedCurrency,
                  decoration: const InputDecoration(border: InputBorder.none, prefixIcon: Icon(Icons.monetization_on_outlined, color: Color(0xFF00796B))),
                  items: const [
                    DropdownMenuItem(value: 'Br', child: Text("ETB - Ethiopian Birr (ብር)")),
                    DropdownMenuItem(value: '\$', child: Text("USD - United States Dollar (\$)")),
                    DropdownMenuItem(value: '€', child: Text("EUR - Euro Zone Currency (€)")),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCurrency = val);
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text("System Data Maintenance", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00796B), letterSpacing: 1)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.redAccent.withOpacity(0.2))),
              child: ListTile(
                title: const Text("Clear All App Data", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                subtitle: const Text("Delete transactions logs locally from scratch instantly"),
                trailing: const Icon(Icons.delete_forever_outlined, color: Colors.red),
                onTap: _handleDataWipe,
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveAndApplySettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                child: const Text("Save & Apply Preferences", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class RecycleBinScreen extends StatefulWidget {
  final bool isPersonalProfile;
  final String currentLanguage;
  const RecycleBinScreen({super.key, required this.isPersonalProfile, required this.currentLanguage});

  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends State<RecycleBinScreen> {
  @override
  Widget build(BuildContext context) {
    final strings = localizedValues[widget.currentLanguage] ?? localizedValues['en']!;
    final targetBox = widget.isPersonalProfile ? Hive.box<Transaction>('personal_box') : Hive.box<Transaction>('company_box');
    final trashList = targetBox.values.where((tx) => tx.isDeleted).toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings['recycle_bin_title']!)),
      body: trashList.isEmpty
          ? Center(child: Text(strings['recycle_empty']!, style: const TextStyle(color: Colors.grey, fontSize: 16)))
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: trashList.length,
        itemBuilder: (ctx, idx) {
          final tx = trashList[idx];
          return Card(
            color: Colors.orange.shade50,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.lineThrough)),
              subtitle: Text('${tx.amount.toStringAsFixed(2)} • ${tx.category}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.restore_from_trash, color: Colors.green),
                    onPressed: () {
                      setState(() {
                        tx.isDeleted = false;
                        tx.save();
                      });
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings['restored_msg']!)));
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                    onPressed: () {
                      setState(() {
                        tx.delete();
                      });
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings['perm_deleted_msg']!)));
                    },
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}