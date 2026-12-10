import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/content.dart';

/// Reihenfolge der Fächer in der App.
const List<String> subjectFiles = ['ap1', 'planung', 'algorithmen', 'wiso'];

Content parseContent(Iterable<String> jsonDocuments) => Content([
  for (final doc in jsonDocuments)
    Subject.fromJson(jsonDecode(doc) as Map<String, dynamic>),
]);

Future<Content> loadContent() async {
  final documents = await Future.wait([
    for (final name in subjectFiles)
      rootBundle.loadString('assets/questions/$name.json'),
  ]);
  return parseContent(documents);
}
