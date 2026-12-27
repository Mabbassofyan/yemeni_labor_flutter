import 'package:flutter/material.dart';
import 'law_page.dart';
import 'huqooqi_extras.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const LaborApp());

const green = Color(0xFF0B3D2E);
const source = 'https://www.yemenilaw.com/library/yemeni-laws/qanun-alamal/';
String money(double n) => '${n.toStringAsFixed(2)} ر.ي';
String date(DateTime d) => '${d.day}/${d.month}/${d.year}';

class LaborApp extends StatefulWidget {
  const LaborApp({super.key});
  @override
  State<LaborApp> createState() => _LaborAppState();
}

class _LaborAppState extends State<LaborApp> {
  bool darkMode = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'حقوقي | قانون العمل اليمني',
        themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: green),
          scaffoldBackgroundColor: const Color(0xFFF1F7F4),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF65B69A),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF101C19),
          cardTheme: const CardThemeData(color: Color(0xFF1C302A)),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF153D32),
            foregroundColor: Colors.white,
          ),
        ),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: Home(
          darkMode: darkMode,
          onDarkModeChanged: (value) => setState(() => darkMode = value),
        ),
      );
}

class SettingsPage extends StatelessWidget {
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  const SettingsPage({super.key, required this.darkMode, required this.onDarkModeChanged});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الإعدادات')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: SwitchListTile(
                secondary: Icon(darkMode ? Icons.dark_mode : Icons.light_mode),
                title: const Text('الوضع الداكن'),
                subtitle: Text(darkMode ? 'الوضع الداكن مفعّل' : 'الوضع الفاتح مفعّل'),
                value: darkMode,
                onChanged: onDarkModeChanged,
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('يتم الاحتفاظ باختيار المظهر أثناء تشغيل التطبيق فقط.'),
            ),
          ],
        ),
      );
}

class Contract {
  Contract();
  String name = '';
  DateTime start = DateTime.now();
  DateTime? end;
  bool fixed = false;

  double base = 0;
  double housing = 0;
  double transport = 0;
  double other = 0;

  double get total => base + housing + transport + other;

  Map<String, dynamic> toJson() => {
    'name': name,
    'start': start.toIso8601String(),
    'end': end?.toIso8601String(),
    'fixed': fixed,
    'base': base,
    'housing': housing,
    'transport': transport,
    'other': other,
  };

  factory Contract.fromJson(Map<String, dynamic> json) {
    return Contract()
      ..name = json['name'] ?? ''
      ..start = DateTime.parse(json['start'])
      ..end = json['end'] == null
          ? null
          : DateTime.parse(json['end'])
      ..fixed = json['fixed'] ?? false
      ..base = (json['base'] as num).toDouble()
      ..housing = (json['housing'] as num).toDouble()
      ..transport = (json['transport'] as num).toDouble()
      ..other = (json['other'] as num).toDouble();
  }
}

class ReportLine {
  final String name, article, explanation;
  final double amount;
  final bool conditional;
  const ReportLine(this.name, this.article, this.amount, this.explanation,
      {this.conditional = false});
}

class LaborReport {
  final String employee, caseName;
  final DateTime created;
  final List<ReportLine> lines;
  LaborReport(this.employee, this.caseName, this.lines) : created = DateTime.now();
  double get confirmed => lines
      .where((e) => !e.conditional)
      .fold<double>(0, (sum, e) => sum + e.amount);
  double get conditional => lines
      .where((e) => e.conditional)
      .fold<double>(0, (sum, e) => sum + e.amount);
  double get total => confirmed + conditional;
}

class Home extends StatefulWidget {
  const Home({super.key, required this.darkMode, required this.onDarkModeChanged});
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  final contracts = <Contract>[];
  final reports = <LaborReport>[];

  @override
void initState() {
  super.initState();
  loadContracts();
}

Future<void> loadContracts() async {
  final prefs = await SharedPreferences.getInstance();

  final saved = prefs.getString('saved_contracts');

  if (saved == null) return;

  final List<dynamic> decoded = jsonDecode(saved);

  if (!mounted) return;

  setState(() {
    contracts.clear();

    contracts.addAll(
      decoded.map(
        (item) => Contract.fromJson(
          Map<String, dynamic>.from(item),
        ),
      ),
    );
  });
}

Future<void> saveContracts() async {
  final prefs = await SharedPreferences.getInstance();

  final encoded = jsonEncode(
    contracts.map((contract) => contract.toJson()).toList(),
  );

  await prefs.setString('saved_contracts', encoded);
}
  Future<void> addContract() async {
  final contract = await Navigator.push<Contract>(
    context,
    MaterialPageRoute(
      builder: (_) => const ContractWizard(),
    ),
  );

  if (!mounted || contract == null) return;

  setState(() {
    contracts.add(contract);
  });

  await saveContracts();
}

