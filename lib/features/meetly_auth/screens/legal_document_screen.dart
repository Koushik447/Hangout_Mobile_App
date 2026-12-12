import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/legal_document_type.dart';

class LegalDocumentScreen extends StatelessWidget {
  final LegalDocumentType type;

  const LegalDocumentScreen({super.key, required this.type});

  static const Color _bg = Color(0xFFFBF7F2);
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  @override
  Widget build(BuildContext context) {
    final doc = LegalDocumentContent.forType(type);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left, size: 28, color: _ink),
        ),
        title: Text(
          doc.title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFECE5DC)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.lastUpdated,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _coral,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      doc.summary,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...doc.sections.map(
                (section) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFECE5DC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.heading,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          section.body,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
