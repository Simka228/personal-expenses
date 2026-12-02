import 'package:flutter/material.dart'; //подключение библиотеки Flutter Material (позволяет использовать эл-ты интерфейса)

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

  void addExpense() { //читаем ввод из полей: 
    double? amount = double.tryParse(amountController.text); //сумма 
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
      //очищение полей суммы и названия для ввода следующего расхода
      amountController.clear(); 
      categoryController.clear(); 
    });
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
        double.tryParse(incomeController.text) ?? 0;

    double balance = income - totalExpenses; // pасчёт остатка: остаток = доход - расход

    return Scaffold(
      appBar: AppBar( //верхняя панель с заголовком по центру
        title: const Text('Мои финансы'),
        centerTitle: true,
      ),

      body: SingleChildScrollView( //позволяет прокручивать, если элементов больше, чем помещается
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

            if (expenses.isNotEmpty)// если расходы есть (добавляются записи через перенос строки)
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
