import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef CatalogLoader = Future<List<Map<String, dynamic>>> Function();
CatalogLoader? liveCatalogLoader;
Future<List<Map<String, dynamic>>> localCatalog() async {
  final data = jsonDecode(await rootBundle.loadString('assets/catalog.json'))
      as Map<String, dynamic>;
  return (data['packages'] as Map<String, dynamic>)
      .values
      .map((v) => Map<String, dynamic>.from(v as Map))
      .toList();
}

String describe(Map<String, dynamic> p) =>
    '${p['name']} — BDT ${p['price']}\n${p['photographers']} photographers • ${p['cinematographers']} cinematographers\n${p['coverageHours']} hours • ${p['editedPhotos']} edited photos';
String recommend(String question, List<Map<String, dynamic>> catalog) {
  final q = question.toLowerCase();
  final items = catalog
      .where((p) =>
          p['active'] == true &&
          p['price'] is num &&
          p['coverageHours'] is num &&
          p['photographers'] is num &&
          p['cinematographers'] is num &&
          p['editedPhotos'] is num)
      .toList()
    ..sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
  if (q.contains('reliable') || q.contains('reliability'))
    return 'Reliability cannot be inferred from price. Confirm team experience, portfolio, availability and service terms with the administrator.';
  if (q.contains('book') || q.contains('payment') || q.contains('cod'))
    return 'Select a package and submit your event details. Payment is Cash on Delivery. Booking requires administrator confirmation.';
  if (items.isEmpty)
    return 'No active packages are available. Please contact the administrator.';
  if (q.contains('offer') || q.contains('discount'))
    return 'Please check the Special Offers section and confirm current terms with the administrator.';
  final budgetMatch = RegExp(
          r'(?:budget\s*(?:is|of|:)?\s*(?:bdt|tk|৳)?\s*|(?:bdt|tk|৳)\s*|under\s+|within\s+)([\d,]+)')
      .firstMatch(q);
  final budget = budgetMatch == null
      ? null
      : int.tryParse(budgetMatch.group(1)!.replaceAll(',', ''));
  final hours = RegExp(r'(\d+)\s*hours?').firstMatch(q);
  final photographers =
      RegExp(r'(\d+)\s*(?:photographers?|cameramen|cameraman)').firstMatch(q);
  final cinematographers = RegExp(r'(\d+)\s*cinematographers?').firstMatch(q);
  final needVideo = q.contains('with cinematography') ||
      q.contains('need cinematography') ||
      q.contains('includes cinematography');
  final categoryIds = [
    'wedding',
    'nikah',
    'walima',
    'engagement',
    'anniversary',
    'birthday',
    'corporate',
    'other_events'
  ];
  final matchingCategories =
      categoryIds.where((id) => q.contains(id.replaceAll('_', ' ')));
  final category = matchingCategories.isEmpty ? null : matchingCategories.first;
  final matches = items
      .where((p) =>
          (budget == null || p['price'] <= budget) &&
          (hours == null || p['coverageHours'] >= int.parse(hours.group(1)!)) &&
          (photographers == null ||
              p['photographers'] >= int.parse(photographers.group(1)!)) &&
          (cinematographers == null ||
              p['cinematographers'] >= int.parse(cinematographers.group(1)!)) &&
          (!needVideo || p['cinematographers'] > 0) &&
          (category == null ||
              (p['categoryIds'] is List &&
                  (p['categoryIds'] as List).contains(category))))
      .toList();
  if (matches.isEmpty)
    return 'No active package matches all your requirements. Try a different budget or coverage duration.';
  if (q.contains('compare') ||
      q.contains('how many') ||
      q.contains('how long') ||
      needVideo) return matches.map(describe).join('\n\n');
  for (final p in matches) {
    if (q.contains('${p['name']}'.toLowerCase())) return describe(p);
  }
  if (budget != null ||
      hours != null ||
      photographers != null ||
      cinematographers != null)
    return 'Recommended match (lowest price meeting your stated requirements):\n\n${describe(matches.first)}\n\nSubject to availability and admin confirmation.';
  if (q.contains('best') || q.contains('recommend') || q.contains('package'))
    return 'Please share your budget, required coverage hours and crew size. Available options:\n\n${matches.map(describe).join('\n\n')}';
  return 'I can compare packages using event type, budget, photographers, cinematographers and coverage hours. What are your requirements?';
}

class PhotographyAssistant extends StatefulWidget {
  const PhotographyAssistant({super.key});
  @override
  State<PhotographyAssistant> createState() => _PhotographyAssistantState();
}

class _PhotographyAssistantState extends State<PhotographyAssistant> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final messages = <({bool user, String text})>[];
  bool busy = false;
  String source = 'Sample catalog';
  static const suggestions = [
    'Which package is best for my wedding?',
    'My budget is BDT 15,000 and I need 6 hours',
    'How many photographers are included?',
    'Which package includes cinematography?',
    'How long will the team stay?',
    'Which package is more reliable?'
  ];
  Future<void> send(String text) async {
    if (busy || text.trim().isEmpty) return;
    setState(() {
      busy = true;
      messages.add((user: true, text: text.trim()));
      input.clear();
    });
    String answer;
    try {
      final loader = liveCatalogLoader;
      final catalog = await (loader == null ? localCatalog() : loader());
      source = loader == null ? 'Sample catalog' : 'Live Firestore catalog';
      answer = recommend(text, catalog);
    } catch (_) {
      source = 'Catalog unavailable';
      answer =
          'The catalog could not be loaded. Please check the connection and try again.';
    }
    if (!mounted) return;
    setState(() {
      messages.add((user: false, text: answer));
      busy = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
        child: Padding(
            padding: EdgeInsets.fromLTRB(
                16, 12, 16, MediaQuery.viewInsetsOf(context).bottom + 12),
            child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .68,
                child: Column(children: [
                  Row(children: [
                    const Icon(Icons.auto_awesome),
                    const SizedBox(width: 10),
                    const Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('EverFrame AI',
                              style: TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.bold)),
                          Text('Smart Photography Assistant')
                        ])),
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close))
                  ]),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Text(source,
                          style: Theme.of(context).textTheme.labelSmall)),
                  const Divider(),
                  Expanded(
                      child: ListView(controller: scroll, children: [
                    const Text(
                        'Hello! Tell me about your event, budget and coverage needs.'),
                    if (messages.isEmpty)
                      ...suggestions.map((s) => OutlinedButton(
                          onPressed: busy ? null : () => send(s),
                          child: Text(s))),
                    ...messages.map((m) => Align(
                        alignment: m.user
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            padding: const EdgeInsets.all(12),
                            constraints: const BoxConstraints(maxWidth: 320),
                            decoration: BoxDecoration(
                                color: m.user
                                    ? colors.primary
                                    : colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(14)),
                            child: Text(m.text,
                                style: TextStyle(
                                    color: m.user
                                        ? colors.onPrimary
                                        : colors.onSurface))))),
                    if (busy) const LinearProgressIndicator()
                  ])),
                  Row(children: [
                    Expanded(
                        child: TextField(
                            controller: input,
                            onSubmitted: send,
                            decoration: const InputDecoration(
                                hintText: 'Ask EverFrame AI...'))),
                    IconButton(
                        onPressed: busy ? null : () => send(input.text),
                        icon: const Icon(Icons.send))
                  ])
                ]))));
  }
}
