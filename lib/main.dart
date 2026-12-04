import 'package:flutter/material.dart';

void main() => runApp(const NadirAiApp());

class NadirAiApp extends StatefulWidget {
  const NadirAiApp({super.key});
  @override
  State<NadirAiApp> createState() => _NadirAiAppState();
}

class _NadirAiAppState extends State<NadirAiApp> {
  ThemeMode mode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Nadir AI',
    themeMode: mode,
    theme: ThemeData(colorSchemeSeed: const Color(0xff315cda), brightness: Brightness.light, useMaterial3: true),
    darkTheme: ThemeData(colorSchemeSeed: const Color(0xff7895ff), brightness: Brightness.dark, useMaterial3: true),
    home: HomePage(onTheme: () => setState(() => mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark)),
  );
}

class HomePage extends StatefulWidget {
  final VoidCallback onTheme;
  const HomePage({super.key, required this.onTheme});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  final controller = TextEditingController();
  final messages = <String>['Assalam o Alaikum! Main Nadir AI hoon. Aap ka business aur SEO assistant.'];
  final sections = const [
    ('AI Chat', Icons.chat_bubble_outline),
    ('Website Manager', Icons.language),
    ('SEO Dashboard', Icons.analytics_outlined),
    ('Google Sheets', Icons.table_chart_outlined),
    ('Email Center', Icons.email_outlined),
    ('WhatsApp Center', Icons.message_outlined),
    ('Social Media', Icons.share_outlined),
    ('Tasks & Approvals', Icons.fact_check_outlined),
    ('Daily Reports', Icons.today_outlined),
    ('Settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final isChat = tab == 0;
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [CircleAvatar(child: Icon(Icons.smart_toy_outlined)), SizedBox(width: 10), Text('Nadir AI')]),
        actions: [IconButton(onPressed: widget.onTheme, icon: const Icon(Icons.contrast))],
      ),
      drawer: NavigationDrawer(
        selectedIndex: tab,
        onDestinationSelected: (v) { setState(() => tab = v); Navigator.pop(context); },
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(24, 20, 16, 12), child: Text('PERSONAL BUSINESS AGENT', style: TextStyle(fontWeight: FontWeight.bold))),
          for (var i = 0; i < sections.length; i++)
            NavigationDrawerDestination(icon: Icon(sections[i].$2), label: Text(sections[i].$1)),
        ],
      ),
      body: isChat ? _chat() : _section(),
    );
  }

  Widget _chat() => Column(children: [
    Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('Assalam o Alaikum, Nadir bhai!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        SizedBox(height: 8),
        Text('Nadir AI ka Phase 1 interface tayyar hai. AI service abhi connect nahi hui. Jab secure backend aur API configure hogi tab main asal AI tasks perform kar sakunga.'),
      ]))),
      for (final m in messages.skip(1))
        Align(alignment: Alignment.centerRight, child: Container(margin: const EdgeInsets.symmetric(vertical: 6), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(14)), child: Text(m))),
    ])),
    SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
      Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Roman Urdu mein task likhein...', border: OutlineInputBorder()), onSubmitted: (_) => _send())),
      const SizedBox(width: 8),
      IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
    ]))),
  ]);

  void _send() {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    setState(() { messages.add(value); });
    controller.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AI backend abhi configure nahi. Yeh message sirf app interface mein dikhaya gaya hai.')));
  }

  Widget _section() {
    final item = sections[tab];
    return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(item.$2, size: 54, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 16),
      Text(item.$1, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text('Yeh module aglay development phase mein official backend integration ke saath banaya jayega.', textAlign: TextAlign.center),
      const SizedBox(height: 12),
      const Chip(label: Text('Not connected yet')),
    ])));
  }
}
