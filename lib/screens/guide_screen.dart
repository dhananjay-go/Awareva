import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Water guide')),
      body: const Center(child: Text('Harvesting tips')),
    );
  }
}
