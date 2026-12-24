import 'package:flutter/material.dart';

void main() => runApp(const LaborApp());
const green = Color(0xFF0B3D2E);
const source = 'https://www.yemenilaw.com/library/yemeni-laws/qanun-alamal/';

class LaborApp extends StatelessWidget {
  const LaborApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:'حقوقي | قانون العمل اليمني',
    theme:ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:green), scaffoldBackgroundColor:const Color(0xFFF1F7F4)),
    builder:(context,child)=>Directionality(textDirection:TextDirection.rtl,child:child!),
    home:const Home());
}
class Contract {
  String name=''; DateTime start=DateTime.now(); DateTime? end;
  bool fixed=false; double base=0,housing=0,transport=0,other=0;
  int probation=0,notice=0;
  double get total=>base+housing+transport+other;
}
class Home extends StatefulWidget { const Home({super.key}); @override State<Home> createState()=>_HomeState(); }
class _HomeState extends State<Home> {
  int tab=0; final contracts=<Contract>[];
  @override Widget build(BuildContext context) {
    final pages=[const LawPage(),const CalculatorPage(),ContractsPage(contracts:contracts,onAdd:()=>_add()),const AboutPage()];
    return Scaffold(appBar:AppBar(backgroundColor:green,foregroundColor:Colors.white,title:Text(['نظام العمل اليمني','الحاسبات الذكية','محفظتي','حول التطبيق'][tab])),body:pages[tab],bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.menu_book),label:'القانون'),NavigationDestination(icon:Icon(Icons.calculate),label:'الحاسبة'),NavigationDestination(icon:Icon(Icons.work),label:'محفظتي'),NavigationDestination(icon:Icon(Icons.info_outline),label:'حول')]),floatingActionButton:tab==2?FloatingActionButton(backgroundColor:green,foregroundColor:Colors.white,onPressed:_add,child:const Icon(Icons.add)):null);
  }
  Future<void> _add() async {final c=await Navigator.push<Contract>(context,MaterialPageRoute(builder:(_)=>const ContractWizard())); if(c!=null)setState(()=>contracts.add(c));}
}
class LawPage extends StatefulWidget {const LawPage({super.key});@override State<LawPage> createState()=>_LawPageState();}
class _LawPageState extends State<LawPage> {
  String query='';
  final articles=const [
    ('1','يسمى هذا القانون قانون العمل.'),
    ('2','تعريفات القانون، ومنها العامل وصاحب العمل والأجر الأساسي والأجر الكامل.'),
    ('3','نطاق سريان القانون والفئات المستثناة من أحكامه.'),
    ('6','تمثل أحكام القانون الحد الأدنى لحقوق العمال وشروط العمل، وتطبق الشروط الأفضل للعامل.'),
    ('9','تعتبر السنة في تطبيق أحكام هذا القانون 365 يوماً والشهر 30 يوماً ما لم ينص على خلاف ذلك.'),
    ('10','اللغة العربية هي اللغة المعتمدة في علاقات العمل وسجلاته ووثائقه.')
  ];
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    const Text('قانون العمل اليمني رقم (5) لسنة 1995 وتعديلاته',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:green)),const SizedBox(height:12),
    TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'ابحث برقم المادة أو موضوعها',border:OutlineInputBorder()),onChanged:(v)=>setState(()=>query=v)),const SizedBox(height:12),
    const Card(child:Padding(padding:EdgeInsets.all(12),child:Text('هذه مقتطفات إرشادية فقط وليست النص الكامل. راجع المصدر القانوني قبل الاعتماد على أي مادة.'))),
    ...articles.where((a)=>a.$1.contains(query)||a.$2.contains(query)).map((a)=>Card(child:ListTile(title:Text('المادة ${a.$1}',style:const TextStyle(fontWeight:FontWeight.bold,color:green)),subtitle:Text(a.$2)))),
    FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SourcePage())),icon:const Icon(Icons.open_in_new),label:const Text('عرض رابط النص القانوني'))]);
}
class SourcePage extends StatelessWidget {const SourcePage({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('المصدر القانوني')),body:const Padding(padding:EdgeInsets.all(24),child:SelectableText('المصدر: مكتبة القانون اليمني\n\n$source\n\nافتح الرابط في متصفحك للاطلاع على النص الكامل.')));}
class CalculatorPage extends StatefulWidget {const CalculatorPage({super.key});@override State<CalculatorPage> createState()=>_CalculatorPageState();}
class _CalculatorPageState extends State<CalculatorPage> {
  DateTime start=DateTime(2020,1,1),end=DateTime.now();
  Future<void> pick(bool isStart) async {final d=await showDatePicker(context:context,initialDate:isStart?start:end,firstDate:DateTime(1950),lastDate:DateTime(2100));if(d!=null)setState((){if(isStart)start=d;else end=d;});}
  @override Widget build(BuildContext context) {final days=end.difference(start).inDays;return ListView(padding:const EdgeInsets.all(20),children:[const Text('حاسبة مدة الخدمة',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold,color:green)),const SizedBox(height:12),const Text('حساب زمني فقط، وليس حكماً باستحقاق تعويض أو مكافأة.'),const SizedBox(height:20),OutlinedButton.icon(onPressed:()=>pick(true),icon:const Icon(Icons.calendar_month),label:Text('تاريخ المباشرة: ${date(start)}')),OutlinedButton.icon(onPressed:()=>pick(false),icon:const Icon(Icons.event),label:Text('تاريخ النهاية: ${date(end)}')),const SizedBox(height:20),Card(color:green,child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Text('مدة الخدمة',style:TextStyle(color:Colors.white70,fontSize:18)),Text(days<0?'تاريخ النهاية يسبق البداية':'$days يوم',style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.bold)),if(days>=0)Text('حوالي ${(days/365).toStringAsFixed(2)} سنة',style:const TextStyle(color:Colors.white))]))),const SizedBox(height:12),const Text('تنبيه: حسابات مكافأة نهاية الخدمة وبدل الإجازة والتعويض تتطلب مراجعة مواد القانون وتفاصيل الواقعة، لذلك لم تُفعّل مبالغ تلقائية غير موثقة.')]);}
}
String date(DateTime d)=>'${d.day}/${d.month}/${d.year}';
class ContractsPage extends StatelessWidget {final List<Contract> contracts;final VoidCallback onAdd;const ContractsPage({super.key,required this.contracts,required this.onAdd});@override Widget build(BuildContext context)=>contracts.isEmpty?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.work_outline,size:64,color:green),const Text('لا توجد عقود محفوظة بعد'),const SizedBox(height:16),FilledButton(onPressed:onAdd,child:const Text('إضافة عقد'))])):ListView(children:contracts.map((c)=>Card(child:ListTile(title:Text(c.name.isEmpty?'عقد عمل':c.name),subtitle:Text('من ${date(c.start)} • ${c.fixed?'محدد المدة':'غير محدد المدة'}'),trailing:Text('${c.total.toStringAsFixed(2)} ر.ي')))).toList());}
class ContractWizard extends StatefulWidget {const ContractWizard({super.key});@override State<ContractWizard> createState()=>_ContractWizardState();}
class _ContractWizardState extends State<ContractWizard> {
  final c=Contract();int step=0;final form=GlobalKey<FormState>();
  Widget number(String label,void Function(double) save)=>TextFormField(key:ValueKey(label),keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label,border:const OutlineInputBorder()),validator:(v)=>double.tryParse(v??'')==null||double.parse(v!)<0?'أدخل رقماً غير سالب':null,onSaved:(v)=>save(double.parse(v!)));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(backgroundColor:green,foregroundColor:Colors.white,title:const Text('إضافة بيانات العقد')),body:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[Text('الخطوة ${step+1} من 3',style:const TextStyle(color:green,fontSize:18)),const SizedBox(height:16),if(step==0)...[TextFormField(decoration:const InputDecoration(labelText:'اسم الموظف / اسم العقد',border:OutlineInputBorder()),onChanged:(v)=>c.name=v),const SizedBox(height:12),SwitchListTile(title:const Text('عقد محدد المدة'),value:c.fixed,onChanged:(v)=>setState(()=>c.fixed=v)),ListTile(title:Text('تاريخ المباشرة: ${date(c.start)}'),trailing:const Icon(Icons.calendar_month),onTap:() async {final d=await showDatePicker(context:context,initialDate:c.start,firstDate:DateTime(1950),lastDate:DateTime(2100));if(d!=null)setState(()=>c.start=d);}),if(c.fixed)ListTile(title:Text('تاريخ النهاية: ${c.end==null?'اختر التاريخ':date(c.end!)}'),onTap:() async {final d=await showDatePicker(context:context,initialDate:c.end??c.start,firstDate:c.start,lastDate:DateTime(2100));if(d!=null)setState(()=>c.end=d);})],if(step==1)...[number('الراتب الأساسي (ريال يمني)',(v)=>c.base=v),const SizedBox(height:12),number('بدل السكن',(v)=>c.housing=v),const SizedBox(height:12),number('بدل النقل',(v)=>c.transport=v),const SizedBox(height:12),number('بدلات أخرى',(v)=>c.other=v)],if(step==2)...[const Text('مراجعة بيانات العقد',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text('الاسم: ${c.name}'),Text('تاريخ المباشرة: ${date(c.start)}'),Text('نوع العقد: ${c.fixed?'محدد':'غير محدد'}'),Text('إجمالي الأجر المدخل: ${c.total.toStringAsFixed(2)} ريال يمني'),const SizedBox(height:12),const Text('الحفظ مؤقت داخل جلسة التطبيق الحالية. لا يتم تخزين البيانات على خادم.')],const SizedBox(height:24),FilledButton(onPressed:(){if(step==1){if(!form.currentState!.validate())return;form.currentState!.save();}if(step==0&&c.fixed&&c.end==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('حدد تاريخ نهاية العقد')));return;}if(step<2)setState(()=>step++);else Navigator.pop(context,c);},child:Text(step==2?'حفظ العقد':'التالي')),if(step>0)TextButton(onPressed:()=>setState(()=>step--),child:const Text('السابق'))])));
}
class AboutPage extends StatelessWidget {const AboutPage({super.key});@override Widget build(BuildContext context)=>const Padding(padding:EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('حقوقي | قانون العمل اليمني',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:green)),SizedBox(height:12),Text('نسخة أولية تجريبية للتوعية وتنظيم معلومات عقود العمل.'),SizedBox(height:12),Text('المصدر: قانون العمل اليمني رقم 5 لسنة 1995 وتعديلاته.'),SizedBox(height:12),Text('تنبيه: ليس استشارة قانونية، ويجب التحقق من النصوص والتعديلات السارية قبل الاعتماد على أي حساب أو قرار.')]));}
