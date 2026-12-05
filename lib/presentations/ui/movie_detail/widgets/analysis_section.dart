// lib/presentations/ui/movie_detail/widgets/analysis_section.dart
// "Psikoteknik Analiz" kartı: yapay zekâ analiz sayfasına giden buton.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';

class MovieAnalysisSection extends StatelessWidget {
  const MovieAnalysisSection({super.key, required this.onAnalyze});

  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.scheme.outlineVariant.withValues(alpha: 0.40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.psychology_alt_outlined,
                  size: 22,
                  color: context.scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Psikoteknik Analiz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Yapay zekâ ile filmin karakter psikolojisini, iç çatışmalarını '
            've anlatım tekniğini keşfet.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAnalyze,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('Analiz Yap'),
            ),
          ),
        ],
      ),
    );
  }
}
