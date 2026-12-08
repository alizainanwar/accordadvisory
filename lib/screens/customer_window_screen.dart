import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/consultant.dart';
import '../services/advisory_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_sheet.dart';

class CustomerWindowScreen extends StatefulWidget {
  const CustomerWindowScreen({
    super.key,
    required this.repository,
    required this.onOpenCalculator,
    required this.onOpenHub,
  });

  final AdvisoryRepository repository;
  final VoidCallback onOpenCalculator;
  final VoidCallback onOpenHub;

  @override
  State<CustomerWindowScreen> createState() => _CustomerWindowScreenState();
}

class _CustomerWindowScreenState extends State<CustomerWindowScreen> {
  String _selectedCity = 'All Cities';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final ceo = repo.ceo;
    final members = repo.teamMembers.where((c) {
      final cityOk = _selectedCity == 'All Cities' ||
          c.city.toLowerCase() == _selectedCity.toLowerCase();
      final q = _searchQuery.trim().toLowerCase();
      final queryOk = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q) ||
          c.role.toLowerCase().contains(q) ||
          c.specialties.any((s) => s.toLowerCase().contains(q));
      return cityOk && queryOk;
    }).toList();

    final recentPosts = repo.posts.take(2).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            _HeroBanner(
              citiesCount: repo.activeCitiesCount,
              consultantsCount: repo.consultants.length,
              totalClients: repo.totalClientsServed,
              onOpenCalculator: widget.onOpenCalculator,
              onContactCeo: ceo == null
                  ? null
                  : () => showConsultantContactSheet(
                        context: context,
                        consultant: ceo,
                        repository: repo,
                      ),
            ),
            const SizedBox(height: 24),
            if (ceo != null) ...[
              const _SectionHeader(
                title: 'Executive Leadership',
                subtitle:
                    'Direct access to the CEO & Principal Tax Advisor of Accord Advisory Group',
              ),
              const SizedBox(height: 12),
              _CeoSpotlightCard(
                ceo: ceo,
                onContact: () => showConsultantContactSheet(
                  context: context,
                  consultant: ceo,
                  repository: repo,
                ),
              ),
              const SizedBox(height: 28),
            ],
            _SectionHeader(
              title: 'City-Wise Tax Consultants',
              subtitle:
                  'Choose a consultant from your city and contact them directly for tax filing, NTN, or business advisory.',
              trailing: TextButton.icon(
                onPressed: widget.onOpenHub,
                icon: const Icon(Icons.dynamic_feed_rounded, size: 18),
                label: const Text('See Activity Feed'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText:
                    'Search consultant by name, city, or specialty (e.g. PSEB, Sales Tax, Lahore)...',
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SeedData.pakistaniCities.map((city) {
                  final selected = city == _selectedCity;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(city),
                      selected: selected,
                      selectedColor: AppTheme.navyPrimary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.normal,
                      ),
                      onSelected: (_) => setState(() => _selectedCity = city),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (members.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.person_search,
                          size: 40, color: AppTheme.textSecondary),
                      const SizedBox(height: 8),
                      const Text(
                        'No consultants match that city/search filter.',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => setState(() {
                          _selectedCity = 'All Cities';
                          _searchQuery = '';
                        }),
                        child: const Text('Show All Consultants'),
                      ),
                    ],
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final crossAxisCount = width >= 920
                      ? 3
                      : width >= 600
                          ? 2
                          : 1;
                  const spacing = 14.0;
                  final itemWidth =
                      (width - (crossAxisCount - 1) * spacing) / crossAxisCount;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: members
                        .map(
                          (c) => SizedBox(
                            width: itemWidth,
                            child: _ConsultantDirectoryCard(
                              consultant: c,
                              onContact: () => showConsultantContactSheet(
                                context: context,
                                consultant: c,
                                repository: repo,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            if (recentPosts.isNotEmpty) ...[
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Recent Firm Highlights',
                subtitle:
                    'Latest client milestones & tax updates posted by our consultants across Pakistan',
                trailing: TextButton(
                  onPressed: widget.onOpenHub,
                  child: const Text('View All Posts →'),
                ),
              ),
              const SizedBox(height: 12),
              ...recentPosts.map(
                (post) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: post.isCeo
                          ? AppTheme.goldAccent
                          : AppTheme.navyPrimary,
                      child: const Icon(Icons.verified, color: Colors.white),
                    ),
                    title: Text(
                      post.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${post.consultantName} (${post.city}) • +${post.newClientsCount} clients served',
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: widget.onOpenHub,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.citiesCount,
    required this.consultantsCount,
    required this.totalClients,
    required this.onOpenCalculator,
    required this.onContactCeo,
  });

  final int citiesCount;
  final int consultantsCount;
  final int totalClients;
  final VoidCallback onOpenCalculator;
  final VoidCallback? onContactCeo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.navyDark, AppTheme.navyPrimary, Color(0xFF163D69)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navyPrimary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'ACCORD ADVISORY GROUP • PAKISTAN TAX NETWORK',
              style: TextStyle(
                color: Color(0xFFF3D283),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Trusted Tax & Corporate Advisors Across Pakistan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Connect directly with our CEO and city-wise certified tax consultants, track real client outcomes, or calculate your FBR income tax in seconds.',
            style: TextStyle(
              color: Color(0xFFD6E2F0),
              fontSize: 14.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onOpenCalculator,
                icon: const Icon(Icons.calculate_rounded),
                label: const Text('Open FBR Tax Calculator'),
              ),
              if (onContactCeo != null)
                OutlinedButton.icon(
                  onPressed: onContactCeo,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: const Text('Contact CEO Directly'),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _HeroStatChip(
                icon: Icons.location_city_rounded,
                value: '$citiesCount+',
                label: 'Cities Connected',
              ),
              _HeroStatChip(
                icon: Icons.groups_rounded,
                value: '$consultantsCount',
                label: 'Active Consultants',
              ),
              _HeroStatChip(
                icon: Icons.verified_rounded,
                value: '$totalClients+',
                label: 'Clients Served',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF7BE3C4), size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFC5D5E8),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _CeoSpotlightCard extends StatelessWidget {
  const _CeoSpotlightCard({
    required this.ceo,
    required this.onContact,
  });

  final Consultant ceo;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.goldAccent.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.goldAccent.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 680;
          final profileHeader = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppTheme.goldAccent,
                child: Text(
                  ceo.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          ceo.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.goldAccent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.workspace_premium,
                                  size: 14, color: Color(0xFF8A6315)),
                              SizedBox(width: 4),
                              Text(
                                'CEO • FOUNDER',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF8A6315),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${ceo.role} • ${ceo.city} HQ',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.navyPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ceo.bio,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: ceo.specialties
                          .map(
                            (s) => Chip(
                              label: Text(s),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: AppTheme.surfaceBg,
                              side: BorderSide.none,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actionBlock = Column(
            crossAxisAlignment:
                isWide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MiniMetric(
                        label: 'Clients', value: '${ceo.totalClients}+'),
                    const SizedBox(width: 18),
                    _MiniMetric(
                        label: 'Experience', value: '${ceo.experienceYears} yrs'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onContact,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: const Text('Contact CEO'),
              ),
            ],
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: profileHeader),
                const SizedBox(width: 20),
                actionBlock,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              profileHeader,
              const SizedBox(height: 16),
              actionBlock,
            ],
          );
        },
      ),
    );
  }
}

class _ConsultantDirectoryCard extends StatelessWidget {
  const _ConsultantDirectoryCard({
    required this.consultant,
    required this.onContact,
  });

  final Consultant consultant;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AppTheme.navyPrimary,
                  child: Text(
                    consultant.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consultant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 14, color: AppTheme.emeraldAccent),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              consultant.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                                color: AppTheme.emeraldAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.emeraldAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${consultant.totalClients} Clients',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.emeraldAccent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              consultant.role,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppTheme.navyPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              consultant.bio,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.8,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: consultant.specialties
                  .take(3)
                  .map(
                    (s) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        s,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onContact,
                icon: const Icon(Icons.phone_in_talk_outlined, size: 17),
                label: Text('Contact ${consultant.name.split(' ').first}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppTheme.navyPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
