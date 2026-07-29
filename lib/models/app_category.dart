import 'package:flutter/material.dart';

import 'style_option.dart';

class AppCategory {
  const AppCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.styles,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<StyleOption> styles;

  static const List<AppCategory> all = [
    AppCategory(
      id: 'room_renovation',
      title: 'Room Renovation',
      subtitle: 'Redesign an interior in a chosen style.',
      icon: Icons.chair_rounded,
      accent: Color(0xFF1F7A8C),
      styles: [
        StyleOption(
          id: 'modern_minimalist',
          label: 'Modern Minimalist',
          description: 'Clean lines, open space, and a calm palette.',
        ),
        StyleOption(
          id: 'scandinavian',
          label: 'Scandinavian',
          description: 'Bright wood, airy light, and cozy simplicity.',
        ),
        StyleOption(
          id: 'industrial',
          label: 'Industrial',
          description: 'Raw textures, matte metal, and urban loft energy.',
        ),
        StyleOption(
          id: 'bohemian',
          label: 'Bohemian',
          description: 'Layered textures, warm tones, and artistic character.',
        ),
      ],
    ),
    AppCategory(
      id: 'hairstyle_change',
      title: 'Hairstyle Change',
      subtitle: 'Try a fresh cut or completely new look.',
      icon: Icons.face_retouching_natural_rounded,
      accent: Color(0xFF0E7490),
      styles: [
        StyleOption(
          id: 'buzz_cut',
          label: 'Buzz Cut',
          description: 'Ultra short, sharp, and confident.',
        ),
        StyleOption(
          id: 'long_wavy',
          label: 'Long Wavy',
          description: 'Soft waves with natural volume and movement.',
        ),
        StyleOption(
          id: 'bob',
          label: 'Bob',
          description: 'Polished, face-framing, and timeless.',
        ),
        StyleOption(
          id: 'curly',
          label: 'Curly',
          description: 'Defined curls with bounce and texture.',
        ),
      ],
    ),
    AppCategory(
      id: 'empty_land_house',
      title: 'Empty Land -> House',
      subtitle: 'Visualize a house built on a vacant lot.',
      icon: Icons.home_work_rounded,
      accent: Color(0xFF2563EB),
      styles: [
        StyleOption(
          id: 'modern_villa',
          label: 'Modern Villa',
          description: 'Large glass surfaces and crisp contemporary geometry.',
        ),
        StyleOption(
          id: 'suburban_family',
          label: 'Suburban Family Home',
          description: 'Practical, warm, and welcoming family architecture.',
        ),
        StyleOption(
          id: 'tudor',
          label: 'Tudor',
          description: 'Classic rooflines with charming traditional detail.',
        ),
        StyleOption(
          id: 'tiny_house',
          label: 'Tiny House',
          description: 'Compact, efficient, and beautifully designed.',
        ),
      ],
    ),
    AppCategory(
      id: 'garden_landscaping',
      title: 'Garden Landscaping',
      subtitle: 'Reimagine the garden with a fresh layout.',
      icon: Icons.yard_rounded,
      accent: Color(0xFF15803D),
      styles: [
        StyleOption(
          id: 'zen_garden',
          label: 'Zen Garden',
          description: 'Balanced stone, soft planting, and calming symmetry.',
        ),
        StyleOption(
          id: 'modern_garden',
          label: 'Modern Garden',
          description: 'Structured paths, trimmed hedges, and sleek materials.',
        ),
        StyleOption(
          id: 'cottage',
          label: 'Cottage Garden',
          description: 'Lush blooms, layered greenery, and a romantic feel.',
        ),
        StyleOption(
          id: 'tropical',
          label: 'Tropical',
          description: 'Bold foliage, rich textures, and vibrant planting.',
        ),
      ],
    ),
  ];

  static AppCategory? byId(String id) {
    for (final category in all) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }
}
