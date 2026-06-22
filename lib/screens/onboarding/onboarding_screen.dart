import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/enums.dart';
import '../../providers/location_provider.dart';
import '../../providers/profile_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _step = 0;

  UserRole _role = UserRole.player;
  AgeGroup _ageGroup = AgeGroup.adult;
  SkillLevel _skillLevel = SkillLevel.beginner;
  bool _requestingLocation = false;

  static const _totalSteps = 4;

  void _next() {
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
      _pageController.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.ease);
    }
  }

  Future<void> _finish({required bool grantLocation}) async {
    setState(() => _requestingLocation = grantLocation);
    bool granted = false;
    if (grantLocation) {
      granted = await ref.read(locationProvider.notifier).requestAndFetch();
    }
    ref.read(profileProvider.notifier).update((p) => p.copyWith(
          role: _role,
          ageGroup: _ageGroup,
          skillLevel: _skillLevel,
          locationGranted: granted,
        ));
    ref.read(profileProvider.notifier).completeOnboarding();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: LinearProgressIndicator(value: (_step + 1) / _totalSteps),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _RoleStep(
                    selected: _role,
                    onSelect: (r) {
                      setState(() => _role = r);
                      _next();
                    },
                  ),
                  _AgeStep(
                    selected: _ageGroup,
                    onSelect: (a) {
                      setState(() => _ageGroup = a);
                      _next();
                    },
                  ),
                  _SkillStep(
                    selected: _skillLevel,
                    onSelect: (s) {
                      setState(() => _skillLevel = s);
                      _next();
                    },
                  ),
                  _LocationStep(
                    requesting: _requestingLocation,
                    onAllow: () => _finish(grantLocation: true),
                    onSkip: () => _finish(grantLocation: false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _StepScaffold({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _RoleStep extends StatelessWidget {
  final UserRole selected;
  final ValueChanged<UserRole> onSelect;
  const _RoleStep({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: 'Welcome to FindMySoccer',
      subtitle: 'Tell us who you are',
      child: ListView(
        children: UserRole.values
            .map((r) => Card(
                  child: ListTile(
                    title: Text(r.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onSelect(r),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _AgeStep extends StatelessWidget {
  final AgeGroup selected;
  final ValueChanged<AgeGroup> onSelect;
  const _AgeStep({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: 'What age group?',
      subtitle: 'We will tailor opportunities to this age range',
      child: GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 2.4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: AgeGroup.values
            .map((a) => Card(
                  child: InkWell(
                    onTap: () => onSelect(a),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(a.label, style: Theme.of(context).textTheme.titleMedium),
                          Text(a.range, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _SkillStep extends StatelessWidget {
  final SkillLevel selected;
  final ValueChanged<SkillLevel> onSelect;
  const _SkillStep({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: 'What is your skill level?',
      subtitle: 'This helps us match the right competition level',
      child: ListView(
        children: SkillLevel.values
            .map((s) => Card(
                  child: ListTile(
                    title: Text(s.label),
                    subtitle: Text(s.description),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onSelect(s),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _LocationStep extends StatelessWidget {
  final bool requesting;
  final VoidCallback onAllow;
  final VoidCallback onSkip;
  const _LocationStep({required this.requesting, required this.onAllow, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: 'Enable location',
      subtitle: 'Find leagues and tournaments near you',
      child: Column(
        children: [
          const Spacer(),
          const Icon(Icons.location_on, size: 96, color: Colors.green),
          const SizedBox(height: 24),
          const Text(
            'FindMySoccer uses your location to show nearby soccer opportunities. '
            'You can change this later in settings.',
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: requesting ? null : onAllow,
              child: requesting
                  ? const SizedBox(
                      height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Allow location access'),
            ),
          ),
          TextButton(onPressed: requesting ? null : onSkip, child: const Text('Skip for now')),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
