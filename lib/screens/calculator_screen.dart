import 'package:material_ui/material_ui.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rainwater calculator')),
      body: const Center(child: Text('Calculator')),
    );
  }
}