  Future<void> openCase(CalcCase selected) async {
    final report = await Navigator.push<LaborReport>(
      context,
      MaterialPageRoute(builder: (_) => CaseCalculator(type: selected)),
    );
    if (!mounted || report == null) return;
    setState(() => reports.add(report));
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => ReportPage(report: report)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      LawPage(onCalculator: (type) {
        for (final item in CalcCase.values) {
          if (item.name == type) {
            openCase(item);
            return;
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الحاسبة المطلوبة غير متاحة')),
        );
      }),
      CalculatorPage(onSelect: openCase),
      WalletPage(contracts: contracts, reports: reports, onAdd: addContract),
      const HuqooqiAboutPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: Text(['نظام العمل اليمني', 'الحاسبات الذكية', 'محفظتي', 'حول التطبيق'][tab]),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsPage(
                  darkMode: widget.darkMode,
                  onDarkModeChanged: widget.onDarkModeChanged,
                ),
              ),
            ),
          ),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'القانون'),
          NavigationDestination(icon: Icon(Icons.calculate), label: 'الحاسبة'),
          NavigationDestination(icon: Icon(Icons.work), label: 'محفظتي'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'حول'),
        ],
      ),
      floatingActionButton: tab == 2
          ? FloatingActionButton(
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: addContract,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class SourcePage extends StatelessWidget {
  const SourcePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المصدر القانوني')),
        body: Padding(
          padding: EdgeInsets.all(24),
          child: SelectableText(
            'المصدر: مكتبة القانون اليمني\n\n$source\n\nافتح الرابط في متصفحك للاطلاع على النص الكامل.',
          ),
        ),
      );
}

enum CalcCase { all, service, dismissal, notice, leave, overtime, night }

extension CaseDetails on CalcCase {
  String get title => switch (this) {
        CalcCase.all => 'الحساب الشامل للمستحقات',
        CalcCase.service => 'مكافأة نهاية الخدمة',
        CalcCase.dismissal => 'تعويض الفصل التعسفي',
        CalcCase.notice => 'بدل الإشعار',
        CalcCase.leave => 'مستحقات الإجازات',
        CalcCase.overtime => 'تعويض العمل الإضافي',
        CalcCase.night => 'بدل العمل الليلي',
      };
  String get article => switch (this) {
        CalcCase.all => '38، 39، 56، 57، 79، 120',
        CalcCase.service => '120',
        CalcCase.dismissal => '39',
        CalcCase.notice => '38',
        CalcCase.leave => '79',
        CalcCase.overtime => '56',
        CalcCase.night => '57',
      };
  IconData get icon => switch (this) {
        CalcCase.all => Icons.account_balance_wallet,
        CalcCase.service => Icons.work_outline,
        CalcCase.dismissal => Icons.balance,
        CalcCase.notice => Icons.notifications_outlined,
        CalcCase.leave => Icons.calendar_month,
        CalcCase.overtime => Icons.access_time,
        CalcCase.night => Icons.nightlight_round,
      };
}

class CalculatorPage extends StatelessWidget {
  final void Function(CalcCase) onSelect;
  const CalculatorPage({super.key, required this.onSelect});
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(children: [
              Icon(Icons.calculate, color: Colors.white, size: 34),
              SizedBox(height: 8),
              Text('حاسبات ذكية',
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              Text('أدوات تقديرية لمعرفة حقوقك ومستحقاتك المالية وفق قانون العمل اليمني',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 15)),
            ]),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Text('اختر نوع الحساب المناسب لك. يمكنك حساب كل مستحق على حدة أو استخدام الحساب الشامل.'),
            ),
          ),
          const SizedBox(height: 12),
          ...CalcCase.values.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: item == CalcCase.all
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).cardColor,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    leading: Icon(item.icon, color: Theme.of(context).colorScheme.primary, size: 31),
                    title: Text(item.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    subtitle: Text(item == CalcCase.all
                        ? 'جميع أنواع المستحقات في تقرير واحد'
                        : 'المادة (${item.article})'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => onSelect(item),
                  ),
                ),
              )),
        ],
      );
}

