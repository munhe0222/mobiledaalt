// Google Maps-аар байршил, замыг нээх.
// Утсан дээр Google Maps апп, компьютер дээр хөтчид maps.google.com нээгдэнэ.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common.dart';

// Нэг цэгийг Google Maps дээр харуулна
Future<void> openInGoogleMaps(BuildContext context, double lat, double lng) {
  return _open(context, 'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
}

// Хоёр цэгийн хоорондох замыг Google Maps дээр харуулна
Future<void> openDirectionsInGoogleMaps(
    BuildContext context, double fromLat, double fromLng, double toLat, double toLng) {
  return _open(
    context,
    'https://www.google.com/maps/dir/?api=1&origin=$fromLat,$fromLng&destination=$toLat,$toLng&travelmode=driving',
  );
}

Future<void> _open(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showMessage(context, 'Google Maps нээгдсэнгүй');
}

// "Google Maps-аар нээх" товч
class GoogleMapsButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const GoogleMapsButton({super.key, required this.onPressed, this.label = 'Google Maps-аар нээх'});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.map_outlined, size: 18, color: Color(0xFF1A73E8)),
      label: Text(label, style: const TextStyle(color: Color(0xFF1A73E8))),
      style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFBBD3F7))),
    );
  }
}
