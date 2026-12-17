import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MaterialApp(home: CatalogCheck()));
}
class CatalogCheck extends StatelessWidget {
  const CatalogCheck({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('EverFrame Firebase Check')),
    body: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
      stream: FirebaseFirestore.instance.collection('packages').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('No packages found. Import the catalog first.'));
        return ListView(children: docs.map((doc) {
          final p = doc.data();
          return ListTile(title: Text('${p['name']} — BDT ${p['price']}'), subtitle: Text('${p['photographers']} photographers, ${p['cinematographers']} cinematographers, ${p['coverageHours']} hours'));
        }).toList());
      },
    ),
  );
}
