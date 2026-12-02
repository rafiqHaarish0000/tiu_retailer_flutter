import 'package:flutter/material.dart';

/// Where a product card sits in the splash composition.
enum SplashProductSlot {
  topLeft,
  topRight,
  middleLeft,
  middleRight,
  bottomLeft,
  bottomRight,
}

/// Presentation data for one product shown orbiting the main brand.
///
/// The products, icons and colours mirror the real dashboard services in
/// `lib/ui/dashboard/data/dashboard_services.dart` so the splash never shows a
/// service the retailer cannot actually use.
@immutable
class SplashProduct {
  const SplashProduct({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.foreground,
    required this.background,
    required this.slot,
    this.sizeFactor = 1,
    this.tiltDegrees = 0,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color foreground;
  final Color background;
  final SplashProductSlot slot;
  final double sizeFactor;
  final double tiltDegrees;
}

const splashProducts = <SplashProduct>[
  SplashProduct(
    title: 'Supplier Payments',
    subtitle: 'Vendor payout',
    icon: Icons.local_shipping_outlined,
    foreground: Color(0xFF1769E8),
    background: Color(0xFFEAF3FF),
    slot: SplashProductSlot.topLeft,
    sizeFactor: 1,
    tiltDegrees: -5,
  ),
  SplashProduct(
    title: 'Wholesaler Payments',
    subtitle: 'Settlements',
    icon: Icons.domain_outlined,
    foreground: Color(0xFFE13636),
    background: Color(0xFFFFE8E8),
    slot: SplashProductSlot.topRight,
    sizeFactor: 1.08,
    tiltDegrees: 4,
  ),
  SplashProduct(
    title: 'Transfer to Wallet',
    subtitle: 'Float transfer',
    icon: Icons.account_balance_wallet_outlined,
    foreground: Color(0xFFE57800),
    background: Color(0xFFFFF8DE),
    slot: SplashProductSlot.middleLeft,
    sizeFactor: 0.92,
    tiltDegrees: -4,
  ),
  SplashProduct(
    title: 'Top It Up Voucher',
    subtitle: 'Prepaid PINs',
    icon: Icons.confirmation_number_outlined,
    foreground: Color(0xFF8B25F5),
    background: Color(0xFFF5ECFF),
    slot: SplashProductSlot.middleRight,
    sizeFactor: 1.04,
    tiltDegrees: 5,
  ),
  SplashProduct(
    title: 'Account Payments',
    subtitle: 'Instant EFT',
    icon: Icons.account_balance_outlined,
    foreground: Color(0xFFB56A00),
    background: Color(0xFFFFF8DE),
    slot: SplashProductSlot.bottomLeft,
    sizeFactor: 1,
    tiltDegrees: 3,
  ),
  SplashProduct(
    title: 'Money Transfers',
    subtitle: 'Remittance',
    icon: Icons.public_outlined,
    foreground: Color(0xFF15934B),
    background: Color(0xFFE8FAEF),
    slot: SplashProductSlot.bottomRight,
    sizeFactor: 0.88,
    tiltDegrees: -4,
  ),
];
