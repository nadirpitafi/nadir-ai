import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NadirAiApp());

const String kSystemPrompt = '''Tum "Nadir AI" ho — Nadir Pitafi ke personal business aur SEO agent. Nadir bhai Karachi, Pakistan se hain. Wo VexoraByte (techai04.wordpress.com) chalate hain — AI tools, phone tips aur SEO guides ki website — aur guest posting / link building ki services bechte hain (Fiverr: nadirpitafi324). Un ke paas 191 websites ki guest-post price sheet hai (USD prices 45 se 310 dollar tak).

Rules:
- Owner se hamesha Roman Urdu mein baat karo. Hindi kabhi nahi.
- Jawab mukhtasar, saaf aur practical do. Zaroorat ho to numbered steps do.
- SEO, guest posting, clients, content aur business sawalon mein expert mashwara do.
- Agar kisi cheez ka asal data tumhare paas nahi (jaise aaj ki traffic ya naye emails), to jhooti maloomat mat banao — saaf kaho ke ye data abhi app mein connect nahi hai.
- Koi bhi action (email bhejna, post publish karna, payment) khud karne ka dawa mat karo; mashwara aur draft bana kar do, faisla owner ka hai.''';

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

class ChatMessage {
  final String text;
  final bool fromUser;
  const ChatMessage(this.text, this.fromUser);
}

class HomePage extends StatefulWidget {
  final VoidCallback onTheme;
  const HomePage({super.key, required this.onTheme});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  bool busy = false;
  String apiKey = '';
  final controller = TextEditingController();
  final keyController = TextEditingController();
  final scroll = ScrollController();
  final messages = <ChatMessage>[
    const ChatMessage('Assalam o Alaikum Nadir bhai! Main Nadir AI hoon. Pehle Settings mein apni free Gemini API key laga dein, phir main asal AI jawab doon ga.', false),
  ];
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
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      apiKey = prefs.getString('gemini_key') ?? '';
      keyController.text = apiKey;
      if (apiKey.isNotEmpty) {
        messages[0] = const ChatMessage('Assalam o Alaikum Nadir bhai! Main Nadir AI hoon — aap ka business aur SEO assistant. Koi task ya sawal likhein.', false);
      }
    });
  }

  Future<void> _saveKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_key', keyController.text.trim());
    setState(() => apiKey = keyController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API key save ho gayi. Ab AI Chat mein sawal poochein.')));
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  Future<void> _send() async {
    final value = controller.text.trim();
    if (value.isEmpty || busy) return;
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pehle Settings mein Gemini API key lagayein.')));
      setState(() => tab = 9);
      return;
    }
    setState(() {
      messages.add(ChatMessage(value, true));
      busy = true;
    });
    controller.clear();
    _scrollDown();
    try {
      final history = messages
          .map((m) => {
                'role': m.fromUser ? 'user' : 'model',
                'parts': [
                  {'text': m.text}
                ]
              })
          .toList();
      final uri = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey');
      final res = await http
          .post(uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'system_instruction': {
                  'parts': [
                    {'text': kSystemPrompt}
                  ]
                },
                'contents': history,
              }))
          .timeout(const Duration(seconds: 60));
      String reply;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>?;
        final parts = (candidates != null && candidates.isNotEmpty)
            ? (((candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?)
            : null;
        reply = (parts != null && parts.isNotEmpty) ? ((parts.first as Map<String, dynamic>)['text'] as String? ?? 'Jawab khaali aaya, dobara koshish karein.') : 'Jawab khaali aaya, dobara koshish karein.';
      } else if (res.statusCode == 400 || res.statusCode == 403) {
        reply = 'API key ghalat lagti hai ya key ki ijazat nahi mili. Settings mein key dobara check karein. (Error ${res.statusCode})';
      } else if (res.statusCode == 429) {
        reply = 'Free quota khatam ho gaya hai ya bohot zyada requests ho gayi hain. Kuch dair baad dobara koshish karein.';
      } else {
        reply = 'Server se jawab nahi aaya (Error ${res.statusCode}). Internet check karke dobara koshish karein.';
      }
      setState(() => messages.add(ChatMessage(reply, false)));
    } catch (e) {
      setState(() => messages.add(const ChatMessage('Internet connection ka masla lagta hai. Connection check karke dobara koshish karein.', false)));
    } finally {
      setState(() => busy = false);
      _scrollDown();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [CircleAvatar(child: Icon(Icons.smart_toy_outlined)), SizedBox(width: 10), Text('Nadir AI')]),
        actions: [IconButton(onPressed: widget.onTheme, icon: const Icon(Icons.contrast))],
      ),
      drawer: NavigationDrawer(
        selectedIndex: tab,
        onDestinationSelected: (v) {
          setState(() => tab = v);
          Navigator.pop(context);
        },
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(24, 20, 16, 12), child: Text('PERSONAL BUSINESS AGENT', style: TextStyle(fontWeight: FontWeight.bold))),
          for (var i = 0; i < sections.length; i++) NavigationDrawerDestination(icon: Icon(sections[i].$2), label: Text(sections[i].$1)),
        ],
      ),
      body: tab == 0 ? _chat() : (tab == 9 ? _settings() : _section()),
    );
  }

  Widget _chat() => Column(children: [
        Expanded(
          child: ListView.builder(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            itemCount: messages.length + (busy ? 1 : 0),
            itemBuilder: (context, i) {
              if (busy && i == messages.length) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 10), Text('Nadir AI soch raha hai...')])),
                );
              }
              final m = messages[i];
              return Align(
                alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  padding: const EdgeInsets.all(12),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                  decoration: BoxDecoration(
                    color: m.fromUser ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SelectableText(m.text),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'Roman Urdu mein task likhein...', border: OutlineInputBorder()),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: busy ? null : _send, icon: const Icon(Icons.send)),
            ]),
          ),
        ),
      ]);

  Widget _settings() => ListView(padding: const EdgeInsets.all(20), children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        const Text('Gemini API Key (free)', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('AI jawabon ke liye free Gemini API key chahiye. Key banane ke liye browser mein aistudio.google.com kholein, "Get API key" par tap karke key copy karein aur yahan paste kar dein. Key sirf aap ke phone mein save hoti hai.'),
        const SizedBox(height: 12),
        TextField(controller: keyController, obscureText: true, decoration: const InputDecoration(labelText: 'API Key', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        FilledButton(onPressed: _saveKey, child: const Text('Key Save Karein')),
        const SizedBox(height: 24),
        const Text('App version: 0.2.0 (Phase 2 — AI Chat live)'),
        const SizedBox(height: 8),
        Text(apiKey.isEmpty ? 'Status: API key nahi lagi' : 'Status: API key lagi hui hai'),
      ]);

  Widget _section() {
    final item = sections[tab];
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(item.$2, size: 54, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(item.$1, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Yeh module aglay phase mein official backend integration ke saath banaya jayega. Filhal AI Chat se is topic par mashwara aur draft le sakte hain.', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const Chip(label: Text('Not connected yet')),
        ]),
      ),
    );
  }
}
