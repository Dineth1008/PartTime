import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PartTime.lk',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1778F2)),
        scaffoldBackgroundColor: const Color(0xFFF2F4F7),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class JobPost {
  JobPost({
    required this.title,
    required this.company,
    required this.location,
    required this.category,
    required this.salary,
    required this.time,
    required this.description,
    required this.icon,
    this.likes = 0,
  });

  final String title;
  final String company;
  final String location;
  final String category;
  final String salary;
  final String time;
  final String description;
  final IconData icon;
  int likes;
  bool liked = false;
  bool saved = false;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  bool isAdmin = false;
  final TextEditingController searchController = TextEditingController();
  String searchText = '';

  final List<JobPost> posts = [
    JobPost(
      title: 'Evening Shop Assistant',
      company: 'Ceylon Retailers',
      location: 'Colombo 03',
      category: 'Retail',
      salary: 'Rs. 1,200 / day',
      time: '24 minutes ago',
      description:
          'Looking for a responsible person for a 6pm–10pm evening shift. Basic customer service experience is preferred.',
      icon: Icons.storefront_rounded,
      likes: 18,
    ),
    JobPost(
      title: 'Weekend Delivery Rider',
      company: 'QuickHop Delivery',
      location: 'Nugegoda',
      category: 'Delivery',
      salary: 'Rs. 2,500 / day',
      time: '1 hour ago',
      description:
          'Own a motorbike and have a valid license? Join our weekend delivery team. Fuel allowance included.',
      icon: Icons.delivery_dining_rounded,
      likes: 32,
    ),
    JobPost(
      title: 'Data Entry Assistant',
      company: 'Bright Solutions',
      location: 'Remote',
      category: 'Online',
      salary: 'Rs. 25,000 / month',
      time: '3 hours ago',
      description:
          'Flexible remote work available for 4 hours daily. Basic computer and spreadsheet skills required.',
      icon: Icons.computer_rounded,
      likes: 41,
    ),
  ];

  final Map<int, List<String>> comments = {
    0: ['Is this position available for students?', 'Yes, students are welcome!'],
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<JobPost> get filteredPosts {
    if (searchText.isEmpty) return posts;
    final q = searchText.toLowerCase();
    return posts.where((p) {
      return '${p.title} ${p.company} ${p.location} ${p.category}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

  void toggleLike(int index) {
    setState(() {
      posts[index].liked = !posts[index].liked;
      posts[index].likes += posts[index].liked ? 1 : -1;
    });
  }

  Future<void> sharePost(JobPost post) async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            '${post.title} — ${post.company}\nLocation: ${post.location}\nSalary: ${post.salary}\n\n${post.description}\n\nShared from PartTime.lk',
      ),
    );
  }

  void showComments(int index) {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(builder: (context, setSheetState) {
          final list = comments[index] ?? <String>[];
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SizedBox(
              height: 420,
              child: Column(
                children: [
                  const Text('Comments',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Divider(),
                  Expanded(
                    child: list.isEmpty
                        ? const Center(child: Text('No comments yet'))
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: list.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (_, i) => Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Color(0xFFE8F1FF),
                                  child: Icon(Icons.person_rounded, size: 18,
                                      color: Color(0xFF1778F2)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF4F6F8),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(list[i]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              hintText: 'Write a comment...',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () {
                            if (controller.text.trim().isEmpty) return;
                            setSheetState(() {
                              comments.putIfAbsent(index, () => <String>[])
                                  .add(controller.text.trim());
                            });
                            setState(() {});
                            controller.clear();
                          },
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Future<void> openAdminLogin() async {
    final pinController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin login'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Admin PIN',
            hintText: 'Enter demo PIN: 1234',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, pinController.text == '1234'), child: const Text('Login')),
        ],
      ),
    );
    if (ok == true) {
      setState(() => isAdmin = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin mode enabled')),
        );
      }
    } else if (ok == false) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect PIN')),
        );
      }
    }
  }

  Future<void> openCreatePost() async {
    final titleController = TextEditingController();
    final companyController = TextEditingController();
    final locationController = TextEditingController();
    final salaryController = TextEditingController();
    final descriptionController = TextEditingController();
    String category = 'Other';

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(builder: (context, setSheetState) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20,
              MediaQuery.viewInsetsOf(context).bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Create a job post',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Job title', border: OutlineInputBorder()),
                    onSubmitted: (_) {}),
                const SizedBox(height: 12),
                TextField(controller: companyController, decoration: const InputDecoration(labelText: 'Company', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Location', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: salaryController, decoration: const InputDecoration(labelText: 'Salary', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: const ['Retail', 'Delivery', 'Online', 'Hospitality', 'Other']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) => setSheetState(() => category = value!),
                ),
                const SizedBox(height: 12),
                TextField(controller: descriptionController, maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (titleController.text.trim().isEmpty ||
                          companyController.text.trim().isEmpty) return;
                      Navigator.pop(context, true);
                    },
                    child: const Text('Publish job'),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );

    if (created == true) {
      setState(() {
        posts.insert(0, JobPost(
          title: titleController.text.trim(),
          company: companyController.text.trim(),
          location: locationController.text.trim().isEmpty ? 'Sri Lanka' : locationController.text.trim(),
          category: category,
          salary: salaryController.text.trim().isEmpty ? 'Discuss at interview' : salaryController.text.trim(),
          time: 'Just now',
          description: descriptionController.text.trim().isEmpty ? 'Contact the company for more details.' : descriptionController.text.trim(),
          icon: Icons.work_rounded,
        ));
      });
      selectedIndex = 0;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job published successfully')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildFeed(),
      _buildSearch(),
      _buildSaved(),
      _buildProfile(),
    ];

    return Scaffold(
      appBar: selectedIndex == 0
          ? AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              title: const Row(
                children: [
                  Icon(Icons.access_time_filled_rounded,
                      color: Color(0xFF1778F2)),
                  SizedBox(width: 8),
                  Text('PartTime.lk',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
              actions: [
                IconButton(
                  onPressed: () => setState(() => selectedIndex = 1),
                  icon: const Icon(Icons.search_rounded),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFFE8F1FF),
                    child: Icon(isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                        size: 19, color: const Color(0xFF1778F2)),
                  ),
                ),
              ],
            )
          : null,
      body: pages[selectedIndex],
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: openCreatePost,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Post job'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => setState(() => selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.bookmark_outline_rounded), selectedIcon: Icon(Icons.bookmark_rounded), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    return RefreshIndicator(
      onRefresh: () async {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1778F2), Color(0xFF54A0FF)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Find work near you', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Daily and weekend part-time opportunities', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                )),
                Icon(Icons.work_outline_rounded, color: Colors.white, size: 42),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...posts.map((post) => _JobCard(
            post: post,
            index: posts.indexOf(post),
            commentCount: comments[posts.indexOf(post)]?.length ?? 0,
            onLike: () => toggleLike(posts.indexOf(post)),
            onComment: () => showComments(posts.indexOf(post)),
            onShare: () => sharePost(post),
            onSave: () => setState(() => post.saved = !post.saved),
          )),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    final results = filteredPosts;
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: TextField(
            controller: searchController,
            onChanged: (value) => setState(() => searchText = value),
            decoration: InputDecoration(
              hintText: 'Search jobs, location or category',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchText.isEmpty
                  ? null
                  : IconButton(onPressed: () {
                      searchController.clear();
                      setState(() => searchText = '');
                    }, icon: const Icon(Icons.close_rounded)),
              filled: true,
              fillColor: const Color(0xFFF2F4F7),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(child: results.isEmpty
            ? const Center(child: Text('No jobs found'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final post = results[i];
                  final index = posts.indexOf(post);
                  return _JobCard(post: post, index: index,
                    commentCount: comments[index]?.length ?? 0,
                    onLike: () => toggleLike(index), onComment: () => showComments(index),
                    onShare: () => sharePost(post), onSave: () => setState(() => post.saved = !post.saved));
                },
              )),
      ],
    );
  }

  Widget _buildSaved() {
    final saved = posts.where((p) => p.saved).toList();
    if (saved.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.bookmark_outline_rounded, size: 52, color: Colors.grey),
          SizedBox(height: 10),
          Text('No saved jobs yet'),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      itemCount: saved.length,
      itemBuilder: (context, i) {
        final post = saved[i];
        final index = posts.indexOf(post);
        return _JobCard(post: post, index: index,
          commentCount: comments[index]?.length ?? 0,
          onLike: () => toggleLike(index), onComment: () => showComments(index),
          onShare: () => sharePost(post), onSave: () => setState(() => post.saved = !post.saved));
      },
    );
  }

  Widget _buildProfile() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        const CircleAvatar(radius: 42, backgroundColor: Color(0xFFE8F1FF),
            child: Icon(Icons.person_rounded, size: 48, color: Color(0xFF1778F2))),
        const SizedBox(height: 10),
        const Center(child: Text('PartTime.lk User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
        const Center(child: Text('Job seeker', style: TextStyle(color: Colors.grey))),
        const SizedBox(height: 24),
        Card(
          child: isAdmin
              ? ListTile(
                  leading: const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF1778F2)),
                  title: const Text('Admin mode'),
                  subtitle: const Text('You can publish and manage jobs'),
                  trailing: Switch(value: true, onChanged: (_) => setState(() => isAdmin = false)),
                )
              : ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Admin login'),
                  subtitle: const Text('Post and manage job listings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: openAdminLogin,
                ),
        ),
        const SizedBox(height: 8),
        const Card(child: ListTile(leading: Icon(Icons.notifications_none_rounded), title: Text('Notifications'), trailing: Icon(Icons.chevron_right_rounded))),
        const Card(child: ListTile(leading: Icon(Icons.help_outline_rounded), title: Text('Help & support'), trailing: Icon(Icons.chevron_right_rounded))),
      ],
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.post, required this.index, required this.commentCount,
      required this.onLike, required this.onComment, required this.onShare, required this.onSave});

  final JobPost post;
  final int index;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: const Color(0xFFE8F1FF), borderRadius: BorderRadius.circular(12)),
                  child: Icon(post.icon, color: const Color(0xFF1778F2)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(post.company, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(post.time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ])),
                IconButton(onPressed: onSave, icon: Icon(post.saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                    color: post.saved ? const Color(0xFF1778F2) : Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),
            Text(post.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              _chip(Icons.location_on_outlined, post.location),
              _chip(Icons.payments_outlined, post.salary),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFFFF3D6), borderRadius: BorderRadius.circular(20)), child: Text(post.category, style: const TextStyle(fontSize: 12, color: Color(0xFF9A6700), fontWeight: FontWeight.w600))),
            ]),
            const SizedBox(height: 10),
            Text(post.description, style: const TextStyle(height: 1.35, color: Color(0xFF444B55))),
            const SizedBox(height: 12),
            const Divider(height: 1),
            Row(children: [
              _actionButton(post.liked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                  '${post.likes}', onLike, post.liked),
              _actionButton(Icons.comment_outlined, '$commentCount', onComment, false),
              _actionButton(Icons.share_outlined, 'Share', onShare, false),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(color: const Color(0xFFF2F4F7), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: const Color(0xFF1778F2)),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _actionButton(IconData icon, String label, VoidCallback onTap, bool active) => Expanded(child: InkWell(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 20, color: active ? const Color(0xFF1778F2) : Colors.grey.shade700),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(color: active ? const Color(0xFF1778F2) : Colors.grey.shade700, fontWeight: FontWeight.w600)),
    ])),
  ));
}
