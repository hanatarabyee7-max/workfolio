import 'package:flutter/material.dart';

import '../widgets/common.dart';
import '../data/account_store.dart';
import '../data/preview_social_store.dart';
import 'payments_screen.dart';
import 'opportunity_form.dart';

class HiringPage extends StatefulWidget {
  const HiringPage({super.key, required this.onChoose, this.onWorkspace});

  final ValueChanged<String> onChoose;
  final VoidCallback? onWorkspace;

  @override
  State<HiringPage> createState() => _HiringPageState();
}

class _HiringPageState extends State<HiringPage> {
  String selectedSpecialty = 'All';

  final List<String> specialties = [
    'All',
    'Graphic design',
    'UI / UX design',
    'Illustration',
    'Motion design',
    'Photography',
    'Writing',
  ];

  final List<(String, String, String, String)> freelancers = const [
    ('Mariam Hassan', 'UI/UX Designer', '4.9', 'MK'),
    ('Youssef Khaled', 'Illustrator', '5.0', 'YK'),
    ('Layla Nabil', 'Motion Designer', '4.8', 'LN'),
    ('Omar Samir', 'Brand Designer', '5.0', 'OS'),
  ];

  List<(String, String, String, String)> get filteredFreelancers {
    final available = freelancers.where(
      (person) => !PreviewSocialStore.instance.isBlocked(person.$1),
    );
    if (selectedSpecialty == 'All') return available.toList();

    return available.where((person) {
      final role = person.$2.toLowerCase();

      switch (selectedSpecialty) {
        case 'Graphic design':
          return role.contains('brand') || role.contains('graphic');
        case 'UI / UX design':
          return role.contains('ui') || role.contains('ux');
        case 'Illustration':
          return role.contains('illustrator');
        case 'Motion design':
          return role.contains('motion');
        case 'Photography':
          return role.contains('photograph');
        case 'Writing':
          return role.contains('writing') || role.contains('writer');
        default:
          return true;
      }
    }).toList();
  }

  void selectSpecialty(String specialty) {
    setState(() {
      selectedSpecialty = selectedSpecialty == specialty && specialty != 'All'
          ? 'All'
          : specialty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (AccountStore.instance.accountType != 'Freelancer')
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: () => openPaymentCheckout(context, sponsoredQuote()),
                icon: const Icon(Icons.campaign_outlined),
                label: const AppText('Sponsored job advertisements'),
              ),
            ),
          if (widget.onWorkspace != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: widget.onWorkspace,
                icon: const Icon(Icons.work_outline),
                label: const AppText('Hiring & projects'),
              ),
            ),

