import 'package:flutter/material.dart';

import 'badge_item.dart';

/// Tampilan tiap badge. Status dan progresnya ditentukan backend; `id` harus
/// sama dengan `BADGE_TARGETS` di `badge.service.ts`.
class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.description,
    required this.requirement,
    required this.cardColor,
  });

  final String id;
  final String name;
  final String assetPath;
  final String description;
  final String requirement;
  final Color cardColor;

  BadgeItem toItem({
    required bool owned,
    String? obtainedDate,
    double? progress,
  }) => BadgeItem(
    id: id,
    name: name,
    assetPath: assetPath,
    description: description,
    requirement: requirement,
    cardColor: cardColor,
    status: owned ? BadgeStatus.owned : BadgeStatus.locked,
    obtainedDate: obtainedDate,
    progress: progress,
  );
}

const badgeCatalog = [
  BadgeDefinition(
    id: 'pelukis_hebat',
    name: 'Pelukis Hebat',
    assetPath: 'assets/badge/pelukis hebat.png',
    description: 'Tunjukkan kemampuan menggambarmu.',
    requirement: 'Selesaikan semua 5 level Sketch Challenge.',
    cardColor: Color(0xFFFFF5D9),
  ),
  BadgeDefinition(
    id: 'kreatif_banget',
    name: 'Kreatif Banget',
    assetPath: 'assets/badge/kreatif banget.png',
    description: 'Ide kreatifmu semakin hebat.',
    requirement: 'Raih 3 bintang di 3 level Sketch Challenge.',
    cardColor: Color(0xFFEEE8FF),
  ),
  BadgeDefinition(
    id: 'penjelajah_cilik',
    name: 'Penjelajah Cilik',
    assetPath: 'assets/badge/penjelajah cilik.png',
    description: 'Jelajahi dunia belajar dengan berani.',
    requirement: 'Selesaikan semua 11 stage Jelajah Cilik.',
    cardColor: Color(0xFFEAF3FF),
  ),
  BadgeDefinition(
    id: 'master_misi',
    name: 'Master Misi',
    assetPath: 'assets/badge/master misi.png',
    description: 'Kamu jago menyelesaikan misi.',
    requirement: 'Selesaikan 20 misi.',
    cardColor: Color(0xFFE7F8ED),
  ),
  BadgeDefinition(
    id: 'si_jago_cerita',
    name: 'Si Jago Cerita',
    assetPath: 'assets/badge/si jago cerita.png',
    description: 'Ceritakan ide hebatmu.',
    requirement: 'Buat 10 cerita dari gambarmu.',
    cardColor: Color(0xFFFCEBFA),
  ),
  BadgeDefinition(
    id: 'jago_puzzle',
    name: 'Jago Puzzle',
    assetPath: 'assets/badge/jago puzzle.png',
    description: 'Semua kepingan kamu susun dengan tepat.',
    requirement: 'Selesaikan keempat puzzle Susun Gambar, masing-masing 3 kali.',
    cardColor: Color(0xFFE0F7F5),
  ),
];