// Calendar-year fraction for a transparent approximation of service duration.
// This is not a legal determination of the applicable service award.
double calculateServiceYears(DateTime start, DateTime end) {
  final a = DateTime(start.year, start.month, start.day);
  final b = DateTime(end.year, end.month, end.day);
  if (b.isBefore(a)) return 0;
  DateTime anniversary(int year) {
    final lastDay = DateTime(year, a.month + 1, 0).day;
    return DateTime(year, a.month, a.day.clamp(1, lastDay));
  }
  var fullYears = b.year - a.year;
  if (anniversary(b.year).isAfter(b)) fullYears--;
  final previous = anniversary(a.year + fullYears);
  final next = anniversary(a.year + fullYears + 1);
  return fullYears + b.difference(previous).inDays / next.difference(previous).inDays;
}

class CaseCalculator extends StatefulWidget {
  final CalcCase type;
  const CaseCalculator({super.key, required this.type});
  @override
  State<CaseCalculator> createState() => _CaseCalculatorState();
}

class _CaseCalculatorState extends State<CaseCalculator> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final basic = TextEditingController(text: '150000');
  final full = TextEditingController(text: '150000');
  final leave = TextEditingController(text: '0');
  final noticeDays = TextEditingController(text: '0');
  final overtime = TextEditingController(text: '0');
  final nightOvertime = TextEditingController(text: '0');
  final holidayOvertime = TextEditingController(text: '0');
  final workingDays = TextEditingController(text: '26');
  final dailyHours = TextEditingController(text: '8');
  final nightDays = TextEditingController(text: '0');
  final awardedMonths = TextEditingController(text: '0');
  DateTime start = DateTime(2020, 1, 1);
  DateTime end = DateTime.now();
  bool insurance = true;
  bool leavePayable = false;
  bool noticePayable = false;
  bool dismissalApplicable = false;

  double value(TextEditingController controller) => double.parse(controller.text.trim());
  bool get all => widget.type == CalcCase.all;
  bool includes(CalcCase item) => all || widget.type == item;

  Widget field(String label, TextEditingController controller,
      {String? hint, bool integerOnly = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: !integerOnly),
          decoration: InputDecoration(
            labelText: label,
            helperText: hint,
            border: const OutlineInputBorder(),
          ),
          validator: (input) {
            final number = double.tryParse(input?.trim() ?? '');
            if (number == null || !number.isFinite || number < 0 || number > 1000000000) {
              return 'أدخل رقماً صالحاً غير سالب';
            }
            if (integerOnly && number != number.truncateToDouble()) {
              return 'يجب إدخال عدد صحيح';
            }
            return null;
          },
        ),
      );

  Future<void> pick(bool first) async {
    final current = first ? start : end;
    final initial = current.isBefore(DateTime(1950))
        ? DateTime(1950)
        : current.isAfter(DateTime(2100))
            ? DateTime(2100)
            : current;
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (first) {
        start = selected;
      } else {
        end = selected;
      }
    });
  }

  void message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  void calculate() {
    if (!(form.currentState?.validate() ?? false)) return;
    if (includes(CalcCase.service) && end.isBefore(start)) {
      message('تاريخ النهاية يسبق البداية');
      return;
    }
    if (includes(CalcCase.overtime) &&
        (value(workingDays) <= 0 || value(dailyHours) <= 0)) {
      message('يجب أن تكون أيام العمل وساعاته أكبر من صفر');
      return;
    }
    if (includes(CalcCase.dismissal) &&
        dismissalApplicable && value(awardedMonths) > 6) {
      message('الحد الأعلى المدخل لتعويض المادة 39 هو أجر ستة أشهر');
      return;
    }

    final lines = <ReportLine>[];
    final b = value(basic);
    final f = value(full);

    if (includes(CalcCase.service) && !insurance) {
      final years = calculateServiceYears(start, end);
      lines.add(ReportLine(
        'مكافأة نهاية الخدمة (تقديرية)', '120', f * years,
        'آخر أجر شهري × مدة الخدمة التقريبية (${years.toStringAsFixed(3)} سنة). تحقق من الأجر المعتمد ونظام التأمينات والضوابط القانونية.',
        conditional: true,
      ));
    }
    if (includes(CalcCase.notice) && noticePayable) {
      lines.add(ReportLine(
        'بدل الإشعار (تقديري)', '38', f * value(noticeDays) / 30,
        'الأجر الشهري ÷ 30 × أيام الإشعار المدخلة. تحقق من فئة الأجر ومدة الإشعار القانونية.',
        conditional: true,
      ));
    }
    if (includes(CalcCase.dismissal) && dismissalApplicable) {
      final months = value(awardedMonths);
      lines.add(ReportLine(
        'تعويض الفصل التعسفي (مشروط)', '39', f * months,
        'الأجر الشهري × $months أشهر. المبلغ الفعلي تحدده الجهة المختصة، ولا يمثل هذا الحساب حكماً أو استحقاقاً مؤكداً.',
        conditional: true,
      ));
    }
    if (includes(CalcCase.leave) && leavePayable) {
      lines.add(ReportLine(
        'قيمة الإجازات غير المستخدمة (مشروطة)', '79', f * value(leave) / 30,
        'الأجر الشهري ÷ 30 × أيام الإجازة. تقدير حسابي فقط؛ لا يعني استحقاق التعويض النقدي تلقائياً.',
        conditional: true,
      ));
    }
    if (includes(CalcCase.overtime)) {
      final hourly = b / (value(workingDays) * value(dailyHours));
      final amount = hourly *
          (1.5 * value(overtime) +
              2 * (value(nightOvertime) + value(holidayOvertime)));
      lines.add(ReportLine(
        'أجر العمل الإضافي (تقديري)', '56', amount,
        'الأجر الأساسي ÷ (أيام العمل الشهرية × الساعات اليومية)، مع معامل 1.5 أو 2 حسب نوع الساعات. قد توجد مستحقات أخرى للعطل.',
        conditional: true,
      ));
    }
    if (includes(CalcCase.night)) {
      final amount = value(nightDays) > 10 ? b * 0.15 : 0.0;
      lines.add(ReportLine(
        'بدل العمل الليلي (تقديري)', '57', amount,
        '15% من الأجر الأساسي عند تحقق شرط أكثر من عشرة أيام في الشهر؛ لا يجمع مع بدل النوبات.',
        conditional: true,
      ));
    }
    if (lines.isEmpty) {
      message('لم يتم تحديد مستحقات قابلة للحساب في هذه الحالة');
      return;
    }
    Navigator.pop(
      context,
      LaborReport(
        name.text.trim().isEmpty ? 'مستخدم التطبيق' : name.text.trim(),
        widget.type.title,
        lines,
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in [
      name, basic, full, leave, noticeDays, overtime, nightOvertime,
      holidayOvertime, workingDays, dailyHours, nightDays, awardedMonths,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.type.title),
          backgroundColor: green,
          foregroundColor: Colors.white,
        ),
        body: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(widget.type.title,
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 10),
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'اسم الموظف (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              field('آخر أجر شهري كامل (ريال يمني)', full),
              if (includes(CalcCase.overtime) || includes(CalcCase.night))
                field('الأجر الأساسي الشهري', basic),
              if (includes(CalcCase.service)) ...[
                OutlinedButton.icon(
                  onPressed: () => pick(true),
                  icon: const Icon(Icons.event),
                  label: Text('تاريخ بداية الخدمة: ${date(start)}'),
                ),
                OutlinedButton.icon(
                  onPressed: () => pick(false),
                  icon: const Icon(Icons.event),
                  label: Text('تاريخ نهاية الخدمة: ${date(end)}'),
                ),
                SwitchListTile(
                  title: const Text('مشمول بالتأمينات الاجتماعية أو بنظام أفضل'),
                  subtitle: const Text('عند التفعيل لا تحسب مكافأة المادة 120 تلقائياً'),
                  value: insurance,
                  onChanged: (v) => setState(() => insurance = v),
                ),
              ],
              if (includes(CalcCase.notice)) ...[
                SwitchListTile(
                  title: const Text('يوجد بدل إشعار مستحق وغير مدفوع'),
                  value: noticePayable,
                  onChanged: (v) => setState(() => noticePayable = v),
                ),
                if (noticePayable) field('أيام الإشعار غير المدفوعة', noticeDays, integerOnly: true),
              ],
              if (includes(CalcCase.dismissal)) ...[
                SwitchListTile(
                  title: const Text('توجد مطالبة بتعويض الفصل التعسفي'),
                  value: dismissalApplicable,
                  onChanged: (v) => setState(() => dismissalApplicable = v),
                ),
                if (dismissalApplicable)
                  field('أشهر التعويض المفترضة (0 إلى 6)', awardedMonths,
                      hint: 'قيمة افتراضية للتقدير وليست نتيجة قضائية'),
              ],
              if (includes(CalcCase.leave)) ...[
                SwitchListTile(
                  title: const Text('إدراج قيمة الإجازات كافتراض مشروط'),
                  subtitle: const Text('ليس حقاً نقدياً تلقائياً وفق المادة 79'),
                  value: leavePayable,
                  onChanged: (v) => setState(() => leavePayable = v),
                ),
                if (leavePayable) field('أيام الإجازة غير المستخدمة', leave, integerOnly: true),
              ],
              if (includes(CalcCase.overtime)) ...[
                field('عدد أيام العمل الشهرية', workingDays),
                field('عدد ساعات العمل اليومية', dailyHours),
                field('ساعات إضافية عادية', overtime),
                field('ساعات إضافية ليلية', nightOvertime),
                field('ساعات إضافية في الراحة والعطل', holidayOvertime),
              ],
              if (includes(CalcCase.night))
                field('عدد أيام العمل الليلي خلال الشهر', nightDays, integerOnly: true),
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('تنبيه: النتائج تقديرات حسابية مشروطة بالمدخلات وليست حكماً قضائياً أو استشارة قانونية. تحقق من النص القانوني والتعديلات السارية.'),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: calculate,
                icon: const Icon(Icons.calculate),
                label: const Text('احسب واعرض التقرير'),
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      );
}