          AppText(
            'Find the right creative',
            style: TextStyle(
              fontSize: 28,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontWeight: FontWeight.w800,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            'Bring your ideas to life with talented people ready to make them happen.',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 25),

          // Hero section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(22),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 430;

                final textContent = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'Make your next idea real.',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : Colors.white),
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      (AccountStore.instance.accountType == 'Hirer' ||
                              AccountStore.instance.companySubscriptionActive)
                          ? 'Post your project, explore creative specialists and find the perfect match.'
                          : 'Explore creative specialists and find the perfect match.',
                      style: const TextStyle(
                        color: Color(0xffd1ddf2),
                        height: 1.5,
                        fontSize: 13,
                      ),
                    ),
                  ],
                );

                const button = OpportunityPostingButton(
                  initialProject: true,
                  hero: true,
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      textContent,
                      if ((AccountStore.instance.accountType == 'Hirer' ||
                          AccountStore.instance.companySubscriptionActive)) ...[
                        const SizedBox(height: 19),
                        button,
                      ],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: textContent),
                    if ((AccountStore.instance.accountType == 'Hirer' ||
                        AccountStore.instance.companySubscriptionActive)) ...[
                      const SizedBox(width: 15),
                      button,
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 30),

          // Browse by specialty
          Row(
            children: [
              Expanded(
                child: AppText(
                  'Browse by specialty',
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
              ),
              AppText(
                'Choose a category',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),

          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              _SpecialtyChip(
                label: 'All',
                icon: Icons.grid_view_rounded,
                selected: selectedSpecialty == 'All',
                onTap: () => selectSpecialty('All'),
              ),
              _SpecialtyChip(
                label: 'Graphic design',
                icon: Icons.palette_outlined,
                selected: selectedSpecialty == 'Graphic design',
                onTap: () => selectSpecialty('Graphic design'),
              ),
              _SpecialtyChip(
                label: 'UI / UX design',
                icon: Icons.devices_outlined,
                selected: selectedSpecialty == 'UI / UX design',
                onTap: () => selectSpecialty('UI / UX design'),
              ),
              _SpecialtyChip(
                label: 'Illustration',
                icon: Icons.draw_outlined,
                selected: selectedSpecialty == 'Illustration',
                onTap: () => selectSpecialty('Illustration'),
              ),
              _SpecialtyChip(
                label: 'Motion design',
                icon: Icons.movie_outlined,
                selected: selectedSpecialty == 'Motion design',
                onTap: () => selectSpecialty('Motion design'),
              ),
              _SpecialtyChip(
                label: 'Photography',
                icon: Icons.camera_alt_outlined,
                selected: selectedSpecialty == 'Photography',
                onTap: () => selectSpecialty('Photography'),
              ),
              _SpecialtyChip(
                label: 'Writing',
                icon: Icons.edit_note_outlined,
                selected: selectedSpecialty == 'Writing',
                onTap: () => selectSpecialty('Writing'),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Recommended freelancers
          Row(
            children: [
              Expanded(
                child: AppText(
                  'Recommended freelancers',
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
              ),
              AppText(
                '${filteredFreelancers.length} found',
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black54),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          AppText(
            selectedSpecialty == 'All'
                ? 'Discover creatives you might want to work with.'
                : 'Showing freelancers in $selectedSpecialty.',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 15),

          if (filteredFreelancers.isEmpty)
            _EmptyFreelancers(
              specialty: selectedSpecialty,
              onReset: () => selectSpecialty('All'),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 850
                    ? 4
                    : width >= 560
                    ? 2
                    : 1;

                const spacing = 13.0;
                final cardWidth = (width - (spacing * (columns - 1))) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final person in filteredFreelancers)
                      SizedBox(
                        width: cardWidth,
                        child: FreelancerCard(
                          person: person,
                          onTap: () => widget.onChoose(person.$1),
                        ),
                      ),
                  ],
                );
              },
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Freelancer card
class FreelancerCard extends StatelessWidget {
  const FreelancerCard({super.key, required this.person, required this.onTap});

  final (String, String, String, String) person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initials: person.$4, size: 50),
              const Spacer(),
              const Icon(Icons.verified_rounded, size: 18, color: sky),
            ],
          ),
          const SizedBox(height: 15),
          AppText(
            person.$1,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontWeight: FontWeight.bold,
              fontSize: 15,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            person.$2,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? sky
                    : orange),
                size: 18,
              ),
              const SizedBox(width: 4),
              AppText(
                person.$3,
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? canvas
                      : ink),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 7),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              AppText(
                'Top rated',
                style: TextStyle(
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? orange
                      : Colors.black54),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : navy),
                side: const BorderSide(color: Color(0xffdce3ed)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const AppText(
                'View profile',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Specialty chips - Orange theme
class _SpecialtyChip extends StatelessWidget {
  const _SpecialtyChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? orange
          : (dark
                ? canvas.withValues(alpha: .12)
                : Colors.white.withValues(alpha: .48)),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? orange : const Color(0xffe5e8ee),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: dark ? sky : (selected ? navy : orange),
              ),
              const SizedBox(width: 7),
              AppText(
                label,
                style: TextStyle(
                  color: dark ? (selected ? canvas : sky) : navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Empty state
class _EmptyFreelancers extends StatelessWidget {
  const _EmptyFreelancers({required this.specialty, required this.onReset});

  final String specialty;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color:
            (Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xff202b3a)
                    : Colors.white)
                .withValues(alpha: .48),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffe8edf4)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.person_search_rounded,
            color: (Theme.of(context).brightness == Brightness.dark
                ? sky
                : navy),
            size: 38,
          ),
          const SizedBox(height: 12),
          AppText(
            'No freelancers found yet',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          AppText(
            'There are no recommended freelancers in $specialty right now.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: onReset,
            child: const AppText('Show all freelancers'),
          ),
        ],
      ),
    );
  }
}
