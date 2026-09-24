import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/shared/widgets/common.dart';

class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key, this.initial});

  final MissionModel? initial;

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> {
  MissionModel? _mission;
  bool _busy = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _mission = widget.initial;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    if (_mission == null) _loadActive();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadActive() async {
    try {
      final mission = await ref.read(apiProvider).activeMission();
      if (mounted) setState(() => _mission = mission);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    }
  }

  String _remaining(DateTime? expiresAt, String timeUp) {
    if (expiresAt == null) return '';
    final diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) return timeUp;
    final minutes = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${diff.inHours > 0 ? '${diff.inHours}:' : ''}$minutes:$seconds';
  }

  Future<void> _accept() async {
    final mission = _mission;
    if (mission?.assignmentId == null) return;
    setState(() => _busy = true);
    try {
      final updated = await ref.read(apiProvider).acceptMission(mission!.assignmentId!);
      if (mounted) setState(() => _mission = updated);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mission = _mission;
    return Scaffold(
      appBar: AppBar(),
      body: mission == null
          ? Center(child: Text(l10n.noQuest, style: const TextStyle(color: AppColors.muted)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Text(l10n.placeLabel(mission.locationLabel).toUpperCase(), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700, letterSpacing: 1.4, fontSize: 12)),
                const SizedBox(height: 10),
                Text(mission.title, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.05, letterSpacing: -0.6)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    MetaChip(label: l10n.difficultyLabel(mission.difficulty)),
                    MetaChip(label: l10n.minutesCount(mission.estimatedMinutes)),
                    MetaChip(label: l10n.proofLabel(mission.proofType)),
                    MetaChip(label: '+${formatInt(mission.xpReward)} XP'),
                  ],
                ),
                const SizedBox(height: 22),
                Text(mission.description, style: const TextStyle(fontSize: 18, height: 1.45)),
                if (mission.rules != null) ...[
                  const SizedBox(height: 16),
                  Text(mission.rules!, style: const TextStyle(color: AppColors.muted, height: 1.4)),
                ],
                if (mission.assignmentStatus == 'ACCEPTED') ...[
                  const SizedBox(height: 18),
                  Text(l10n.timeLeft(_remaining(mission.expiresAt, l10n.timeUp)), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 1)),
                ],
                const SizedBox(height: 28),
                if (mission.reviewStatus == 'PENDING')
                  Text(l10n.pendingReviewBody, style: const TextStyle(color: AppColors.accent, height: 1.4))
                else if (mission.assignmentStatus == 'OFFERED')
                  WhyNotButton(label: l10n.acceptQuest, icon: Icons.arrow_forward_rounded, loading: _busy, onPressed: _accept)
                else if (mission.assignmentStatus == 'ACCEPTED')
                  WhyNotButton(label: l10n.sendProof, icon: Icons.arrow_forward_rounded, onPressed: () => context.push('/proof', extra: mission))
                else
                  Text(l10n.catalogHint, style: const TextStyle(color: AppColors.muted)),
                if (mission.requiresGps || mission.hasTarget) ...[
                  const SizedBox(height: 12),
                  WhyNotButton(label: l10n.openMap, secondary: true, onPressed: () => context.push('/map', extra: mission)),
                ],
                if (mission.assignmentId != null && mission.reviewStatus != 'PENDING') ...[
                  const SizedBox(height: 12),
                  WhyNotButton(label: l10n.skipQuest, secondary: true, onPressed: () => context.push('/skip', extra: mission)),
                ],
              ],
            ),
    );
  }
}

class ProofScreen extends ConsumerStatefulWidget {
  const ProofScreen({super.key, required this.mission});

  final MissionModel mission;

  @override
  ConsumerState<ProofScreen> createState() => _ProofScreenState();
}

class _ProofScreenState extends ConsumerState<ProofScreen> {
  String? _photoPath;
  String? _videoPath;
  double? _latitude;
  double? _longitude;
  bool _confirmed = false;
  bool _busy = false;
  String? _locationMessage;

