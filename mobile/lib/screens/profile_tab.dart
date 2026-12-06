import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../data/api.dart';
import '../state/farm.dart';
import '../state/session.dart';
import '../widgets/common.dart';
import 'auth/login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late final session = context.read<SessionState>();
  late final _name = TextEditingController(text: session.profile?.fullName);
  late final _phone = TextEditingController(text: session.profile?.phone);
  late final _village = TextEditingController(text: session.profile?.village);
  late final _district = TextEditingController(text: session.profile?.district);
  bool _saving = false;
  bool _locating = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _village, _district]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await session.updateProfile({
        'full_name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'village': _village.text.trim(),
        'district': _district.text.trim(),
      });
      if (mounted) showMessage(context, context.t.saved);
    } catch (_) {
      if (mounted) showMessage(context, context.t.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _useLocation() async {
    final t = context.t;
    setState(() => _locating = true);
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        if (mounted) showMessage(context, t.locationDenied);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
      await session.updateProfile({'lat': pos.latitude, 'lon': pos.longitude});
      if (!mounted) return;
      context.read<FarmState>().refresh();
      showMessage(context, t.locationSaved);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (_) {
      if (mounted) showMessage(context, t.errorGeneric);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final profile = context.watch<SessionState>().profile!;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PashuHeader(subtitle: profile.email),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(t.language),
              const LanguagePicker(),
              SectionTitle(t.profile),
              SectionCard(
                child: Column(
                  children: [
                    TextField(controller: _name, decoration: InputDecoration(labelText: t.fullName)),
                    const SizedBox(height: 12),
                    TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: t.phone)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _village, decoration: InputDecoration(labelText: t.village))),
                        const SizedBox(width: 12),
                        Expanded(child: TextField(controller: _district, decoration: InputDecoration(labelText: t.district))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(label: t.save, busy: _saving, onPressed: _save),
                  ],
                ),
              ),
              SectionTitle(t.myLocation),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(profile.hasLocation ? Icons.location_on : Icons.location_off,
                            color: profile.hasLocation ? AppColors.primary : AppColors.outline),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            profile.hasLocation
                                ? '${profile.lat!.toStringAsFixed(4)}, ${profile.lon!.toStringAsFixed(4)}'
                                : t.locationNotSet,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _locating ? null : _useLocation,
                      icon: _locating
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.my_location),
                      label: Text(t.useCurrentLocation),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(t.about, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant, height: 1.4)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  context.read<FarmState>().clear();
                  session.signOut();
                },
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                icon: const Icon(Icons.logout),
                label: Text(t.signOut),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
