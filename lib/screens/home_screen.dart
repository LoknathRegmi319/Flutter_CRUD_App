import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';
import '../theme.dart';
import 'post_form_screen.dart';
import 'post_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();

  late Future<List<Post>> _postsFuture;
  List<Post> _posts = [];

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() {
    _postsFuture = _api.fetchPosts();
    _postsFuture.then((posts) {
      if (mounted) setState(() => _posts = posts);
    });
  }

  // ─── Navigate to Create form ──────────────────────────────────────────────────
  Future<void> _navigateToCreate() async {
    final newPost = await Navigator.push<Post>(
      context,
      MaterialPageRoute(builder: (_) => const PostFormScreen()),
    );
    if (newPost != null) {
      setState(() => _posts.insert(0, newPost));
      _showSnack('Post created!', color: Colors.green);
    }
  }

  // ─── Navigate to Edit form ────────────────────────────────────────────────────
  Future<void> _navigateToEdit(Post post) async {
    final updated = await Navigator.push<Post>(
      context,
      MaterialPageRoute(builder: (_) => PostFormScreen(post: post)),
    );
    if (updated != null) {
      setState(() {
        final idx = _posts.indexWhere((p) => p.id == updated.id);
        if (idx != -1) _posts[idx] = updated;
      });
      _showSnack('Post updated!', color: Colors.blue);
    }
  }

  // ─── Delete with confirm dialog ───────────────────────────────────────────────
  Future<void> _confirmDelete(Post post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Post'),
        content: Text(
            'Are you sure you want to delete "${post.title.substring(0, post.title.length.clamp(0, 40))}..."?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _api.deletePost(post.id!);
        setState(() => _posts.removeWhere((p) => p.id == post.id));
        _showSnack('Post deleted', color: Colors.redAccent);
      } catch (e) {
        _showSnack('Failed to delete: $e');
      }
    }
  }

  void _showSnack(String msg, {Color color = Colors.black87}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        title: const Text(
          '📋 Posts',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.cardBg),
            tooltip: 'Refresh',
            onPressed: () => setState(() => _loadPosts()),
          ),
        ],
      ),
      body: FutureBuilder<List<Post>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          // ── Loading ──────────────────────────────────────────────────────────
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppTheme.primary),
                  SizedBox(height: 16),
                  Text('Fetching posts…',
                      style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            );
          }
          // ── Error ────────────────────────────────────────────────────────────
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      'Something went wrong\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      onPressed: () => setState(() => _loadPosts()),
                    ),
                  ],
                ),
              ),
            );
          }
          // ── Data ─────────────────────────────────────────────────────────────
          return Column(
            children: [
              _HeaderBanner(count: _posts.length),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: _posts.length,
                  itemBuilder: (_, i) => PostCard(
                    post: _posts[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(post: _posts[i]),
                      ),
                    ),
                    onEdit: () => _navigateToEdit(_posts[i]),
                    onDelete: () => _confirmDelete(_posts[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToCreate,
        backgroundColor: AppTheme.primaryDark.withValues(alpha: 0.7),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Post',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  final int count;
  const _HeaderBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, AppTheme.primaryDark],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_done_outlined,
              color: Colors.white70,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$count posts from JSONPlaceholder API',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            )
          ],
        ));
  }
}
