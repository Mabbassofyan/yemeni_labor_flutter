import 'package:flutter/material.dart';
import 'law_page.dart';
import 'huqooqi_extras.dart';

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
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF65B69A), brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF101C19),
      cardTheme: const CardThemeData(color: Color(0xFF1C302A)),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF153D32), foregroundColor: Colors.white),
    ),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: Home(darkMode: darkMode, onDarkModeChanged: (value) => setState(() => darkMode = value)),
  );
}

class SettingsPage extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  const SettingsPage({super.key, required this.darkMode, required this.onDarkModeChanged});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  late bool enabled = widget.darkMode;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الإعدادات')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: SwitchListTile(
        secondary: Icon(enabled ? Icons.dark_mode : Icons.light_mode),
        title: const Text('الوضع الداكن'),
        subtitle: Text(enabled ? 'الوضع الداكن مفعّل' : 'الوضع الفاتح مفعّل'),
        value: enabled,
        onChanged: (v) { setState(() => enabled = v); widget.onDarkModeChanged(v); },
      )),
      const Padding(padding: EdgeInsets.all(12), child: Text('يتم الاحتفاظ باختيار المظهر أثناء تشغيل التطبيق. لا يتم حفظه بعد إغلاق التطبيق في هذه النسخة.')),
    ]),
  );
}

class Contract {
  String name = '';
  DateTime start = DateTime.now();
  DateTime? end;
  bool fixed = false;
  double base = 0, housing = 0, transport = 0, other = 0;
  double get total => base + housing + transport + other;
}

class ReportLine {
  final String name, article, explanation;
  final double amount;
  final bool conditional;
  const ReportLine(this.name, this.article, this.amount, this.explanation, {this.conditional = false});
}

class LaborReport {
  final String employee, caseName;
  final DateTime created;
  final List<ReportLine> lines;
  LaborReport(this.employee, this.caseName, this.lines) : created = DateTime.now();
  double get confirmed => lines.where((e) => !e.conditional).fold(0, (s, e) => s + e.amount);
  double get conditional => lines.where((e) => e.conditional).fold(0, (s, e) => s + e.amount);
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
  Future<void> addContract() async {
    final c = await Navigator.push<Contract>(context, MaterialPageRoute(builder: (_) => const ContractWizard()));
    if (c != null) setState(() => contracts.add(c));
  }
  void openCase(CalcCase c) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => CaseCalculator(
      type: c,
      onReport: (report) {
        setState(() => reports.add(report));
        Navigator.push(context, MaterialPageRoute(builder: (_) => ReportPage(report: report)));
      },
    )));
  }
  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      LawPage(
  onCalculator: (type) {
    final selected = CalcCase.values.firstWhere(
      (c) => c.name == type,
    );
    openCase(selected);
  },
),
      CalculatorPage(onSelect: openCase),
      WalletPage(contracts: contracts, reports: reports, onAdd: addContract),
      const HuqooqiAboutPage(),
    ];
    return Scaffold(
      appBar: AppBar(backgroundColor: green, foregroundColor: Colors.white, title: Text(['نظام العمل اليمني', 'الحاسبات الذكية', 'محفظتي', 'حول التطبيق'][tab]), actions: [IconButton(tooltip: 'الإعدادات', icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage(darkMode: widget.darkMode, onDarkModeChanged: widget.onDarkModeChanged))))]),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.menu_book), label: 'القانون'),
        NavigationDestination(icon: Icon(Icons.calculate), label: 'الحاسبة'),
        NavigationDestination(icon: Icon(Icons.work), label: 'محفظتي'),
        NavigationDestination(icon: Icon(Icons.info_outline), label: 'حول'),
      ]),
      floatingActionButton: tab == 2 ? FloatingActionButton(backgroundColor: green, foregroundColor: Colors.white, onPressed: addContract, child: const Icon(Icons.add)) : null,
    );
  }
}

