import "../models/question.dart";

class QuestionSeedService {
  static const List<String> categories = <String>[
    "Matematika",
    "Tarix",
    "Fizika",
    "Geografiya",
    "Ona tili",
    "Ingliz tili",
  ];

  // 6 category x 60 question = 360 seeded questions
  static List<Question> buildSeedQuestions() {
    final List<Question> all = <Question>[];
    for (final String category in categories) {
      for (int i = 1; i <= 60; i++) {
        all.add(_makeQuestion(category, i));
      }
    }
    return all;
  }

  static Question _makeQuestion(String category, int index) {
    switch (category) {
      case "Matematika":
        final int a = index + 3;
        final int b = (index % 10) + 2;
        final int ans = a + b;
        return Question(
          id: "math_$index",
          category: category,
          text: "$a + $b nechiga teng?",
          options: <String>[
            "$ans",
            "${ans + 1}",
            "${ans - 1}",
            "${ans + 2}",
          ],
          correctAnswerIndex: 0,
          createdBy: "system",
        );
      case "Tarix":
        const List<String> prompts = <String>[
          "Amir Temur qachon tug'ilgan?",
          "O'zbekiston mustaqilligi qachon e'lon qilingan?",
          "Buxoro amirligi markazi qayer bo'lgan?",
          "Ipak yo'li nimasi bilan mashhur?",
        ];
        final int i = (index - 1) % prompts.length;
        return Question(
          id: "history_$index",
          category: category,
          text: prompts[i],
          options: <String>[
            i == 0
                ? "1336"
                : i == 1
                    ? "1991"
                    : i == 2
                        ? "Buxoro"
                        : "Savdo",
            i == 0
                ? "1320"
                : i == 1
                    ? "1990"
                    : i == 2
                        ? "Samarqand"
                        : "Faqat urush",
            i == 0
                ? "1400"
                : i == 1
                    ? "1989"
                    : i == 2
                        ? "Xiva"
                        : "Faqat sport",
            i == 0
                ? "1300"
                : i == 1
                    ? "1992"
                    : i == 2
                        ? "Toshkent"
                        : "Faqat musiqa",
          ],
          correctAnswerIndex: 0,
          createdBy: "system",
        );
      case "Fizika":
        return Question(
          id: "physics_$index",
          category: category,
          text: "Kuchning SI birligi qaysi? (variant $index)",
          options: <String>["Nyuton", "Vatt", "Paskal", "Joul"],
          correctAnswerIndex: 0,
          createdBy: "system",
        );
      case "Geografiya":
        return Question(
          id: "geo_$index",
          category: category,
          text: "O'zbekiston poytaxti qaysi shahar?",
          options: <String>["Toshkent", "Samarqand", "Buxoro", "Andijon"],
          correctAnswerIndex: 0,
          createdBy: "system",
        );
      case "Ona tili":
        return Question(
          id: "native_$index",
          category: category,
          text: "Qaysi so'z ot turkumiga kiradi?",
          options: <String>["kitob", "yugurmoq", "chiroyli", "tez"],
          correctAnswerIndex: 0,
          createdBy: "system",
        );
      default:
        return Question(
          id: "eng_$index",
          category: category,
          text: "Choose the correct synonym of 'big'.",
          options: <String>["large", "tiny", "short", "weak"],
          correctAnswerIndex: 0,
          createdBy: "system",
        );
    }
  }
}
