import 'package:flutter/material.dart';

@immutable
class SplashProduct {
  const SplashProduct({
    required this.id,
    required this.name,
    required this.asset,
    required this.accent,
    required this.orbitIndex,
    required this.delayMs,
  });

  final String id;
  final String name;
  final String asset;
  final Color accent;
  final int orbitIndex;
  final int delayMs;
}

const splashProducts = <SplashProduct>[
  SplashProduct(
    id: 'blu_voucher',
    name: 'Blu Voucher',
    asset: 'assets/splash/products/blu_voucher.webp',
    accent: Color(0xFFC8102E),
    orbitIndex: 0,
    delayMs: 250,
  ),
  SplashProduct(
    id: 'mtn',
    name: 'MTN',
    asset: 'assets/splash/products/mtn.jpg',
    accent: Color(0xFF174A9C),
    orbitIndex: 1,
    delayMs: 375,
  ),
  SplashProduct(
    id: 'cell_c',
    name: 'Cell C',
    asset: 'assets/splash/products/cell_c.jpg',
    accent: Color(0xFFE52829),
    orbitIndex: 2,
    delayMs: 500,
  ),
  SplashProduct(
    id: 'voucher',
    name: 'Voucher',
    asset: 'assets/splash/products/topitup_voucher.png',
    accent: Color(0xFF1664C6),
    orbitIndex: 3,
    delayMs: 625,
  ),
  SplashProduct(
    id: 'ringas',
    name: 'Ringas',
    asset: 'assets/splash/products/ringas.png',
    accent: Color(0xFFD7337D),
    orbitIndex: 4,
    delayMs: 750,
  ),
  SplashProduct(
    id: 'quickbus',
    name: 'QuickBus',
    asset: 'assets/splash/products/quickbus.webp',
    accent: Color(0xFF1965A9),
    orbitIndex: 5,
    delayMs: 875,
  ),
  SplashProduct(
    id: 'visa_card',
    name: 'Visa Card',
    asset: 'assets/splash/products/visa_card.png',
    accent: Color(0xFF8B2677),
    orbitIndex: 6,
    delayMs: 1000,
  ),
  SplashProduct(
    id: 'voip',
    name: 'VoIP',
    asset: 'assets/splash/products/voip.png',
    accent: Color(0xFF13AFA2),
    orbitIndex: 7,
    delayMs: 1125,
  ),
];
