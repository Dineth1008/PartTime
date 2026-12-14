import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/job.dart';
import '../services/job_service.dart';
import '../services/saved_jobs_service.dart';
import '../services/social_activity_service.dart';
import 'job_details_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _service = JobService();
  final _savedService = SavedJobsService();
  final _socialService = SocialActivityService();
  final _searchController = TextEditingController();

  List<Job> _jobs = [];
  Set<String> _savedIds = {};
  Set<String> _likedIds = {};
  Set<String> _friendIds = {};
  List<Map<String, dynamic>> _notifications = [];
  Map<String, List<String>> _comments = {};
  int _tabIndex = 0;
  bool _loading = true;
  String? _error;
  String _search = '';
  String _district = 'All';
  String _category = 'All';
  int _minimumPayment = 0;
  String _dateFilter = 'All';

  static const districts = ['All', 'Colombo', 'Gampaha', 'Matara', 'Kandy', 'Galle', 'Kurunegala'];
  static const categories = ['All', 'Catering', 'Event Crew', 'Delivery', 'Promotion', 'Data Entry', 'Cleaning', 'Other'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait<dynamic>([
        _service.fetchJobs(),
        _savedService.load(),
        _socialService.load(),
      ]);
      if (!mounted) return;
      setState(() {
        _jobs = results[0] as List<Job>;
        _savedIds = results[1] as Set<String>;
        final social = results[2] as Map<String, dynamic>;
        _likedIds = social['liked'] as Set<String>;
        _friendIds = social['friends'] as Set<String>;
        _notifications = List<Map<String, dynamic>>.from(social['notifications'] as List);
        _comments = Map<String, List<String>>.from(
          social['comments'] as Map,
        );
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Could not load jobs. Please try again.'; _loading = false; });
    }
  }

  Future<void> _toggleSaved(String id) async {
    final updated = await _savedService.toggle(id);
    if (!mounted) return;
    setState(() => _savedIds = updated);
  }

  Future<void> _toggleLike(String id) async {
    final updated = await _socialService.toggleLike(id);
    if (!mounted) return;
    setState(() => _likedIds = updated);
  }

  Future<void> _shareJob(Job job) async {
    await Share.share(
      '${job.title} — ${job.district}\nLKR ${_money(job.payment)} / ${job.paymentType}\n\n${job.description}\n\nShared from PartTime.lk',
      subject: job.title,
    );
  }

  Future<void> _showComments(Job job) async {
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(builder: (context, setSheetState) {
          final comments = _comments[job.id] ?? <String>[];
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
            ),
            child: SizedBox(
              height: 430,
              child: Column(children: [
                Text('Comments', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Expanded(child: comments.isEmpty
                    ? const Center(child: Text('No comments yet', style: TextStyle(color: Color(0xFF94A3B8))))
                    : ListView.separated(
                        itemCount: comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) => Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFF334155), borderRadius: BorderRadius.circular(12)),
                          child: Text(comments[index], style: const TextStyle(color: Colors.white)),
                        ),
                      )),
                Row(children: [
                  Expanded(child: TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Write a comment...',
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                      filled: true,
                      fillColor: const Color(0xFF334155),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  )),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () async {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      final updated = await _socialService.addComment(job.id, text);
                      if (!mounted) return;
                      setState(() => _comments = updated);
                      setSheetState(() {});
                      controller.clear();
                    },
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ]),
              ]),
            ),
          );
        });
      },
    );
  }

  Future<void> _toggleFriend(Job job) async {
    final isFriend = _friendIds.contains(job.id);
    final updated = await _socialService.toggleFriend(job.id);
    final notifications = isFriend
        ? _notifications
        : await _socialService.addNotification(
            title: 'New friend added',
            message: '${job.title} employer is now in your friends.',
          );
    if (!mounted) return;
    setState(() {
      _friendIds = updated;
      _notifications = notifications;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isFriend ? 'Friend removed' : 'Friend added'),
    ));
  }

  Future<void> _showNotifications() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Notifications', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900))),
              if (_notifications.isNotEmpty)
                TextButton(onPressed: () async {
                  final updated = await _socialService.clearNotifications();
                  if (!mounted) return;
                  setState(() => _notifications = updated);
                  setSheetState(() {});
                }, child: const Text('Clear all')),
            ]),
            const SizedBox(height: 8),
            if (_notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: Text('No notifications yet', style: TextStyle(color: Color(0xFF94A3B8)))),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _notifications.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final item = _notifications[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFF334155), borderRadius: BorderRadius.circular(12)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.notifications_active_rounded, color: Color(0xFF34D399))),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${item['title']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text('${item['message']}', style: const TextStyle(color: Color(0xFFCBD5E1))),
                        ])),
                      ]),
                    );
                  },
                ),
              ),
          ]),
        );
      }),
    );
  }

  List<Job> get _filteredJobs {
    final query = _search.toLowerCase().trim();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final filtered = _jobs.where((job) {
      if (query.isNotEmpty &&
          !job.title.toLowerCase().contains(query) &&
          !job.description.toLowerCase().contains(query)) return false;
      if (_district != 'All' && job.district != _district) return false;
      if (_category != 'All' && job.category != _category) return false;
      if (job.payment < _minimumPayment) return false;

      if (_dateFilter != 'All') {
        final dateText = job.jobDate.trim().toLowerCase();
        if (_dateFilter == 'Today' && dateText != 'today') return false;
        if (_dateFilter == 'Tomorrow' && dateText != 'tomorrow') return false;
        if (_dateFilter == 'This Weekend') {
          final parsed = DateTime.tryParse(job.jobDate);
          if (parsed != null) {
            if (parsed.weekday != DateTime.saturday && parsed.weekday != DateTime.sunday) return false;
          } else {
            if (dateText != 'weekend' && dateText != 'this weekend') return false;
          }
        }

        if (_dateFilter == 'Tomorrow' && !dateText.contains('tomorrow')) {
          final parsed = DateTime.tryParse(job.jobDate);
          if (parsed == null || parsed.year != tomorrow.year || parsed.month != tomorrow.month || parsed.day != tomorrow.day) return false;
        }
        if (_dateFilter == 'Today' && dateText != 'today') {
          final parsed = DateTime.tryParse(job.jobDate);
          if (parsed == null || parsed.year != today.year || parsed.month != today.month || parsed.day != today.day) return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
      if (a.createdAt != null && b.createdAt != null) return b.createdAt!.compareTo(a.createdAt!);
      return b.payment.compareTo(a.payment);
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final savedJobs = _jobs.where((job) => _savedIds.contains(job.id)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(children: const [
          Icon(Icons.bolt_rounded, color: Color(0xFF34D399)),
          SizedBox(width: 8),
          Text('PartTime.lk', style: TextStyle(fontWeight: FontWeight.w900)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: _showNotifications,
            icon: Badge(
              isLabelVisible: _notifications.isNotEmpty,
              label: Text(_notifications.length > 99 ? '99+' : '${_notifications.length}'),
              backgroundColor: const Color(0xFFF97316),
              textColor: Colors.white,
              child: const Icon(Icons.notifications_rounded),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle_rounded),
            onSelected: (value) async {
              if (value == 'profile') {
                await _showProfile();
              }
              if (value == 'logout') {
                await Supabase.instance.client.auth.signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil('welcome', (route) => false);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(children: [
                  Icon(Icons.person_outline_rounded),
                  SizedBox(width: 8),
                  Text('My Profile'),
                ]),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(children: [
                  Icon(Icons.logout_rounded),
                  SizedBox(width: 8),
                  Text('Sign out'),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: _tabIndex == 0
          ? _buildExplore()
          : savedJobs.isEmpty
              ? _emptyState(Icons.bookmark_outline_rounded, 'No saved jobs yet', 'Bookmark jobs to find them here.')
              : RefreshIndicator(onRefresh: _load, child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                  children: savedJobs.map((job) => _jobCard(job)).toList(),
                )),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1E293B),
        indicatorColor: const Color(0xFF115E59),
        height: 68,
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined, color: Color(0xFF94A3B8)),
            selectedIcon: Icon(Icons.explore_rounded, color: Color(0xFF34D399)),
            label: 'Explore Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline_rounded, color: Color(0xFF94A3B8)),
            selectedIcon: Icon(Icons.bookmark_rounded, color: Color(0xFF34D399)),
            label: 'Saved Jobs',
          ),
        ],
      ),
    );
  }

  Widget _buildExplore() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: Color(0xFF34D399)));
    if (_error != null) return _emptyState(Icons.cloud_off_rounded, 'Unable to load jobs', _error!);

    final jobs = _filteredJobs;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _search = value),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search job title or description',
            hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF34D399)),
            suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
              if (_search.isNotEmpty)
                IconButton(onPressed: () { _searchController.clear(); setState(() => _search = ''); }, icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8))),
              IconButton(onPressed: _openFilters, icon: const Icon(Icons.tune_rounded, color: Color(0xFF34D399))),
            ]),
            filled: true,
            fillColor: const Color(0xFF1E293B),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ),
      SizedBox(
        height: 46,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: districts.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, index) {
            final item = districts[index];
            final selected = item == _district;
            return ChoiceChip(
              label: Text(item),
              selected: selected,
              onSelected: (_) => setState(() => _district = item),
              selectedColor: const Color(0xFF10B981),
              backgroundColor: const Color(0xFF1E293B),
              labelStyle: TextStyle(color: selected ? Colors.white : const Color(0xFFCBD5E1), fontWeight: FontWeight.w700),
              side: BorderSide.none,
            );
          },
        ),
      ),
      const SizedBox(height: 6),
      Expanded(child: jobs.isEmpty
          ? _emptyState(Icons.work_off_rounded, 'No jobs found', 'Try changing your search or filters.')
          : RefreshIndicator(onRefresh: _load, child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 100),
              itemCount: jobs.length,
              itemBuilder: (_, index) => _jobCard(jobs[index]),
            ))),
    ]);
  }

  Future<void> _openFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Filters', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            const Text('Category', style: TextStyle(color: Color(0xFFCBD5E1), fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: categories.map((item) {
              final selected = item == _category;
              return ChoiceChip(label: Text(item), selected: selected,
                  onSelected: (_) => setSheetState(() => _category = item),
                  selectedColor: const Color(0xFF10B981),
                  backgroundColor: const Color(0xFF334155),
                  labelStyle: TextStyle(color: selected ? Colors.white : const Color(0xFFCBD5E1)));
            }).toList()),
            const SizedBox(height: 18),
            const Text('Minimum daily payment', style: TextStyle(color: Color(0xFFCBD5E1), fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [0, 2000, 3000, 4000].map((value) {
              final label = value == 0 ? 'Any' : 'LKR ${_money(value)}+';
              return ChoiceChip(label: Text(label), selected: _minimumPayment == value,
                  onSelected: (_) => setSheetState(() => _minimumPayment = value),
                  selectedColor: const Color(0xFF10B981), backgroundColor: const Color(0xFF334155),
                  labelStyle: TextStyle(color: _minimumPayment == value ? Colors.white : const Color(0xFFCBD5E1)));
            }).toList()),
            const SizedBox(height: 18),
            const Text('Date', style: TextStyle(color: Color(0xFFCBD5E1), fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: ['All', 'Today', 'Tomorrow', 'This Weekend'].map((item) {
              return ChoiceChip(label: Text(item), selected: _dateFilter == item,
                  onSelected: (_) => setSheetState(() => _dateFilter = item),
                  selectedColor: const Color(0xFF10B981), backgroundColor: const Color(0xFF334155),
                  labelStyle: TextStyle(color: _dateFilter == item ? Colors.white : const Color(0xFFCBD5E1)));
            }).toList()),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => setSheetState(() { _category = 'All'; _minimumPayment = 0; _dateFilter = 'All'; }), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)), child: const Text('Reset'))),
              const SizedBox(width: 10),
              Expanded(child: FilledButton(onPressed: () { setState(() {}); Navigator.pop(context); }, style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981), minimumSize: const Size.fromHeight(48)), child: const Text('Apply'))),
            ]),
          ]),
        );
      }),
    );
  }

  Widget _jobCard(Job job) {
    final isSaved = _savedIds.contains(job.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1E293B),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: job.isUrgent ? const BorderSide(color: Color(0xFFF97316), width: 1) : BorderSide.none),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job, isSaved: isSaved, onToggleSaved: () => _toggleSaved(job.id))));
          setState(() {});
        },
        child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (job.isUrgent) Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFF97316), borderRadius: BorderRadius.circular(6)), child: const Text('URGENT • TODAY', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900))),
              Text(job.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            ])),
            Row(children: [
              IconButton(
                onPressed: () => _toggleSaved(job.id),
                icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded, color: isSaved ? const Color(0xFF34D399) : const Color(0xFF94A3B8)),
              ),
              IconButton(
                tooltip: _friendIds.contains(job.id) ? 'Remove friend' : 'Add friend',
                onPressed: () => _toggleFriend(job),
                icon: Icon(
                  _friendIds.contains(job.id)
                      ? Icons.person
                      : Icons.person_add_alt_1_rounded,
                  color: _friendIds.contains(job.id)
                      ? const Color(0xFF34D399)
                      : const Color(0xFF94A3B8),
                ),
              ),
            ]),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFF34D399)),
            const SizedBox(width: 4), Text(job.district, style: const TextStyle(color: Color(0xFFCBD5E1))),
            const Spacer(),
            Text('LKR ${_money(job.payment)}', style: const TextStyle(color: Color(0xFF34D399), fontSize: 16, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            _pill('💵 ${job.paymentType}', const Color(0xFF334155)),
            if (job.mealsProvided) _pill('🍱 Meals', const Color(0xFF14532D)),
            if (job.transportProvided) _pill('🚌 Transport', const Color(0xFF1E3A8A)),
            _pill(job.category, const Color(0xFF334155)),
          ]),
          const SizedBox(height: 10),
          Text(job.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF94A3B8), height: 1.35)),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFF334155)),
          Row(children: [
            _cardAction(
              icon: _likedIds.contains(job.id)
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              label: '${18 + (_likedIds.contains(job.id) ? 1 : 0)}',
              active: _likedIds.contains(job.id),
              onTap: () => _toggleLike(job.id),
            ),
            _cardAction(
              icon: Icons.chat_bubble_outline_rounded,
              label: '${_comments[job.id]?.length ?? 0}',
              onTap: () => _showComments(job),
            ),
            _cardAction(
              icon: Icons.share_outlined,
              label: 'Share',
              onTap: () => _shareJob(job),
            ),
          ]),
        ])),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)), child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)));

  Widget _emptyState(IconData icon, String title, String message) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 58, color: const Color(0xFF475569)), const SizedBox(height: 12), Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 6), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF94A3B8)))])));

  String _money(int value) {
    final s = value.toString();
    final out = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return out.toString();
  }

  Widget _cardAction({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    bool active = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF10B981).withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: active ? const Color(0xFF34D399) : const Color(0xFF94A3B8)),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(color: active ? const Color(0xFF34D399) : const Color(0xFFCBD5E1), fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  Future<void> _showProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    final data = user?.userMetadata ?? const <String, dynamic>{};
    final name = (data['full_name'] as String?)?.trim();
    final address = (data['address'] as String?)?.trim();
    final dob = (data['date_of_birth'] as String?)?.trim();
    final avatarUrl = (data['avatar_url'] as String?)?.trim();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFF334155),
              backgroundImage:
                  avatarUrl != null && avatarUrl.isNotEmpty
                      ? NetworkImage(avatarUrl)
                      : null,
              child: avatarUrl == null || avatarUrl.isEmpty
                  ? const Icon(Icons.person_rounded,
                      size: 48, color: Color(0xFF94A3B8))
                  : null,
            ),
            const SizedBox(height: 12),
            Text(name?.isNotEmpty == true ? name! : 'Your Profile',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            _profileDetail(Icons.email_outlined, 'Email', user?.email ?? '-'),
            _profileDetail(Icons.calendar_month_rounded,
                'Date of birth', dob?.isNotEmpty == true ? dob! : '-'),
            _profileDetail(Icons.location_on_outlined,
                'Address', address?.isNotEmpty == true ? address! : '-'),
          ],
        ),
      ),
    );
  }

  Widget _profileDetail(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF334155),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF34D399), size: 20),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ])),
      ]),
    );
  }
}
