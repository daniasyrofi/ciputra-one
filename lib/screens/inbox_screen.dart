import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../theme.dart';

enum _CommunityFilter { all, neighborhood, play, activity }

class _CommunityPost {
  const _CommunityPost({
    required this.id,
    required this.author,
    required this.initials,
    required this.time,
    required this.eyebrow,
    required this.title,
    required this.detail,
    required this.location,
    required this.dateLabel,
    required this.filter,
    required this.comments,
    this.accent = const Color(0xFFECE5D8),
  });

  final String id;
  final String author;
  final String initials;
  final String time;
  final String eyebrow;
  final String title;
  final String detail;
  final String location;
  final String dateLabel;
  final _CommunityFilter filter;
  final List<(String, String)> comments;
  final Color accent;
}

const _posts = [
  _CommunityPost(
    id: 'badminton',
    author: 'Raka · Blok AD/18',
    initials: 'RA',
    time: '18 min',
    eyebrow: 'NEIGHBOR INVITE',
    title: 'Badminton malam ini, ada yang mau ikut?',
    detail: 'Masih kurang dua orang. Santai saja, semua level boleh gabung.',
    location: 'Eco Club · Court 2',
    dateLabel: 'TODAY\n19:00',
    filter: _CommunityFilter.play,
    comments: [
      ('Maya', 'Aku ikut! Bawa raket cadangan juga ya.'),
      ('Dion', 'Count me in. Sampai ketemu di court!'),
    ],
  ),
  _CommunityPost(
    id: 'yoga',
    author: 'Sari · Blok AC/07',
    initials: 'SA',
    time: '1h',
    eyebrow: 'SHARED ACTIVITY',
    title: 'Morning yoga bareng sebelum mulai hari?',
    detail: 'Bawa mat sendiri dan air minum. Semua level boleh ikut.',
    location: 'Eco Club Lawn',
    dateLabel: 'SAT\n07:00',
    filter: _CommunityFilter.activity,
    comments: [('Umi', 'Wah cocok, aku join ya!')],
    accent: Color(0xFFDDECE5),
  ),
  _CommunityPost(
    id: 'rt-meeting',
    author: 'Pengurus RT 05',
    initials: 'RT',
    time: '3h',
    eyebrow: 'RT UPDATE',
    title: 'Ngobrol lingkungan & agenda Agustusan',
    detail: 'Yuk susun kegiatan warga dan jadwal kerja bakti bersama.',
    location: 'Amphitheater Park',
    dateLabel: 'SUN\n16:00',
    filter: _CommunityFilter.neighborhood,
    comments: [('Bowo', 'Saya bisa bantu bagian perlengkapan.')],
    accent: Color(0xFFE3E8F1),
  ),
];

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  _CommunityFilter _filter = _CommunityFilter.all;
  final Set<String> _joined = {};
  final Set<String> _expanded = {'badminton'};

  List<_CommunityPost> get _visiblePosts => _filter == _CommunityFilter.all
      ? _posts
      : _posts.where((post) => post.filter == _filter).toList();

  @override
  Widget build(BuildContext context) {
    final gutter = MediaQuery.sizeOf(context).width >= 600 ? 32.0 : 20.0;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 18),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Community', style: AppText.largeTitle),
                        Text(
                          'Citra Sentul Raya · RT 05',
                          style: AppText.footnote.copyWith(
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showShareSheet(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      shape: const StadiumBorder(),
                    ),
                    icon: const HeroIcon(
                      HeroIcons.plus,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text('Share'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: gutter),
                children: [
                  _FilterChip(
                    label: 'All',
                    active: _filter == _CommunityFilter.all,
                    onTap: () => setState(() => _filter = _CommunityFilter.all),
                  ),
                  _FilterChip(
                    label: 'RT & Neighbors',
                    active: _filter == _CommunityFilter.neighborhood,
                    onTap: () =>
                        setState(() => _filter = _CommunityFilter.neighborhood),
                  ),
                  _FilterChip(
                    label: 'Play together',
                    active: _filter == _CommunityFilter.play,
                    onTap: () =>
                        setState(() => _filter = _CommunityFilter.play),
                  ),
                  _FilterChip(
                    label: 'Activities',
                    active: _filter == _CommunityFilter.activity,
                    onTap: () =>
                        setState(() => _filter = _CommunityFilter.activity),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              18,
              gutter,
              widget.bottomPadding + 28,
            ),
            sliver: SliverList.separated(
              itemCount: _visiblePosts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final post = _visiblePosts[index];
                return _CommunityCard(
                  post: post,
                  joined: _joined.contains(post.id),
                  expanded: _expanded.contains(post.id),
                  onJoin: () => setState(() {
                    _joined.contains(post.id)
                        ? _joined.remove(post.id)
                        : _joined.add(post.id);
                  }),
                  onReplies: () => setState(() {
                    _expanded.contains(post.id)
                        ? _expanded.remove(post.id)
                        : _expanded.add(post.id);
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.teal,
        backgroundColor: AppColors.surface,
        side: BorderSide(color: active ? AppColors.teal : AppColors.line),
        labelStyle: AppText.footnoteEm.copyWith(
          color: active ? Colors.white : AppColors.secondary,
        ),
      ),
    );
  }
}

class _CommunityCard extends StatelessWidget {
  const _CommunityCard({
    required this.post,
    required this.joined,
    required this.expanded,
    required this.onJoin,
    required this.onReplies,
  });

  final _CommunityPost post;
  final bool joined;
  final bool expanded;
  final VoidCallback onJoin;
  final VoidCallback onReplies;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadow.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: post.accent,
                child: Text(post.initials, style: AppText.caption1Em),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.author, style: AppText.footnoteEm),
                    Text(
                      post.time,
                      style: AppText.caption1.copyWith(color: AppColors.gray),
                    ),
                  ],
                ),
              ),
              Text(
                post.eyebrow,
                style: AppText.label.copyWith(color: AppColors.teal),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: post.accent,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.title, style: AppText.headline),
                      const SizedBox(height: 5),
                      Text(post.detail, style: AppText.footnote),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const HeroIcon(HeroIcons.mapPin, size: 15),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              post.location,
                              style: AppText.caption1Em,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    post.dateLabel,
                    textAlign: TextAlign.center,
                    style: AppText.caption2Em,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              TextButton.icon(
                onPressed: onReplies,
                icon: const HeroIcon(HeroIcons.chatBubbleOvalLeft, size: 17),
                label: Text('${post.comments.length} replies'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: onJoin,
                style: FilledButton.styleFrom(
                  backgroundColor: joined
                      ? AppColors.greenSoft
                      : AppColors.cardInk,
                  foregroundColor: joined ? AppColors.green : Colors.white,
                  shape: const StadiumBorder(),
                ),
                icon: HeroIcon(
                  joined ? HeroIcons.check : HeroIcons.userPlus,
                  size: 16,
                ),
                label: Text(joined ? 'Joined' : 'Join'),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: expanded
                ? Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (name, message) in post.comments)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text.rich(
                              TextSpan(
                                style: AppText.footnote,
                                children: [
                                  TextSpan(
                                    text: '$name  ',
                                    style: AppText.footnoteEm,
                                  ),
                                  TextSpan(text: message),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

void _showShareSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share with neighbors', style: AppText.title2Em),
          const SizedBox(height: 6),
          Text(
            'Post an activity, ask for help, or invite neighbors to play.',
            style: AppText.footnote.copyWith(color: AppColors.gray),
          ),
          const SizedBox(height: 16),
          TextField(
            minLines: 3,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'What do you want to do together?',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                shape: const StadiumBorder(),
              ),
              child: const Text('Post'),
            ),
          ),
        ],
      ),
    ),
  );
}
