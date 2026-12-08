import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/seed_data.dart';
import '../models/consultant.dart';
import '../models/consultant_post.dart';
import '../services/advisory_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/consultant_auth_dialog.dart';
import '../widgets/contact_sheet.dart';
import '../widgets/create_post_dialog.dart';

class ConsultantsHubScreen extends StatefulWidget {
  const ConsultantsHubScreen({
    super.key,
    required this.repository,
  });

  final AdvisoryRepository repository;

  @override
  State<ConsultantsHubScreen> createState() => _ConsultantsHubScreenState();
}

class _ConsultantsHubScreenState extends State<ConsultantsHubScreen> {
  String _selectedCity = 'All Cities';
  PostCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final activeConsultant = repo.activeConsultant;

    final filteredPosts = repo.posts.where((p) {
      final cityOk = _selectedCity == 'All Cities' ||
          p.city.toLowerCase() == _selectedCity.toLowerCase();
      final catOk =
          _selectedCategory == null || p.category == _selectedCategory;
      return cityOk && catOk;
    }).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            _HubHeaderCard(
              activeConsultant: activeConsultant,
              totalConsultants: repo.consultants.length,
              totalPosts: repo.posts.length,
              totalClients: repo.totalClientsServed,
              onSignInTap: () => showConsultantAuthDialog(
                context: context,
                repository: repo,
              ),
              onCreatePostTap: () => showCreatePostDialog(
                context: context,
                repository: repo,
              ),
              onSignOutTap: repo.signOut,
            ),
            const SizedBox(height: 18),
            const Text(
              'City-Wise Network Overview',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: repo.consultants.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final c = repo.consultants[index];
                  final selected = _selectedCity == c.city;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() {
                      _selectedCity = selected ? 'All Cities' : c.city;
                    }),
                    child: Container(
                      width: 180,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.navyPrimary : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppTheme.navyPrimary
                              : AppTheme.borderSubtle,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.location_city_rounded,
                                size: 15,
                                color: selected
                                    ? const Color(0xFF7BE3C4)
                                    : AppTheme.emeraldAccent,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  c.city,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: selected
                                        ? Colors.white
                                        : AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              if (c.isCeo)
                                Icon(
                                  Icons.workspace_premium,
                                  size: 16,
                                  color: selected
                                      ? AppTheme.goldAccent
                                      : const Color(0xFF8A6315),
                                ),
                            ],
                          ),
                          Text(
                            c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: selected
                                  ? const Color(0xFFDCE7F3)
                                  : AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            '${c.totalClients} Clients Served',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? const Color(0xFF7BE3C4)
                                  : AppTheme.navyPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...SeedData.pakistaniCities.map((city) {
                    final selected = city == _selectedCity;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(city),
                        selected: selected,
                        selectedColor: AppTheme.navyPrimary,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppTheme.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _selectedCity = city),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All Updates'),
                      selected: _selectedCategory == null,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                  ),
                  ...PostCategory.values.map((cat) {
                    final selected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat.label),
                        selected: selected,
                        onSelected: (_) => setState(
                          () => _selectedCategory = selected ? null : cat,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (filteredPosts.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      const Icon(Icons.article_outlined,
                          size: 42, color: AppTheme.textSecondary),
                      const SizedBox(height: 8),
                      const Text(
                        'No posts yet for this city/category filter.',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() {
                          _selectedCity = 'All Cities';
                          _selectedCategory = null;
                        }),
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filteredPosts.map(
                (post) {
                  Consultant? author;
                  for (final c in repo.consultants) {
                    if (c.id == post.consultantId) {
                      author = c;
                      break;
                    }
                  }
                  return _PostCard(
                    post: post,
                    liked: repo.isPostLiked(post.id),
                    onLike: () => repo.toggleLike(post.id),
                    onContactAuthor: author == null
                        ? null
                        : () => showConsultantContactSheet(
                              context: context,
                              consultant: author!,
                              repository: repo,
                              prefilledTopic: 'Re: ${post.title}',
                            ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _HubHeaderCard extends StatelessWidget {
  const _HubHeaderCard({
    required this.activeConsultant,
    required this.totalConsultants,
    required this.totalPosts,
    required this.totalClients,
    required this.onSignInTap,
    required this.onCreatePostTap,
    required this.onSignOutTap,
  });

  final Consultant? activeConsultant;
  final int totalConsultants;
  final int totalPosts;
  final int totalClients;
  final VoidCallback onSignInTap;
  final VoidCallback onCreatePostTap;
  final VoidCallback onSignOutTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.navyPrimary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.hub_rounded,
                      color: AppTheme.navyPrimary, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Consultants Hub & Activity Feed',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$totalConsultants consultants united • $totalPosts updates • $totalClients total clients served',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            if (activeConsultant == null)
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Are you an Accord consultant? Sign in or join with your city to post updates & client milestones.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: onSignInTap,
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text('Consultant Login'),
                  ),
                ],
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        backgroundColor: activeConsultant!.isCeo
                            ? AppTheme.goldAccent
                            : AppTheme.navyPrimary,
                        child: Text(
                          activeConsultant!.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Signed in: ${activeConsultant!.name}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '${activeConsultant!.city} • ${activeConsultant!.totalClients} total clients',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: onCreatePostTap,
                        icon: const Icon(Icons.add_comment_rounded, size: 18),
                        label: const Text('Post Update / Clients'),
                      ),
                      OutlinedButton(
                        onPressed: onSignInTap,
                        child: const Text('Switch'),
                      ),
                      TextButton(
                        onPressed: onSignOutTap,
                        child: const Text('Sign Out'),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.liked,
    required this.onLike,
    this.onContactAuthor,
  });

  final ConsultantPost post;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback? onContactAuthor;

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes.clamp(1, 59)}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM yyyy').format(dt);
  }

  Color _categoryColor(PostCategory cat) {
    switch (cat) {
      case PostCategory.clientMilestone:
        return AppTheme.emeraldAccent;
      case PostCategory.newUpdate:
        return AppTheme.navyPrimary;
      case PostCategory.taxAlert:
        return const Color(0xFFB45309);
      case PostCategory.advisoryTip:
        return const Color(0xFF4F46E5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _categoryColor(post.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor:
                      post.isCeo ? AppTheme.goldAccent : AppTheme.navyPrimary,
                  child: Text(
                    post.consultantName.isNotEmpty
                        ? post.consultantName
                            .trim()
                            .split(RegExp(r'\s+'))
                            .take(2)
                            .map((w) => w[0].toUpperCase())
                            .join()
                        : 'AA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            post.consultantName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          if (post.isCeo)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.goldAccent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'CEO',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF8A6315),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${post.consultantRole} • ${post.city} • ${_formatTime(post.createdAt)}',
                        style: const TextStyle(
                          fontSize: 12.2,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    post.category.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: catColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              post.title,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              post.content,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.48,
              ),
            ),
            if (post.newClientsCount > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppTheme.emeraldAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.groups_rounded,
                        size: 17, color: AppTheme.emeraldAccent),
                    const SizedBox(width: 6),
                    Text(
                      '+${post.newClientsCount} Clients Served in this Update',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.emeraldAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 22),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onLike,
                  icon: Icon(
                    liked ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
                    size: 18,
                    color: liked ? AppTheme.navyPrimary : AppTheme.textSecondary,
                  ),
                  label: Text(
                    '${post.likesCount} Helpful',
                    style: TextStyle(
                      color:
                          liked ? AppTheme.navyPrimary : AppTheme.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                if (onContactAuthor != null)
                  OutlinedButton.icon(
                    onPressed: onContactAuthor,
                    icon: const Icon(Icons.chat_outlined, size: 17),
                    label: const Text('Contact Consultant'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