class SourcePage extends StatelessWidget {
  const SourcePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('المصدر القانوني')), body: const Padding(padding: EdgeInsets.all(24), child: SelectableText('المصدر: مكتبة القانون اليمني\n\n$source\n\nافتح الرابط في متصفحك للاطلاع على النص الكامل.')));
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
    CalcCase.service => '120', CalcCase.dismissal => '39', CalcCase.notice => '38',
    CalcCase.leave => '79', CalcCase.overtime => '56', CalcCase.night => '57',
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
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(22)), child: const Column(children: [Icon(Icons.calculate, color: Colors.white, size: 34), SizedBox(height: 8), Text('حاسبات ذكية', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)), SizedBox(height: 12), Text('أدوات تقديرية لمعرفة حقوقك ومستحقاتك المالية وفق قانون العمل اليمني', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 15))])),
    const SizedBox(height: 16),
    Card(color: Theme.of(context).colorScheme.secondaryContainer, child: const Padding(padding: EdgeInsets.all(14), child: Text('اختر نوع الحساب المناسب لك. يمكنك حساب كل مستحق على حدة أو استخدام الحساب الشامل.'))),
    const SizedBox(height: 12),
    ...CalcCase.values.map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Card(color: c == CalcCase.all ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).cardColor, child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), leading: Icon(c.icon, color: green, size: 31), title: Text(c.title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 17)), subtitle: Text(c == CalcCase.all ? 'جميع أنواع المستحقات في تقرير واحد' : 'المادة (${c.article})'), trailing: const Icon(Icons.chevron_left), onTap: () => onSelect(c))))),
  ]);
}

