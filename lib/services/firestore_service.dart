import "package:cloud_firestore/cloud_firestore.dart";

import "../models/question.dart";
import "question_seed_service.dart";

class FirestoreService {
  FirestoreService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _questionRef =>
      _db.collection("questions");
  CollectionReference<Map<String, dynamic>> get _leaderboardRef =>
      _db.collection("leaderboard");
  CollectionReference<Map<String, dynamic>> get _statsRef =>
      _db.collection("user_stats");
  CollectionReference<Map<String, dynamic>> get _usersRef => _db.collection("users");

  Stream<List<Question>> streamQuestionsByCategory(String category) {
    return _questionRef
        .where("category", isEqualTo: category)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) {
      return snap.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              Question.fromMap(d.data()))
          .toList();
    });
  }

  Future<void> upsertQuestion(Question question) async {
    await _questionRef.doc(question.id).set(question.toMap());
  }

  Future<void> submitResult({
    required String userId,
    required String fullName,
    required String category,
    required int score,
    required int total,
    required int correct,
    required int wrong,
  }) async {
    await _leaderboardRef.add(<String, dynamic>{
      "userId": userId,
      "fullName": fullName,
      "category": category,
      "score": score,
      "total": total,
      "createdAt": FieldValue.serverTimestamp(),
    });

    await _statsRef.doc(userId).set(<String, dynamic>{
      "fullName": fullName,
      "lastCategory": category,
      "quizzesTaken": FieldValue.increment(1),
      "correctAnswers": FieldValue.increment(correct),
      "wrongAnswers": FieldValue.increment(wrong),
      "totalScore": FieldValue.increment(score),
      "updatedAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, dynamic>>> streamLeaderboard() {
    return _leaderboardRef
        .orderBy("score", descending: true)
        .limit(50)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) =>
            snap.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> d) {
              return d.data();
            }).toList());
  }

  Stream<Map<String, dynamic>?> streamUserStats(String userId) {
    return _statsRef
        .doc(userId)
        .snapshots()
        .map((DocumentSnapshot<Map<String, dynamic>> d) => d.data());
  }

  Stream<List<Map<String, dynamic>>> streamUsers() {
    return _usersRef
        .orderBy("fullName")
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) =>
            snap.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> d) => d.data()).toList());
  }

  Future<void> updateUserProfile({
    required String userId,
    required String fullName,
    required String email,
    required String phone,
    required String groupOrClass,
  }) async {
    await _usersRef.doc(userId).set(<String, dynamic>{
      "fullName": fullName,
      "email": email,
      "phone": phone,
      "groupOrClass": groupOrClass,
      "updatedAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> seedQuestionsIfEmpty() async {
    final QuerySnapshot<Map<String, dynamic>> existing =
        await _questionRef.limit(1).get();
    if (existing.docs.isNotEmpty) {
      return;
    }
    final WriteBatch batch = _db.batch();
    final List<Question> seed = QuestionSeedService.buildSeedQuestions();
    for (final Question q in seed) {
      batch.set(_questionRef.doc(q.id), q.toMap());
    }
    await batch.commit();
  }
}