class ReportPage extends StatelessWidget {
  final LaborReport report;
  const ReportPage({super.key, required this.report});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: green,
          foregroundColor: Colors.white,
          title: const Text('تقرير المستحقات والتعويضات'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(report.employee,
                      style: const TextStyle(color: Colors.white, fontSize: 23,
                          fontWeight: FontWeight.bold)),
                  Text(report.caseName, style: const TextStyle(color: Colors.white70)),
                  Text('تاريخ التقرير: ${date(report.created)}',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('النتيجة الحسابية التقديرية',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(money(report.total),
                        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('المبالغ غير المشروطة في النموذج: ${money(report.confirmed)}'),
                    Text('المبالغ المشروطة: ${money(report.conditional)}'),
                    const SizedBox(height: 8),
                    const Text('المجموع ليس مبلغاً مضموناً أو مستحقاً بحكم قضائي.'),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تفاصيل المستحقات',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                    ...report.lines.map((line) => ExpansionTile(
                          title: Text(line.name,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('المادة ${line.article}${line.conditional ? ' • مشروط وغير محسوم' : ''}'),
                          trailing: Text(money(line.amount),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(line.explanation),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
            ),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text('تنبيه قانوني: الحسابات تقديرية، وقد تختلف المستحقات وفق ظروف القضية والأجر المعتمد والنظام التأميني وقرارات الجهات المختصة. لا تعتمد عليها وحدها في المطالبات القانونية.'),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check),
              label: const Text('تم حفظ التقرير في محفظتي'),
            ),
          ],
        ),
      );
}

