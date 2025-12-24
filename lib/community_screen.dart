import 'dart:io';
import 'package:flutter/material.dart';
import 'database/db_helper.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({Key? key}) : super(key: key);

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late DBHelper dbHelper;

  @override
  void initState() {
    super.initState();
    dbHelper = DBHelper();
  }

  // 🔥 Fetch Public Posts Only
  Future<List<Map<String, dynamic>>> getPosts() async {
    final db = await dbHelper.database;

    final result = await db.query(
      "saved_designs", // FIXED TABLE NAME
      where: "isPublic = ?",
      whereArgs: [1],
      orderBy: "id DESC",
    );

    return result.map((design) {
      return {"id": design["id"], "imagePath": design["imagePath"]};
    }).toList();
  }

  // ❤️ Like Count
  Future<int> getLikesCount(int postId) async {
    final db = await dbHelper.database;
    final result = await db.query(
      "likes",
      where: "postId=?",
      whereArgs: [postId],
    );
    return result.length;
  }

  // ❤️ Check Liked
  Future<bool> isLiked(int postId) async {
    final db = await dbHelper.database;
    final result = await db.query(
      "likes",
      where: "postId=? AND userId=?",
      whereArgs: [postId, "me"],
    );
    return result.isNotEmpty;
  }

  // ❤️ Toggle Like
  Future<void> toggleLike(int postId) async {
    final db = await dbHelper.database;
    final liked = await isLiked(postId);

    if (liked) {
      await db.delete(
        "likes",
        where: "postId=? AND userId=?",
        whereArgs: [postId, "me"],
      );
    } else {
      await db.insert("likes", {"postId": postId, "userId": "me"});
    }

    setState(() {});
  }

  // 💬 Fetch Comments
  Future<List<Map<String, dynamic>>> getComments(int postId) async {
    final db = await dbHelper.database;
    return await db.query(
      "comments",
      where: "postId=?",
      whereArgs: [postId],
      orderBy: "id DESC",
    );
  }

  // 💬 Add Comment
  Future<void> addComment(int postId, String text) async {
    final db = await dbHelper.database;
    await db.insert("comments", {"postId": postId, "text": text});
    setState(() {});
  }

  // ✏ Edit Comment
  Future<void> editComment(int commentId, String newText) async {
    final db = await dbHelper.database;
    await db.update(
      "comments",
      {"text": newText},
      where: "id=?",
      whereArgs: [commentId],
    );
    setState(() {});
  }

  // ❌ Delete Comment
  Future<void> deleteComment(int commentId) async {
    final db = await dbHelper.database;
    await db.delete("comments", where: "id=?", whereArgs: [commentId]);
    setState(() {});
  }

  // 💬 Bottom Sheet for Add/Edit
  void showCommentSheet(int postId, {String? oldText, int? commentId}) {
    final controller = TextEditingController(text: oldText ?? "");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 12,
            right: 12,
            top: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: "Write a comment...",
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  if (controller.text.trim().isEmpty) return;

                  if (commentId != null) {
                    await editComment(commentId, controller.text.trim());
                  } else {
                    await addComment(postId, controller.text.trim());
                  }
                  Navigator.pop(ctx);
                },
                child: Text(commentId != null ? "Save" : "Post"),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔍 Image Full Preview
  void openFullPreview(String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FullImagePreview(imagePath: imagePath)),
    );
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Community", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1C4B1A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getPosts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final posts = snapshot.data!;

          if (posts.isEmpty)
            return const Center(child: Text("No community posts yet"));

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final postId = post["id"];
              final imagePath = post["imagePath"];

              return Card(
                margin: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // IMAGE
                    if (imagePath != null && File(imagePath).existsSync())
                      GestureDetector(
                        onTap: () => openFullPreview(imagePath),
                        child: Image.file(
                          File(imagePath),
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      const SizedBox(
                        height: 250,
                        child: Center(child: Text("Image not found")),
                      ),

                    const SizedBox(height: 8),

                    // LIKE + COMMENT ROW
                    Row(
                      children: [
                        FutureBuilder<bool>(
                          future: isLiked(postId),
                          builder: (context, snap) {
                            final liked = snap.data ?? false;
                            return Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    liked
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => toggleLike(postId),
                                ),
                                FutureBuilder<int>(
                                  future: getLikesCount(postId),
                                  builder: (context, snap2) {
                                    return Text("${snap2.data ?? 0}");
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.comment),
                          onPressed: () => showCommentSheet(postId),
                        ),
                      ],
                    ),

                    // COMMENTS LIST
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: getComments(postId),
                      builder: (context, snap) {
                        if (!snap.hasData || snap.data!.isEmpty)
                          return const SizedBox();

                        final comments = snap.data!;

                        return Column(
                          children:
                              comments.map((comment) {
                                return ListTile(
                                  title: Text(comment["text"]),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed:
                                            () => showCommentSheet(
                                              postId,
                                              oldText: comment["text"],
                                              commentId: comment["id"],
                                            ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete),
                                        onPressed:
                                            () => deleteComment(comment["id"]),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class FullImagePreview extends StatelessWidget {
  final String imagePath;

  const FullImagePreview({Key? key, required this.imagePath}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Preview")),
      body: Center(child: Image.file(File(imagePath))),
    );
  }
}