class CaseCalculator extends StatefulWidget {
  final CalcCase type;
  final void Function(LaborReport) onReport;
  const CaseCalculator({super.key, required this.type, required this.onReport});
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
  DateTime start = DateTime(2020, 1, 1), end = DateTime.now();
  bool insurance = true, leavePayable = false, noticePayable = false, dismissalApplicable = false;
  double value(TextEditingController c) => double.parse(c.text);
  bool get all => widget.type == CalcCase.all;
  bool includes(CalcCase c) => all || widget.type == c;
  Widget field(String label, TextEditingController c, {String? hint}) => Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: label, helperText: hint, border: const OutlineInputBorder()), validator: (s) { final n = double.tryParse(s ?? ''); return n == null || !n.isFinite || n < 0 || n > 1000000000 ? 'أدخل رقماً صحيحاً غير سالب' : null; }));
  Future<void> pick(bool first) async {
    final d = await showDatePicker(context: context, initialDate: first ? start : end, firstDate: DateTime(1950), lastDate: DateTime(2100));
    if (d != null) setState(() { if (first) { start = d; } else { end = d; } });
  }
  void calculate() {
    if (!form.currentState!.validate()) return;
    if (end.isBefore(start)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تاريخ النهاية يسبق البداية'))); return; }
    final lines = <ReportLine>[];
    final b = value(basic), f = value(full);
    final years = end.difference(start).inDays / 365;
    if (includes(CalcCase.service) && !insurance) {
      lines.add(ReportLine('مكافأة نهاية الخدمة', '120', f * years, 'آخر أجر شهري × سنوات الخدمة التقريبية ($years). يلزم التحقق من مدة الخدمة والأجر المعتمد.'));
    }
    if (includes(CalcCase.notice) && noticePayable) {
      lines.add(ReportLine('بدل الإشعار', '38', f * value(noticeDays) / 30, 'الأجر الشهري ÷ 30 × أيام الإشعار غير المدفوعة. تحقق من مدة الإشعار المطبقة على نظام دفع الأجر.'));
    }
    if (includes(CalcCase.dismissal) && dismissalApplicable) {
      final months = value(awardedMonths);
      if (months > 6) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الحد الأقصى لتعويض المادة 39 هو أجر ستة أشهر'))); return; }
      lines.add(ReportLine('تعويض الفصل التعسفي (مشروط)', '39', f * months, 'الأجر الشهري × $months أشهر. المبلغ الفعلي تحدده لجنة التحكيم المختصة، ولا يتجاوز أجر ستة أشهر.', conditional: true));
    }
    if (includes(CalcCase.leave) && leavePayable) {
      lines.add(ReportLine('قيمة الإجازات غير المستخدمة (مشروطة)', '79', f * value(leave) / 30, 'الأجر الشهري ÷ 30 × أيام الإجازة. تقدير فقط؛ المادة 79 تمنع التنازل عن الإجازة مقابل تعويض نقدي، ويجب التحقق من سند الصرف.', conditional: true));
    }
    if (includes(CalcCase.overtime)) {
      final hourly = b / (value(workingDays) * value(dailyHours));
      final amount = hourly * (1.5 * value(overtime) + 2 * (value(nightOvertime) + value(holidayOvertime)));
      lines.add(ReportLine('أجر العمل الإضافي', '56', amount, 'الأجر الأساسي ÷ (أيام العمل الشهرية × الساعات اليومية) × ساعات الإضافي بمعامل 1.5 أو 2. الأجر الإضافي للعطل قد يستلزم إضافة أجر العطلة المستحق.'));
    }
    if (includes(CalcCase.night)) {
      final amount = value(nightDays) > 10 ? b * 0.15 : 0;
      lines.add(ReportLine('بدل العمل الليلي', '57', amount, '15% من الأجر الأساسي إذا تجاوز العمل الليلي عشرة أيام في الشهر؛ لا يجمع مع بدل النوبات.'));
    }
    if (lines.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لم يتم تحديد مستحقات قابلة للحساب في هذه الحالة'))); return; }
    widget.onReport(LaborReport(name.text.trim().isEmpty ? 'مستخدم التطبيق' : name.text.trim(), widget.type.title, lines));
  }
  @override
  void dispose() { for (final c in [name,basic,full,leave,noticeDays,overtime,nightOvertime,holidayOvertime,workingDays,dailyHours,nightDays,awardedMonths]) { c.dispose(); } super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.type.title), backgroundColor: green, foregroundColor: Colors.white), body: Form(key: form, child: ListView(padding: const EdgeInsets.all(18), children: [
    Text(widget.type.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: green)),
    const SizedBox(height: 10),
    TextFormField(controller: name, decoration: const InputDecoration(labelText: 'اسم الموظف (اختياري)', border: OutlineInputBorder())),
    const SizedBox(height: 12),
    field('آخر أجر شهري كامل (ريال يمني)', full),
    if (includes(CalcCase.overtime) || includes(CalcCase.night)) field('الأجر الأساسي الشهري', basic),
    if (includes(CalcCase.service)) ...[
      OutlinedButton.icon(onPressed: () => pick(true), icon: const Icon(Icons.event), label: Text('تاريخ بداية الخدمة: ${date(start)}')),
      OutlinedButton.icon(onPressed: () => pick(false), icon: const Icon(Icons.event), label: Text('تاريخ نهاية الخدمة: ${date(end)}')),
      SwitchListTile(title: const Text('مشمول بالتأمينات الاجتماعية أو بنظام أفضل'), subtitle: const Text('عند التفعيل لا تحسب مكافأة المادة 120 تلقائياً'), value: insurance, onChanged: (v) => setState(() => insurance = v)),
    ],
    if (includes(CalcCase.notice)) ...[
      SwitchListTile(title: const Text('يوجد بدل إشعار مستحق وغير مدفوع'), value: noticePayable, onChanged: (v) => setState(() => noticePayable = v)),
      if (noticePayable) field('أيام الإشعار المستحقة غير المدفوعة', noticeDays),
    ],
    if (includes(CalcCase.dismissal)) ...[
      SwitchListTile(title: const Text('توجد مطالبة بتعويض الفصل التعسفي'), value: dismissalApplicable, onChanged: (v) => setState(() => dismissalApplicable = v)),
      if (dismissalApplicable) field('أشهر التعويض المفترضة أو المقررة (0 إلى 6)', awardedMonths, hint: 'ليست نتيجة قضائية متوقعة؛ تدخل فقط لأغراض التقدير'),
    ],
    if (includes(CalcCase.leave)) ...[
      SwitchListTile(title: const Text('إدراج قيمة الإجازات كافتراض مشروط'), subtitle: const Text('ليس حقاً نقدياً تلقائياً وفق المادة 79'), value: leavePayable, onChanged: (v) => setState(() => leavePayable = v)),
      if (leavePayable) field('أيام الإجازة غير المستخدمة', leave),
    ],
    if (includes(CalcCase.overtime)) ...[
      field('عدد أيام العمل الشهرية لحساب الأجر بالساعة', workingDays),
      field('عدد ساعات العمل اليومية', dailyHours),
      field('ساعات إضافية عادية', overtime),
      field('ساعات إضافية ليلية', nightOvertime),
      field('ساعات إضافية في الراحة والعطل', holidayOvertime),
    ],
    if (includes(CalcCase.night)) field('عدد أيام العمل الليلي خلال الشهر', nightDays),
    const SizedBox(height: 12),
    const Card(color: Color(0xFFFFF3DC), child: Padding(padding: EdgeInsets.all(12), child: Text('تنبيه: النتائج تقديرية. نسبة ±20% للعرض فقط وليست قاعدة قانونية أو توقعاً لقرار القضاء. لا تضاف المبالغ المشروطة إلى المستحقات المؤكدة دون تحقق.'))),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: () {
      if (includes(CalcCase.overtime) && (double.tryParse(workingDays.text) ?? 0) <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب أن تكون أيام العمل أكبر من صفر'))); return; }
      if (includes(CalcCase.overtime) && (double.tryParse(dailyHours.text) ?? 0) <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يجب أن تكون ساعات العمل أكبر من صفر'))); return; }
      calculate();
    }, icon: const Icon(Icons.calculate), label: const Text('احسب واعرض التقرير')),
    const SizedBox(height: 25),
  ])));
}