class WalletPage extends StatelessWidget {
  final List<Contract> contracts;
  final List<LaborReport> reports;
  final VoidCallback onAdd;
  const WalletPage({super.key, required this.contracts, required this.reports, required this.onAdd});
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text('تقارير',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          if (reports.isEmpty)
            const Card(child: ListTile(
              title: Text('لا توجد تقارير بعد'),
              subtitle: Text('استخدم الحاسبات الذكية لإنشاء تقرير'),
            )),
          ...reports.reversed.map((report) => Card(
                child: ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(report.caseName),
                  subtitle: Text('${report.employee} • ${date(report.created)}'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => ReportPage(report: report)),
                  ),
                ),
              )),
          const SizedBox(height: 18),
          const Text('عقود العمل',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          if (contracts.isEmpty)
            const Card(child: ListTile(title: Text('لا توجد عقود محفوظة بعد'))),
          ...contracts.map((contract) => Card(
                child: ListTile(
                  title: Text(contract.name.isEmpty ? 'عقد عمل' : contract.name),
                  subtitle: Text('من ${date(contract.start)} • ${contract.fixed ? 'محدد المدة' : 'غير محدد المدة'}'),
                  trailing: Text(money(contract.total)),
                ),
              )),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('إضافة عقد'),
          ),
          const SizedBox(height: 10),
          const Text('يتم حفظ العقود محلياً على جهازك حتى بعد إغلاق التطبيق.',),
        ],
      );
}

