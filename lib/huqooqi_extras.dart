import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const huqooqiGreen = Color(0xFF0B3D2E);

const huqooqiLegalSource =
    'https://www.yemenilaw.com/library/yemeni-laws/qanun-alamal/';

const huqooqiWhatsApp = 'https://wa.me/967771853800';

class HuqooqiAboutPage extends StatelessWidget {
  const HuqooqiAboutPage({super.key});

  Future<void> _open(BuildContext context, String address) async {
    try {
      final uri = Uri.parse(address);

      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تعذر فتح الرابط. تأكد من وجود متصفح أو واتساب.',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تعذر فتح الرابط. حاول مرة أخرى.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Image.asset(
              'assets/images/huqooqi_logo.png',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.balance,
                  size: 100,
                  color: huqooqiGreen,
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 14),

        const Center(
          child: Text(
            'حقوقي | قانون العمل اليمني',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // About the application
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'عن التطبيق',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'حقوقي تطبيق توعوي يساعد المستخدم على '
                  'الاطلاع على ملخصات قانون العمل اليمني، '
                  'وتنظيم بيانات العقود، وإجراء حسابات '
                  'تقديرية للمستحقات والتعويضات، '
                  'وعرض تقارير تفصيلية.',
                ),

                const SizedBox(height: 12),

                const Text(
                  'الميزات',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  '• تصفح مواد القانون والبحث فيها.\n'
                  '• إبراز المواد 120 و39 و38 و56 و57 و79 '
                  'مع شروحات موسعة.\n'
                  '• ست حاسبات منفصلة وحاسبة شاملة.\n'
                  '• تقارير للمستحقات مع تمييز المبالغ المشروطة.\n'
                  '• محفظة للعقود والتقارير خلال جلسة التطبيق.\n'
                  '• وضع داكن وفاتح.',
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Legal contribution
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المساهمة القانونية',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'ساهم القاضي فارس الأهدل في تطوير التطبيق '
                  'من خلال توفير المعلومات القانونية '
                  'والمساهمة في مراجعة المحتوى القانوني '
                  'وتوجيه عرض حقوق العمال ومستحقاتهم '
                  'بطريقة واضحة ومبسطة.',
                ),

                const SizedBox(height: 8),

                const Text(
                  'للتواصل مع القاضي فارس الأهدل:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SelectableText(
                  '+967 771 853 800',
                ),

                const SizedBox(height: 10),

                FilledButton.icon(
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('تواصل عبر واتساب'),
                  onPressed: () => _open(
                    context,
                    huqooqiWhatsApp,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Legal source and disclaimer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المصدر والتنبيه القانوني',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'قانون العمل اليمني رقم (5) لسنة 1995 '
                  'وتعديلاته. المعلومات المعروضة للتوعية '
                  'القانونية فقط ولا تشكل استشارة قانونية. '
                  'الحسابات المالية تقديرية، وقد تختلف '
                  'المستحقات الفعلية بحسب ظروف القضية '
                  'وقرارات الجهات المختصة.',
                ),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('قراءة المصدر القانوني'),
                  onPressed: () => _open(
                    context,
                    huqooqiLegalSource,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Visual in this file was generated with Microsoft Copilot.',
          style: TextStyle(
            fontSize: 11,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// Reusable featured-law widget
class HuqooqiFeaturedLaw extends StatelessWidget {
  final String number;
  final String title;
  final String details;
  final VoidCallback? onCalculator;

  const HuqooqiFeaturedLaw({
    super.key,
    required this.number,
    required this.title,
    required this.details,
    this.onCalculator,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: huqooqiGreen,
          radius: 26,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),

        subtitle: Text('المادة ($number)'),

        children: [
          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              details,
              style: const TextStyle(
                height: 1.7,
                fontSize: 15,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: 'المادة ($number) - $title\n$details',
                      ),
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ الشرح'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('نسخ'),
                ),

                if (onCalculator != null)
                  FilledButton.icon(
                    onPressed: onCalculator,
                    icon: const Icon(Icons.calculate),
                    label: const Text('افتح الحاسبة'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Featured legal articles
const huqooqiFeaturedArticles = <(String, String, String)>[
  (
    '120',
    'مكافأة نهاية الخدمة',
    'تنظم المادة مستحقات نهاية الخدمة وعلاقتها بالتأمينات '
        'الاجتماعية أو الأنظمة الأفضل للعامل. وفي الحالات '
        'التي لا يشملها نظام التأمينات أو نظام أفضل، '
        'يستحق العامل مكافأة لا تقل عن أجر شهر عن كل '
        'سنة خدمة وفق الضوابط القانونية. ينبغي التحقق '
        'من الأجر المعتمد ومدة الخدمة.',
  ),
  (
    '39',
    'تعويض الفصل التعسفي',
    'ينظم تعويض الإنهاء التعسفي، وتحدد الجهة التحكيمية '
        'المختصة التعويض وفق ظروف النزاع، بما لا يتجاوز '
        'أجر ستة أشهر. الحد الأعلى ليس مبلغاً مضموناً.',
  ),
  (
    '38',
    'بدل الإشعار',
    'تنظم المادة مهلة الإشعار قبل إنهاء عقد العمل وبدل '
        'الأجر عند عدم مراعاتها. تختلف المهلة بحسب '
        'طريقة دفع الأجر، لذلك يجب اختيار فئة العامل '
        'الصحيحة قبل الحساب.',
  ),
  (
    '56',
    'العمل الإضافي',
    'تنظم المادة أجر ساعات العمل الإضافية، مع اختلاف '
        'المعدل بين العمل النهاري العادي والعمل الليلي '
        'أو أيام الراحة والعطل. تعتمد الحاسبة على '
        'الأجر الأساسي والساعات المستحقة.',
  ),
  (
    '57',
    'بدل العمل الليلي والنوبات',
    'تنظم المادة بدل العمل الليلي والعمل بنظام النوبات '
        'وشروط الاستحقاق. يجب عدم الجمع بين بدلات '
        'لا يسمح القانون بجمعها.',
  ),
  (
    '79',
    'الإجازة السنوية',
    'تنظم المادة الإجازة السنوية المدفوعة الأجر، '
        'بما لا يقل عن ثلاثين يوماً في السنة، '
        'وقواعد الاستفادة منها. لا يعني احتساب '
        'قيمة رصيد الإجازة استحقاق صرفه نقداً '
        'بصورة تلقائية.',
  ),
];
