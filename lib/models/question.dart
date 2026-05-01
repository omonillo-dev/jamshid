class Question {
  Question({
    required this.id,
    required this.category,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
    required this.createdBy,
  });

  final String id;
  final String category;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  final String createdBy;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id": id,
      "category": category,
      "text": text,
      "options": options,
      "correctAnswerIndex": correctAnswerIndex,
      "createdBy": createdBy,
    };
  }

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map["id"] as String,
      category: map["category"] as String,
      text: map["text"] as String,
      options: List<String>.from(map["options"] as List<dynamic>),
      correctAnswerIndex: map["correctAnswerIndex"] as int,
      createdBy: map["createdBy"] as String? ?? "system",
    );
  }
}