class ContractWizard extends StatefulWidget {
  const ContractWizard({super.key});
  @override
  State<ContractWizard> createState() => _ContractWizardState();
}

class _ContractWizardState extends State<ContractWizard> {
  final contract = Contract();
  int step = 0;
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: contract.name);
  late final base = TextEditingController(text: contract.base.toString());
  late final housing = TextEditingController(text: contract.housing.toString());
  late final transport = TextEditingController(text: contract.transport.toString());
  late final other = TextEditingController(text: contract.other.toString());

  Widget number(String label, TextEditingController controller) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          validator: (input) {
            final n = double.tryParse(input?.trim() ?? '');
            return n == null || !n.isFinite || n < 0 || n > 1000000000
                ? 'أدخل رقماً صالحاً غير سالب'
                : null;
          },
        ),
      );

  void saveAmounts() {
    contract.base = double.parse(base.text.trim());
    contract.housing = double.parse(housing.text.trim());
    contract.transport = double.parse(transport.text.trim());
    contract.other = double.parse(other.text.trim());
  }

  Future<void> chooseStart() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: contract.start,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (!mounted || selected == null) return;
    setState(() {
      contract.start = selected;
      if (contract.end != null && contract.end!.isBefore(selected)) {
        contract.end = null;
      }
    });
  }

  Future<void> chooseEnd() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: contract.end ?? contract.start,
      firstDate: contract.start,
      lastDate: DateTime(2100),
    );
    if (!mounted || selected == null) return;
    setState(() => contract.end = selected);
  }

  void next() {
    if (step == 0) {
      contract.name = name.text.trim();
      if (contract.fixed && contract.end == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدد تاريخ نهاية العقد')),
        );
        return;
      }
    }
    if (step == 1) {
      if (!(form.currentState?.validate() ?? false)) return;
      saveAmounts();
    }
    if (step < 2) {
      setState(() => step++);
    } else {
      Navigator.pop(context, contract);
    }
  }

  @override
  void dispose() {
    for (final controller in [name, base, housing, transport, other]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: green,
          foregroundColor: Colors.white,
          title: const Text('إضافة بيانات العقد'),
        ),
        body: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('الخطوة ${step + 1} من 3',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              if (step == 0) ...[
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'اسم الموظف / اسم العقد',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('عقد محدد المدة'),
                  value: contract.fixed,
                  onChanged: (v) => setState(() {
                    contract.fixed = v;
                    if (!v) contract.end = null;
                  }),
                ),
                ListTile(
                  title: Text('تاريخ المباشرة: ${date(contract.start)}'),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: chooseStart,
                ),
                if (contract.fixed)
                  ListTile(
                    title: Text('تاريخ النهاية: ${contract.end == null ? 'اختر التاريخ' : date(contract.end!)}'),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: chooseEnd,
                  ),
              ],
              if (step == 1) ...[
                number('الراتب الأساسي (ريال يمني)', base),
                number('بدل السكن', housing),
                number('بدل النقل', transport),
                number('بدلات أخرى', other),
              ],
              if (step == 2) ...[
                const Text('مراجعة بيانات العقد',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('الاسم: ${contract.name}'),
                Text('تاريخ المباشرة: ${date(contract.start)}'),
                if (contract.fixed && contract.end != null)
                  Text('تاريخ النهاية: ${date(contract.end!)}'),
                Text('نوع العقد: ${contract.fixed ? 'محدد' : 'غير محدد'}'),
                Text('إجمالي الأجر المدخل: ${money(contract.total)}'),
                const SizedBox(height: 12),
                const Text('سيتم حفظ العقد محلياً على جهازك.'),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: next,
                child: Text(step == 2 ? 'حفظ العقد' : 'التالي'),
              ),
              if (step > 0)
                TextButton(
                  onPressed: () => setState(() => step--),
                  child: const Text('السابق'),
                ),
            ],
          ),
        ),
      );
}
