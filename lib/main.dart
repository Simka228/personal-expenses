import 'package:flutter/material.dart'; //подключение библиотеки Flutter Material (позволяет использовать эл-ты интерфейса)
import 'package:shared_preferences/shared_preferences.dart'; //библиотека для сохранения данных
import 'dart:convert'; //библиотека для преобразования данных в текст и обратно
import 'dart:math' as math; //библиотека для математических расчётов диаграммы

void main() { //точка входа в приложение: создаёт и запускает корневой виджет MyApp
  runApp(const MyApp()); //запуск приложения
}

class MyApp extends StatelessWidget { //отвечает за общие настройки приложения: название, цветовут и т.п. (элементы которые не могут измениться сами по себе)
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Мои финансы', //название (имя) приложения
      theme: ThemeData( //общий стиль (цвет)
        primarySwatch: Colors.green,
      ),
      home: const FinanceScreen(), //стартовый экран
    );
  }
}

class FinanceScreen extends StatefulWidget { //основной экран проги (StatefulWidget) - динамическое обновление данных
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

//класс для расчёта
class _FinanceScreenState extends State<FinanceScreen> {
  final TextEditingController incomeController = TextEditingController(); // доход

  final TextEditingController amountController = TextEditingController(); // сумма расхода

  final TextEditingController categoryController = TextEditingController(); // название расхода

  double totalExpenses = 0; //общая сумма всех расходов

  List<String> expenses = []; //список в котором хранятся названия расходов и их суммы

  //список: хранит отдельно название и сумму каждого расхода для построения диаграммы
  List<Map<String, dynamic>> expenseDetails = [];

  //цвета для разных категорий расходов на диаграмме
  final List<Color> chartColors = [
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.red,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    loadData(); //при запуске приложения загружает ранее сохранённые данные
  }

  //метод: сохраняет доход и все расходы в памяти устройства
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('income', incomeController.text);
    await prefs.setString('expenses', jsonEncode(expenseDetails));
  }

  //метод: загружает сохранённые данные при открытии приложения
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    String savedIncome = prefs.getString('income') ?? '';
    String savedExpenses = prefs.getString('expenses') ?? '[]';

    //преобразование сохранённого текста обратно в список расходов
    List<dynamic> loadedExpenses = jsonDecode(savedExpenses);

    if (!mounted) return; //проверяем, что экран ещё открыт