class ReportPage extends StatelessWidget {
  final LaborReport report;
  const ReportPage({super.key, required this.report});
  @override
  Widget build(BuildContext context) {
    final t = report.total;
    return Scaffold(appBar: AppBar(backgroundColor: green, foregroundColor: Colors.white, title: const Text('تقرير المستحقات والتعويضات')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(report.employee, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
        Text(report.caseName, style: const TextStyle(color: Colors.white70)),
        Text('تاريخ التقرير: ${date(report.created)}', style: const TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 14),
      Card(color: Theme.of(context).colorScheme.secondaryContainer, child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        const Text('نطاق تقديري ±20% (ليس ضماناً قضائياً)', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('${money(t * .8)}  إلى  ${money(t * 1.2)}', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
        Text('القيمة الحسابية الأساسية: ${money(t)}'),
      ]))),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('تفاصيل المستحقات', style: TextStyle(color: green, fontSize: 21, fontWeight: FontWeight.bold)),
        ...report.lines.map((l) => ExpansionTile(title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('المادة ${l.article}${l.conditional ? ' • مشروط وغير محسوم' : ''}'), trailing: Text(money(l.amount), style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)), children: [Padding(padding: const EdgeInsets.all(12), child: Text(l.explanation))])),
        const Divider(),
        Text('المبالغ غير المشروطة في النموذج: ${money(report.confirmed)}'),
        Text('المبالغ المشروطة: ${money(report.conditional)}'),
      ]))),
      const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('تنبيه قانوني: هامش 20% افتراضي اختاره التطبيق، وليس نسبة منصوصاً عليها في القانون. لا يُعد الحد الأدنى أو الأعلى توقعاً موثوقاً لحكم قضائي. الفصل التعسفي تحكمه المادة 39 ويحدده التحكيم المختص بسقف قانوني، وقد تختلف المستحقات بحسب ظروف القضية.'))),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.check), label: const Text('تم حفظ التقرير في محفظتي')),
      const SizedBox(height: 20),
    ]));
  }
}

class WalletPage extends StatelessWidget {
  final List<Contract> contracts;
  final List<LaborReport> reports;
  final VoidCallback onAdd;
  const WalletPage({super.key, required this.contracts, required this.reports, required this.onAdd});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(14), children: [
    const Text('تقارير المستحقات', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: green)),
    if (reports.isEmpty) const Card(child: ListTile(title: Text('لا توجد تقارير بعد'), subtitle: Text('استخدم الحاسبات الذكية لإنشاء تقرير'))),
    ...reports.reversed.map((r) => Card(child: ListTile(leading: const Icon(Icons.description, color: green), title: Text(r.caseName), subtitle: Text('${r.employee} • ${date(r.created)}'), trailing: const Icon(Icons.chevron_left), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportPage(report: r))))),
    const SizedBox(height: 18),
    const Text('عقود العمل', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: green)),
    if (contracts.isEmpty) const Card(child: ListTile(title: Text('لا توجد عقود محفوظة بعد'))),
    ...contracts.map((c) => Card(child: ListTile(title: Text(c.name.isEmpty ? 'عقد عمل' : c.name), subtitle: Text('من ${date(c.start)} • ${c.fixed ? 'محدد المدة' : 'غير محدد المدة'}'), trailing: Text(money(c.total))))),
    FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('إضافة عقد')),
    const SizedBox(height: 10),
    const Text('العقود والتقارير محفوظة في ذاكرة التطبيق الحالية فقط؛ تختفي عند إعادة تشغيله.'),
  ]);
}

