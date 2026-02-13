import 'dart:convert'; // Để xử lý JSON
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Thư viện mạng

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 8 - API List',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const PostListScreen(),
    );
  }
}

// ==========================================
// 1. MODEL CLASS (Dữ liệu) [cite: 496]
// ==========================================
class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  // Factory constructor để chuyển đổi JSON thành Object [cite: 461, 499]
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'],
      id: json['id'],
      title: json['title'],
      body: json['body'],
    );
  }
}

// ==========================================
// 2. API SERVICE (Xử lý mạng) [cite: 520]
// ==========================================
class ApiService {

  static const String baseUrl = 'https://dummyjson.com/posts';

  Future<List<Post>> fetchPosts() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {

        Map<String, dynamic> data = json.decode(response.body);
        List<dynamic> body = data['posts'];

        List<Post> posts = body.map((dynamic item) => Post.fromJson(item)).toList();
        return posts;
      } else {
        throw Exception('Failed to load posts (Error ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }
}

// ==========================================
// 3. UI SCREEN (Giao diện) [cite: 502]
// ==========================================
class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  final ApiService apiService = ApiService(); // Khởi tạo Service
  late Future<List<Post>> futurePosts; // Biến Future để lưu trạng thái lấy dữ liệu

  @override
  void initState() {
    super.initState();
    // Gọi API ngay khi màn hình được tạo
    futurePosts = apiService.fetchPosts();
  }

  // Hàm refresh để kéo-để-tải-lại (Optional Enhancement) [cite: 477]
  Future<void> _refreshPosts() async {
    setState(() {
      futurePosts = apiService.fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Posts List')),
      // RefreshIndicator hỗ trợ kéo xuống để reload
      body: RefreshIndicator(
        onRefresh: _refreshPosts,
        child: FutureBuilder<List<Post>>( // [cite: 462, 503]
          future: futurePosts,
          builder: (context, snapshot) {
            // TRẠNG THÁI 1: Đang tải (Waiting) [cite: 505]
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // TRẠNG THÁI 2: Có lỗi (Error)
            else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 10),
                      Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      ElevatedButton(
                          onPressed: _refreshPosts,
                          child: const Text('Retry')
                      ),
                    ],
                  ),
                ),
              );
            }
            // TRẠNG THÁI 3: Có dữ liệu (Success) [cite: 507]
            else if (snapshot.hasData) {
              final posts = snapshot.data!;
              return ListView.separated( // [cite: 448]
                padding: const EdgeInsets.all(8),
                itemCount: posts.length,
                separatorBuilder: (ctx, index) => const Divider(),
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return Card(
                    elevation: 2,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blueAccent,
                        child: Text('${post.id}'),
                      ),
                      title: Text(
                        post.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        post.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Có thể thêm chuyển trang chi tiết ở đây
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Tapped on Item ${post.id}')),
                        );
                      },
                    ),
                  );
                },
              );
            }
            // TRẠNG THÁI 4: Không có dữ liệu
            else {
              return const Center(child: Text('No data found'));
            }
          },
        ),
      ),
      // Nút FloatingActionButton (Demo Optional POST - Create)
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('POST Feature coming soon!')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}