  bool get _needsMedia =>
      widget.mission.proofType == 'PHOTO' ||
      widget.mission.proofType == 'PHOTO_GPS' ||
      widget.mission.proofType == 'VIDEO' ||
      widget.mission.proofType == 'CONFIRMATION';
  bool get _needsGps => widget.mission.requiresGps || widget.mission.proofType == 'GPS' || widget.mission.proofType == 'PHOTO_GPS';

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(source: source, imageQuality: 70, maxWidth: 1600);
      if (file != null) setState(() { _photoPath = file.path; _videoPath = null; });
    } catch (_) {
      if (mounted) showAppMessage(context, AppLocalizations.of(context).cameraError);
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await ImagePicker().pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 20));
      if (file != null) setState(() { _videoPath = file.path; _photoPath = null; });
    } catch (_) {
      if (mounted) showAppMessage(context, AppLocalizations.of(context).videoError);
    }
  }

  Future<void> _locate() async {
    setState(() => _locationMessage = null);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() => _locationMessage = AppLocalizations.of(context).gpsOff);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() => _locationMessage = AppLocalizations.of(context).locationDenied);
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 12)),
      );
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } catch (_) {
      setState(() => _locationMessage = AppLocalizations.of(context).locationFail);
    }
  }

  Future<void> _submit() async {
    if (_needsMedia && _photoPath == null && _videoPath == null && widget.mission.proofType != 'CONFIRMATION') {
      showAppMessage(context, AppLocalizations.of(context).needMedia);
      return;
    }
    if (_needsGps && _latitude == null) {
      showAppMessage(context, AppLocalizations.of(context).needLocation);
      return;
    }
    if (widget.mission.proofType == 'CONFIRMATION' && !_confirmed && _photoPath == null && _videoPath == null) {
      showAppMessage(context, AppLocalizations.of(context).needConfirm);
      return;
    }

    setState(() => _busy = true);
    try {
      String? photoUrl;
      String? videoUrl;
      if (_photoPath != null) photoUrl = await ref.read(apiProvider).uploadMedia(_photoPath!);
      if (_videoPath != null) videoUrl = await ref.read(apiProvider).uploadMedia(_videoPath!);
      final result = await ref.read(apiProvider).completeMission(widget.mission.assignmentId ?? widget.mission.id, {
        'photoUrl': ?photoUrl,
        'videoUrl': ?videoUrl,
        'latitude': ?_latitude,
        'longitude': ?_longitude,
        'confirmed': _confirmed || _photoPath != null || _videoPath != null,
      });
      ref.read(sessionProvider.notifier).setUser(result.user);
      if (!mounted) return;
      context.go('/result', extra: result);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.proofTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(widget.mission.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Text(l10n.proofHint, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 18),
          WhyNotButton(label: l10n.takePhoto, onPressed: () => _pickPhoto(ImageSource.camera)),
          const SizedBox(height: 12),
          WhyNotButton(label: l10n.gallery, secondary: true, onPressed: () => _pickPhoto(ImageSource.gallery)),
          const SizedBox(height: 12),
          WhyNotButton(label: l10n.recordVideo, secondary: true, onPressed: _pickVideo),
          if (_photoPath != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(l10n.photoReady)),
          if (_videoPath != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(l10n.videoReady)),
          const SizedBox(height: 16),
          if (_needsGps) ...[
            WhyNotButton(label: _latitude == null ? l10n.useMyLocation : l10n.locationSaved, secondary: _latitude != null, onPressed: _locate),
            if (_locationMessage != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_locationMessage!, style: const TextStyle(color: AppColors.danger))),
            const SizedBox(height: 16),
          ],
          if (widget.mission.proofType == 'CONFIRMATION')
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _confirmed,
              activeColor: AppColors.accent,
              checkColor: AppColors.background,
              title: Text(l10n.iDidThis),
              onChanged: (value) => setState(() => _confirmed = value ?? false),
            ),
          const SizedBox(height: 12),
          WhyNotButton(label: l10n.claimXp, icon: Icons.arrow_forward_rounded, loading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, required this.result});

  final CompletionResult result;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  int _rating = 0;
  bool _busy = false;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_rating == 0) {
      showAppMessage(context, l10n.needRating);
      return;
    }
    final completionId = widget.result.completionId;
    setState(() => _busy = true);
    try {
      if (completionId != null) {
        await ref.read(apiProvider).rateMission(completionId, _rating);
      }
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = widget.result;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Text(result.pendingReview ? l10n.pendingReviewTitle : l10n.questClear, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 1)),
              const SizedBox(height: 12),
              Text(result.title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.15)),
              const SizedBox(height: 18),
              Text(
                result.pendingReview ? l10n.pendingReviewBody : '+${formatInt(result.xpAwarded)} XP',
                style: TextStyle(fontSize: result.pendingReview ? 18 : 44, fontWeight: FontWeight.w700, color: AppColors.accent, height: 1.35),
              ),
              const SizedBox(height: 8),
              Text(l10n.level(result.user.level), style: const TextStyle(color: AppColors.muted)),
              if (result.unlocked.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(l10n.newWins, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final item in result.unlocked) Text(item.name, style: const TextStyle(fontSize: 18)),
              ],
              const SizedBox(height: 32),
              if (result.pendingReview)
                WhyNotButton(label: l10n.navHome, onPressed: () => context.go('/home'))
              else ...[
              Text(l10n.rateMission, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(l10n.rateHint, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var star = 1; star <= 5; star++)
                    IconButton(
                      onPressed: () => setState(() => _rating = star),
                      icon: Icon(
                        star <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: AppColors.accent,
                        size: 36,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              WhyNotButton(label: l10n.rateContinue, icon: Icons.arrow_forward_rounded, loading: _busy, onPressed: _submit),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SkipScreen extends ConsumerStatefulWidget {
  const SkipScreen({super.key, required this.mission});

  final MissionModel mission;

  @override
  ConsumerState<SkipScreen> createState() => _SkipScreenState();
}

class _SkipScreenState extends ConsumerState<SkipScreen> {
  AppConfigModel? _config;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final config = await ref.read(apiProvider).config();
      if (mounted) setState(() { _config = config; _loading = false; });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _confirm() async {
    final assignmentId = widget.mission.assignmentId;
    if (assignmentId == null) return;
    setState(() => _busy = true);
    try {
      final api = ref.read(apiProvider);
      final payment = await api.createPayment('SKIP', assignmentId: assignmentId);
      await api.confirmPayment(payment.id);
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = _config;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.skipTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? ErrorPanel(message: _error!, onRetry: _load)
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.missionLabel(widget.mission.code), style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 12),
                      Text(l10n.skipBody, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.05)),
                      const SizedBox(height: 16),
                      Text(config!.skipPrice.label, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.accent)),
                      const SizedBox(height: 12),
                      Text(
                        config.paymentProvider == 'mock' ? l10n.skipMock : l10n.skipUnavailable,
                        style: const TextStyle(color: AppColors.muted, height: 1.4),
                      ),
                      const Spacer(),
                      WhyNotButton(label: l10n.confirmSkip(config.skipPrice.label), loading: _busy, onPressed: _confirm),
                    ],
                  ),
                ),
    );
  }
}

