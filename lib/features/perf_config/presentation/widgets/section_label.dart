import 'package:flutter/material.dart';
import 'package:manager/core/design/design.dart';

class SectionLabel extends StatelessWidget {
  final String label;
  final Color color;
  const SectionLabel({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return CockpitSectionHeader(
      title: label.toUpperCase(),
      color: color,
    );
  }
}
