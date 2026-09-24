import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/shared/widgets/common.dart';

class PreferencesForm extends ConsumerStatefulWidget {
  const PreferencesForm({super.key, required this.completeOnboarding, this.title});

  final bool completeOnboarding;
  final String? title;

  @override
  ConsumerState<PreferencesForm> createState() => _PreferencesFormState();
}

class _PreferencesFormState extends ConsumerState<PreferencesForm> {
  List<CategoryModel> _categories = [];
  final _selected = <String>{};
  double _minutes = 60;
  bool _location = false;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final categories = await ref.read(apiProvider).categories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_selected.isEmpty) {
      showAppMessage(context, AppLocalizations.of(context).pickCategory);
      return;
    }
    setState(() => _saving = true);
    try {
      final api = ref.read(apiProvider);
      await api.savePreferences(
        categorySlugs: _selected.toList(),
        availableMinutes: _minutes.round(),
        locationEnabled: _location,
        completeOnboarding: widget.completeOnboarding,
      );
      final user = await api.me();
      ref.read(sessionProvider.notifier).setUser(user);
      if (mounted && !widget.completeOnboarding) showAppMessage(context, AppLocalizations.of(context).prefsSaved);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.accent));
    if (_error != null) return ErrorPanel(message: _error!, onRetry: _load);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      children: [
        Text(widget.title ?? AppLocalizations.of(context).onboardingTitle, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.05)),
        const SizedBox(height: 8),
        Text(AppLocalizations.of(context).onboardingHint, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in _categories)
              FilterChip(
                label: Text(AppLocalizations.of(context).categoryLabel(category.slug, category.name)),
                selected: _selected.contains(category.slug),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selected.add(category.slug);
                    } else {
                      _selected.remove(category.slug);
                    }
                  });
                },
                selectedColor: AppColors.accent,
                checkmarkColor: AppColors.background,
                labelStyle: TextStyle(
                  color: _selected.contains(category.slug) ? AppColors.background : AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
                side: const BorderSide(color: AppColors.line),
                backgroundColor: AppColors.surface,
              ),
          ],
        ),
        const SizedBox(height: 28),
        Text(AppLocalizations.of(context).availableTime(_minutes.round()), style: const TextStyle(fontWeight: FontWeight.w700)),
        Slider(
          value: _minutes,
          min: 15,
          max: 180,
          divisions: 11,
          activeColor: AppColors.accent,
          label: '${_minutes.round()} min',
          onChanged: (value) => setState(() => _minutes = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(AppLocalizations.of(context).useLocation),
          subtitle: Text(AppLocalizations.of(context).useLocationHint, style: const TextStyle(color: AppColors.muted)),
          value: _location,
          activeThumbColor: AppColors.background,
          activeTrackColor: AppColors.accent,
          onChanged: (value) => setState(() => _location = value),
        ),
        const SizedBox(height: 20),
        WhyNotButton(label: widget.completeOnboarding ? AppLocalizations.of(context).letsGo : AppLocalizations.of(context).save, loading: _saving, onPressed: _save),
      ],
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: PreferencesForm(completeOnboarding: true)));
  }
}
