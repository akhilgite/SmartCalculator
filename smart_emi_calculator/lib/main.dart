import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart EMI Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF44A1A0),
          primary: const Color(0xFF44A1A0),
          secondary: const Color(0xFF0D5C63),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D5C63),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF44A1A0),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF44A1A0), width: 2.0),
          ),
          labelStyle: TextStyle(color: Color(0xFF0D5C63)),
        ),
      ),
      home: const MyHomePage(title: 'Smart EMI Calculator'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _loanController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();

  double? emi;
  double? totalInterest;
  double? totalPayment;

  void calculateEMI() {
    if (_formKey.currentState!.validate()) {
      double principal = double.parse(_loanController.text);
      double rate = double.parse(_rateController.text) / 12 / 100;
      int tenure = int.parse(_tenureController.text) * 12;

      double emiCalc =
          (principal * rate * (pow(1 + rate, tenure))) /
          (pow(1 + rate, tenure) - 1);
      double totalPay = emiCalc * tenure;
      double interest = totalPay - principal;

      setState(() {
        emi = emiCalc;
        totalInterest = interest;
        totalPayment = totalPay;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _loanController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Loan Amount',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter loan amount';
                  }
                  if (double.tryParse(value) == null ||
                      double.parse(value) <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Interest Rate (% per annum)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter interest rate';
                  }
                  if (double.tryParse(value) == null ||
                      double.parse(value) <= 0) {
                    return 'Enter a valid rate';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tenureController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Loan Tenure (years)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter loan tenure';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Enter a valid tenure';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: calculateEMI,
                child: const Text('Calculate'),
              ),
              const SizedBox(height: 24),
              if (emi != null &&
                  totalInterest != null &&
                  totalPayment != null) ...[
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EMI: ₹${emi!.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        Text(
                          'Total Interest: ₹${totalInterest!.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        Text(
                          'Total Payment (Principal + Interest): ₹${totalPayment!.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                PieChart(
                  dataMap: {
                    'Principal': double.parse(_loanController.text),
                    'Interest': totalInterest!,
                  },
                  chartType: ChartType.ring,
                  chartRadius: 150,
                  legendOptions: const LegendOptions(
                    showLegends: true,
                    legendPosition: LegendPosition.right,
                  ),
                  chartValuesOptions: const ChartValuesOptions(
                    showChartValuesInPercentage: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
