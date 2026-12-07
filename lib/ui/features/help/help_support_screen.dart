import 'package:flutter/material.dart';
import '../../core/widgets/widgets.dart';

/// Екран 16 — Довідка та підтримка (FR-12; евристика 10).
/// Задовольняє вимоги довідкового функціоналу згідно з дизайном ЛР №2.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<_FaqItem> _faq = [
    _FaqItem(
      question: 'Як додати нову поїздку?',
      answer: 'Перейдіть на вкладку «Поїздки» та натисніть круглу кнопку «+» у правому нижньому кутку. Заповніть назву, маршрут, дистанцію та тривалість, після чого натисніть «Зберегти поїздку».',
    ),
    _FaqItem(
      question: 'Як змінити пароль до облікового запису?',
      answer: 'Відкрийте вкладку «Профіль», натисніть кнопку «Змінити пароль», введіть ваш поточний пароль для підтвердження особи та новий пароль (від 8 символів).',
    ),
    _FaqItem(
      question: 'Як додати власний велосипед у гараж?',
      answer: 'У вкладці «Профіль» або на головному екрані натисніть «Мої велосипеди (Гараж)». Натисніть кнопку «Новий байк», оберіть фотографію, введіть марку, модель та поточний пробіг.',
    ),
    _FaqItem(
      question: 'Як працює журнал технічного обслуговування (ТО)?',
      answer: 'У вкладці «Сервіс» відображаються всі заплановані та виконані роботи. Ви можете додати новий запис, вказати вартість, вузол та термін, а після виконання — позначити галочкою «Виконано».',
    ),
    _FaqItem(
      question: 'Де зберігаються мої налаштування?',
      answer: 'Налаштування застосунку (Push-сповіщення, одиниці вимірювання) надійно зберігаються безпосередньо у внутрішній пам\'яті вашого смартфона через систему SharedPreferences.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Довідка та підтримка'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Заголовок FAQ
            Text(
              'Поширені запитання (FAQ)',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),

            // Список запитань через ExpansionTile
            ..._faq.map(
              (item) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: ExpansionTile(
                  title: Text(
                    item.question,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.answer,
                      style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Блок зв'язку з підтримкою
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.headset_mic_outlined, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Не знайшли відповідь?',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Якщо у вас виникли труднощі чи пропозиції щодо покращення щоденника, звертайтеся до служби підтримки розробників.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Зв\'язатися з підтримкою',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Запит надіслано на support@bikediary.lpnu.ua'),
                          backgroundColor: Colors.teal,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;
}