class ContractWizard extends StatefulWidget {
  const ContractWizard({super.key});
  @override
  State<ContractWizard> createState() => _ContractWizardState();
}
class _ContractWizardState extends State<ContractWizard> {
  final c = Contract();
  int step = 0;
  final form = GlobalKey<FormState>();
  Widget number(String label, void Function(double) save) => TextFormField(key: ValueKey(label), keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()), validator: (v) { final n = double.tryParse(v ?? ''); return n == null || !n.isFinite || n < 0 ? 'أدخل رقماً غير سالب' : null; }, onSaved: (v) => save(double.parse(v!)));
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: green, foregroundColor: Colors.white, title: const Text('إضافة بيانات العقد')), body: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
    Text('الخطوة ${step + 1} من 3', style: const TextStyle(color: green, fontSize: 18)),
    const SizedBox(height: 16),
    if (step == 0) ...[
      TextFormField(decoration: const InputDecoration(labelText: 'اسم الموظف / اسم العقد', border: OutlineInputBorder()), onChanged: (v) => c.name = v),
      const SizedBox(height: 12),
      SwitchListTile(title: const Text('عقد محدد المدة'), value: c.fixed, onChanged: (v) => setState(() => c.fixed = v)),
      ListTile(title: Text('تاريخ المباشرة: ${date(c.start)}'), trailing: const Icon(Icons.calendar_month), onTap: () async { final d = await showDatePicker(context: context, initialDate: c.start, firstDate: DateTime(1950), lastDate: DateTime(2100)); if (d != null) setState(() => c.start = d); }),
      if (c.fixed) ListTile(title: Text('تاريخ النهاية: ${c.end == null ? 'اختر التاريخ' : date(c.end!)}'), onTap: () async { final d = await showDatePicker(context: context, initialDate: c.end ?? c.start, firstDate: c.start, lastDate: DateTime(2100)); if (d != null) setState(() => c.end = d); }),
    ],
    if (step == 1) ...[
      number('الراتب الأساسي (ريال يمني)', (v) => c.base = v), const SizedBox(height: 12),
      number('بدل السكن', (v) => c.housing = v), const SizedBox(height: 12),
      number('بدل النقل', (v) => c.transport = v), const SizedBox(height: 12),
      number('بدلات أخرى', (v) => c.other = v),
    ],
    if (step == 2) ...[
      const Text('مراجعة بيانات العقد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text('الاسم: ${c.name}'), Text('تاريخ المباشرة: ${date(c.start)}'),
      Text('نوع العقد: ${c.fixed ? 'محدد' : 'غير محدد'}'),
      Text('إجمالي الأجر المدخل: ${money(c.total)}'),
      const SizedBox(height: 12), const Text('الحفظ مؤقت داخل جلسة التطبيق الحالية.'),
    ],
    const SizedBox(height: 24),
    FilledButton(onPressed: () {
      if (step == 1) { if (!form.currentState!.validate()) return; form.currentState!.save(); }
      if (step == 0 && c.fixed && c.end == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدد تاريخ نهاية العقد'))); return; }
      if (step < 2) { setState(() => step++); } else { Navigator.pop(context, c); }
    }, child: Text(step == 2 ? 'حفظ العقد' : 'التالي')),
    if (step > 0) TextButton(onPressed: () => setState(() => step--), child: const Text('السابق')),
  ])));
}
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('حقوقي | قانون العمل اليمني', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: green)),
    SizedBox(height: 12), Text('نسخة تجريبية للتوعية وتنظيم معلومات عقود العمل وحساب المستحقات التقديرية.'),
    SizedBox(height: 12), Text('المصدر: قانون العمل اليمني رقم 5 لسنة 1995 وتعديلاته.'),
    SizedBox(height: 12), Text('تنبيه: ليس استشارة قانونية. نطاق ±20% مجرد افتراض توضيحي وليس قاعدة قانونية.'),
  ]));
}
