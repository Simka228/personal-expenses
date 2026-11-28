import 'package:flutter/material.dart'; // подключение библиотеки Flutter Material (позволяет использовать эл-ты интерфейса)

void main() {
  runApp(const MyApp()); // запуск приложения
}

class MyApp extends StatelessWidget { // отвечает за общие настройки приложения: название, цветовут и т.п. (элементы которые не могут измениться сами по себе)
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Мои финансы',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const FinanceScreen(),
    );
  }
}

class FinanceScreen extends StatefulWidget { // основной экран проги (StatefulWidget) - динамическое обновление данных
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final TextEditingController incomeController =
      TextEditingController();

  final TextEditingController amountController =
      TextEditingController();

  final TextEditingController categoryController =
      TextEditingController();

  double totalExpenses = 0; // общая сумма всех расходов

  List<String> expenses = []; // список в котором хранятся названия расходов и их суммы

  void addExpense() {
    double? amount = double.tryParse(amountController.text);
    String category = categoryController.text;

    if (amount == null || amount <= 0 || category.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите правильную сумму и название расхода'),
        ),
      );
      return;
    }

    setState(() {
      totalExpenses = totalExpenses + amount; // сообщает Flutter, что данные изменились и экран необходимо обновить

      expenses.add(
        '$category — ${amount.toStringAsFixed(2)} ₽',
      );

      amountController.clear();
      categoryController.clear();
    });
  }

  @override
  void dispose() {
    incomeController.dispose();
    amountController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double income =
        double.tryParse(incomeController.text) ?? 0;

    double balance = income - totalExpenses; // pасчёт остатка: остаток = доход - расход

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои финансы'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Мой финансовый баланс',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: incomeController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Мой доход (руб.)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.account_balance_wallet),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),

            const SizedBox(height: 20),

            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Column(
                  children: [
                    Text(
                      'Доход: ${income.toStringAsFixed(2)} ₽',
                      style: const TextStyle(fontSize: 18),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Расходы: ${totalExpenses.toStringAsFixed(2)} ₽',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.red,
                      ),
                    ),

                    const Divider(height: 25),

                    Text(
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

            const SizedBox(height: 25),

            const Text(
              'Добавить расход',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Название расхода',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.shopping_cart),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Сумма расхода (руб.)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.money),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addExpense,
                child: const Text('Добавить расход'),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'История расходов',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (expenses.isEmpty)
              const Text('Пока расходов нет'),

            if (expenses.isNotEmpty)
              Text(
                expenses.join('\n'),
                style: const TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }
}
