import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  // ─── Base URL ────────────────────────────────────────────────────────────────
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _endpoint = '/posts';

  // ─── Headers ─────────────────────────────────────────────────────────────────
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  // ─── READ (GET all posts) ─────────────────────────────────────────────────────
  Future<List<Post>> fetchPosts() async {
    final response = await http.get(
      Uri.parse('$_baseUrl$_endpoint?_limit=2'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Post.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load posts (${response.statusCode})');
    }
  }

  // ─── READ (GET single post) ───────────────────────────────────────────────────
  Future<Post> fetchPost(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl$_endpoint/$id'),
    );

    if (response.statusCode == 200) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load post $id (${response.statusCode})');
    }
  }

  // ─── CREATE (POST) ────────────────────────────────────────────────────────────
  Future<Post> createPost(Post post) async {
    final response = await http.post(
      Uri.parse('$_baseUrl$_endpoint'),
      headers: _headers,
      body: json.encode(post.toJson()),
    );

    if (response.statusCode == 201) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create post (${response.statusCode})');
    }
  }

  // ─── UPDATE (PUT) ─────────────────────────────────────────────────────────────
  Future<Post> updatePost(Post post) async {
    final response = await http.put(
      Uri.parse('$_baseUrl$_endpoint/${post.id}'),
      headers: _headers,
      body: json.encode(post.toJson()),
    );

    if (response.statusCode == 200) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update post (${response.statusCode})');
    }
  }

  // ─── DELETE ───────────────────────────────────────────────────────────────────
  Future<void> deletePost(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl$_endpoint/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete post $id (${response.statusCode})');
    }
  }
}