    setState(() {
      incomeController.text = savedIncome;

      expenseDetails = loadedExpenses.map((item) {
        return Map<String, dynamic>.from(item);
      }).toList();

      //пересчитываем общую сумму расходов после загрузки
      totalExpenses = 0;
      expenses = [];

      for (var item in expenseDetails) {
        String category = item['category'];
        double amount = (item['amount'] as num).toDouble();

        totalExpenses += amount;

        expenses.add(
          '$category — ${amount.toStringAsFixed(2)} ₽',
        );
      }
    });
  }

  void addExpense() async { //читает ввод из полей:
    double? amount = double.tryParse(amountController.text.replaceAll(',', '.')); //сумма
    String category = categoryController.text; //название

    if (amount == null || amount <= 0 || category.trim().isEmpty) { //проверка (валидация) // tryParse вернёт null, если введено не число
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar( //отображает текст если значение введено с ошибкой
          content: Text('Введите правильную сумму и название расхода'),
        ),
      );
      return; //прерывает метод
    }

    setState(() {
      totalExpenses = totalExpenses + amount; // сообщает Flutter, что данные изменились и экран необходимо обновить

      expenses.add(
        '$category — ${amount.toStringAsFixed(2)} ₽', //создание строки с числом с 2-мя знаками после запятой
      );

      //часть: добавляем название и сумму расхода в отдельный список для диаграммы
      expenseDetails.add({
        'category': category.trim(),
        'amount': amount,
      });

      //очищение полей суммы и названия для ввода следующего расхода
      amountController.clear();
      categoryController.clear();
    });

    await saveData(); //после добавления расхода автоматически сохраняем данные
  }

  //метод: удаляет выбранный расход из истории и диаграммы
  Future<void> removeExpense(int index) async {
    setState(() {
      //удаляем запись из списка расходов
      expenseDetails.removeAt(index);
      expenses.removeAt(index);

      //пересчитываем общую сумму оставшихся расходов
      totalExpenses = 0;
      for (var item in expenseDetails) {
        totalExpenses += (item['amount'] as num).toDouble();
      }
    });

    await saveData(); //сохраняем изменения после удаления
  }

  //метод: собирает расходы с одинаковыми названиями в одну категорию
  Map<String, double> getCategoryTotals() {
    Map<String, double> result = {};

    for (var item in expenseDetails) {
      String category = item['category'];
      double amount = (item['amount'] as num).toDouble();

      result[category] = (result[category] ?? 0) + amount;
    }

    return result;
  }

  @override
  void dispose() { //выключает контроллеры после выключения экрана (когда пользователь нажал «назад» или перешёл на другой экран)
    incomeController.dispose();
    amountController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //доход считается 0 0 - если пусто или вписано не число
    double income =
        double.tryParse(incomeController.text.replaceAll(',', '.')) ?? 0;

    double balance = income - totalExpenses; // pасчёт остатка: остаток = доход - расход

    //часть: получаем категории и суммы для диаграммы
    Map<String, double> categoryTotals = getCategoryTotals();

    return Scaffold(
      appBar: AppBar( //верхняя панель с заголовком по центру
        title: const Text('Мои финансы'),
        centerTitle: true,
      ),

      //InteractiveViewer позволяет увеличивать и перемещать содержимое экрана
      body: InteractiveViewer(
        minScale: 1.0, //минимальное увеличение экрана
        maxScale: 2.5, //максимальное увеличение экрана
        panEnabled: true, //позволяет перемещать увеличенный экран
        scaleEnabled: true, //включает приближение и уменьшение двумя пальцами
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16), //отступы 16 со всех сторон

          child: Column( //вертикальный список элементов
            crossAxisAlignment: CrossAxisAlignment.start, //выравнивание по левому краю

            children: [
              const Text( //заголовок блока
                'Мой финансовый баланс',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),//отступ между элементами

              TextField(
                controller: incomeController,//связь с полем дохода
                keyboardType: const TextInputType.numberWithOptions(//клавиатура для копеек
                  decimal: true,
                ),
                decoration: const InputDecoration(//внешний вид поля
                  labelText: 'Мой доход (руб.)',
                  border: OutlineInputBorder(),// рамка вокруг поля
                  prefixIcon: Icon(Icons.account_balance_wallet),//иконка кошелька слева
                ),
                onChanged: (value) {
                  setState(() {});//перерисовка при вводе (динамическое изменение баланса)
                  saveData(); //часть: сохраняем доход после его изменения
                },
              ),

              const SizedBox(height: 20),

              Card( //карточка-сводка с цветным фоном
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    children: [
                      Text(//строка дохода
                        'Доход: ${income.toStringAsFixed(2)} ₽',
                        style: const TextStyle(fontSize: 18),
                      ),

                      const SizedBox(height: 10),

                      Text(// строка расходов
                        'Расходы: ${totalExpenses.toStringAsFixed(2)} ₽',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.red,// цвет строки
                        ),
                      ),

                      const Divider(height: 25),//линия-разделитель перед остатком

                      Text(//итоговый остаток
                        'Остаток: ${balance.toStringAsFixed(2)} ₽',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              //ЧАСТЬ: диаграмма расходов
              const SizedBox(height: 25),

              const Text(
                'Диаграмма расходов',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              if (categoryTotals.isEmpty)
                const Text('Добавьте расходы, чтобы увидеть диаграмму'),

              //если расходы есть, показываем круговую диаграмму
              if (categoryTotals.isNotEmpty)
                Column(
                  children: [
                    SizedBox(
                      height: 190,
                      width: 190,
                      child: CustomPaint(
                        painter: ExpenseChartPainter(
                          values: categoryTotals.values.toList(),
                          colors: chartColors,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    //список категорий с цветами и суммами
                    ...categoryTotals.entries.toList().asMap().entries.map((entry) {
                      int index = entry.key;
                      String category = entry.value.key;
                      double amount = entry.value.value;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              color: chartColors[index % chartColors.length],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(category),
                            ),
                            Text('${amount.toStringAsFixed(2)} ₽'),
                          ],
                        ),
                      );
                    }),
                  ],
                ),

              const SizedBox(height: 25),

              const Text(//заголовок формы добавления
                'Добавить расход',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: categoryController,//связь с полем названия расхода
                decoration: const InputDecoration(
                  labelText: 'Название расхода',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shopping_cart),//иконка корзины
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: amountController, //связь с полем суммы
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, //цифровая клавиатура с точкой
                ),
                decoration: const InputDecoration(
                  labelText: 'Сумма расхода (руб.)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.money),//иконка денег
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,//кнопка на всю ширину
                child: ElevatedButton(
                  onPressed: addExpense,// действие нажатии
                  child: const Text('Добавить расход'),
                ),
              ),

              const SizedBox(height: 25),

              const Text(// заголовок
                'История расходов',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              if (expenses.isEmpty)// если расходов нет
                const Text('Пока расходов нет'),

              //если расходы есть, показываем каждую запись с кнопкой удаления
              if (expenses.isNotEmpty)
                Column(
                  children: List.generate(expenses.length, (index) {
                    return Card(
                      child: ListTile(
                        title: Text(expenses[index]),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          //при нажатии удаляем расход из истории и диаграммы
                          onPressed: () {
                            removeExpense(index);
                          },
                        ),
                      ),
                    );
                  }),
                ),

              //надпись: сообщает пользователю о сохранении данных
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Данные автоматически сохраняются',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//КЛАСС: отвечает за рисование круговой диаграммы расходов
class ExpenseChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  ExpenseChartPainter({
    required this.values,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double total = values.fold(0, (sum, item) => sum + item);

    if (total == 0) return;

    double startAngle = -math.pi / 2;
    double radius = math.min(size.width, size.height) / 2;

    //рисуем отдельный цветной сектор для каждой категории расходов
    for (int i = 0; i < values.length; i++) {
      double sweepAngle = values[i] / total * 2 * math.pi;

      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: radius,
        ),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant ExpenseChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.colors != colors;
  }
}
