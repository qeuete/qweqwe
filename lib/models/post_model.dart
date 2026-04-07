import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String title;
  final String text;
  final String authorEmail;
  final Timestamp? createdAt;
  final String? imageUrl;
  final String? authorUid;

  PostModel({
    required this.id,
    required this.title,
    required this.text,
    required this.authorEmail,
    this.createdAt,
    this.imageUrl,
    this.authorUid,
  });

  factory PostModel.fromMap(String id, Map<String, dynamic> map) {
    return PostModel(
      id: id,
      title: map['title'] ?? '',
      text: map['text'] ?? '',
      authorEmail: map['authorEmail'] ?? '',
      createdAt: map['createdAt'],
      imageUrl: map['imageUrl'],
      authorUid: map['authorUid'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'text': text,
      'authorEmail': authorEmail,
      'createdAt': createdAt,
      'imageUrl': imageUrl,
      'authorUid': authorUid,
    };
  }
}