class CreateMissionScreen extends ConsumerStatefulWidget {
  const CreateMissionScreen({super.key, this.mentor = false});

  final bool mentor;

  @override
  ConsumerState<CreateMissionScreen> createState() => _CreateMissionScreenState();
}

class _CreateMissionScreenState extends ConsumerState<CreateMissionScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _rules = TextEditingController();
  final _xp = TextEditingController();
  List<CategoryModel> _categories = [];
  String? _category;
  String _difficulty = 'EASY';
  String _proof = 'PHOTO';
  double _minutes = 30;
  bool _loading = true;
  bool _saving = false;
  bool _enabled = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _rules.dispose();
    _xp.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiProvider);
      final categories = await api.categories();
      final config = await api.config();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _category = categories.isEmpty ? null : categories.first.slug;
        _enabled = config.userMissionCreationEnabled || widget.mentor;
        _difficulty = 'MENTOR';
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      final xp = int.tryParse(_xp.text.trim());
      final mission = await ref.read(apiProvider).createMission({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'categorySlug': _category,
        'difficulty': _difficulty,
        'estimatedMinutes': _minutes.round(),
        'proofType': _proof,
        'xpReward': ?xp,
        'rules': ?(_rules.text.trim().isEmpty ? null : _rules.text.trim()),
      }, mentor: true);
      final user = await ref.read(apiProvider).me();
      ref.read(sessionProvider.notifier).setUser(user);
      if (!mounted) return;
      showAppMessage(context, AppLocalizations.of(context).missionCreated(mission.label));
      _title.clear();
      _description.clear();
      _rules.clear();
      _xp.clear();
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mentorUser = widget.mentor || (ref.watch(sessionProvider).user?.mentor.active ?? false);
    if (!mentorUser) return const _MentorGate();
    final difficulties = const ['EASY', 'MEDIUM', 'HARD', 'MENTOR'];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mentorChallenge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : _error != null
                ? ErrorPanel(message: _error!, onRetry: _load)
                : !_enabled
                    ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.createDisabled, textAlign: TextAlign.center)))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                        children: [
                          Text(l10n.mentorChallenge, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(l10n.createHint, style: const TextStyle(color: AppColors.muted)),
                          const SizedBox(height: 20),
                          TextField(controller: _title, decoration: InputDecoration(labelText: l10n.fieldTitle)),
                          const SizedBox(height: 12),
                          TextField(controller: _description, minLines: 3, maxLines: 5, decoration: InputDecoration(labelText: l10n.fieldDescription)),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: InputDecoration(labelText: l10n.fieldCategory),
                            items: [for (final category in _categories) DropdownMenuItem(value: category.slug, child: Text(l10n.categoryLabel(category.slug, category.name)))],
                            onChanged: (value) => setState(() => _category = value),
                          ),
                          const SizedBox(height: 16),
                          Text(l10n.fieldDifficulty, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final item in difficulties)
                                ChoiceChip(
                                  label: Text(l10n.difficultyLabel(item)),
                                  selected: _difficulty == item,
                                  selectedColor: AppColors.accent,
                                  labelStyle: TextStyle(color: _difficulty == item ? AppColors.background : AppColors.white, fontWeight: FontWeight.w700),
                                  onSelected: (_) => setState(() => _difficulty = item),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(l10n.fieldTime(_minutes.round()), style: const TextStyle(fontWeight: FontWeight.w700)),
                          Slider(
                            value: _minutes,
                            min: 10,
                            max: 180,
                            divisions: 17,
                            activeColor: AppColors.accent,
                            onChanged: (value) => setState(() => _minutes = value),
                          ),
                          Text(l10n.fieldProof, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final item in const ['PHOTO', 'GPS', 'CONFIRMATION', 'PHOTO_GPS', 'VIDEO'])
                                ChoiceChip(
                                  label: Text(l10n.proofLabel(item)),
                                  selected: _proof == item,
                                  selectedColor: AppColors.accent,
                                  labelStyle: TextStyle(color: _proof == item ? AppColors.background : AppColors.white, fontWeight: FontWeight.w700),
                                  onSelected: (_) => setState(() => _proof = item),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(controller: _xp, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.fieldXpOptional)),
                          const SizedBox(height: 12),
                          TextField(controller: _rules, decoration: InputDecoration(labelText: l10n.fieldRulesOptional)),
                          const SizedBox(height: 20),
                          WhyNotButton(label: l10n.publish, loading: _saving, onPressed: _submit),
                        ],
                      ),
      ),
    );
  }
}

class _MentorGate extends ConsumerStatefulWidget {
  const _MentorGate();

  @override
  ConsumerState<_MentorGate> createState() => _MentorGateState();
}

class _MentorGateState extends ConsumerState<_MentorGate> {
  List<PublicUser> _mentors = [];
  String _price = '';
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiProvider);
      final mentors = await api.activeMentors();
      final config = await api.config();
      if (!mounted) return;
      setState(() {
        _mentors = mentors;
        _price = config.mentorPremiumPrice.label;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _buy() async {
    setState(() => _busy = true);
    try {
      final api = ref.read(apiProvider);
      final payment = await api.createPayment('MENTOR_PREMIUM');
      await api.confirmPayment(payment.id);
      final user = await api.me();
      ref.read(sessionProvider.notifier).setUser(user);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? ErrorPanel(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  children: [
                    Text(l10n.mentorOnlyCreates, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.1)),
                    const SizedBox(height: 22),
                    Text(l10n.mentorListTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    if (_mentors.isEmpty)
                      Text(l10n.mentorListEmpty, style: const TextStyle(color: AppColors.muted))
                    else
                      for (final person in _mentors)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.surfaceHigh,
                                  child: Text(person.firstName.isEmpty ? 'M' : person.firstName[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(person.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      Text('@${person.username}', style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                                Text(l10n.level(person.level), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: FilledButton(
                        onPressed: _busy ? null : _buy,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.background,
                          disabledBackgroundColor: AppColors.accent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                        ),
                        child: _busy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.background),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(l10n.becomeMentorNow, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                  if (_price.isNotEmpty)
                                    Text(l10n.becomeMentorPrice(_price), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
