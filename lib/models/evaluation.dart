class Evaluation {
  final String? id;
  final String evaluatorId;
  final String evaluatedId;
  final int rating;
  final String? comment;
  final dynamic createdAt;
  final String? evaluatorName;
  final String? evaluatorType;

  Evaluation({
    this.id,
    required this.evaluatorId,
    required this.evaluatedId,
    required this.rating,
    this.comment,
    this.createdAt,
    this.evaluatorName,
    this.evaluatorType,
  });

  Map<String, dynamic> toMap() {
    return {
      'evaluator_id': evaluatorId,
      'evaluated_id': evaluatedId,
      'rating': rating,
      'comment': comment,
    };
  }

  factory Evaluation.fromMap(Map<String, dynamic> map) {
    return Evaluation(
      id: map['id'] as String?,
      evaluatorId: map['evaluator_id'] as String,
      evaluatedId: map['evaluated_id'] as String,
      rating: (map['rating'] as num).toInt(),
      comment: map['comment'] as String?,
      createdAt: map['created_at'],
      evaluatorName: map['evaluator_nom'] as String?,
      evaluatorType: map['evaluator_type'] as String?,
    );
  }
}

class EvaluationStats {
  final double precision;
  final double vitesse;
  final double force;
  final double technique;
  final double espritEquipe;
  final double experience;
  final double moyenne;

  EvaluationStats({
    this.precision = 0,
    this.vitesse = 0,
    this.force = 0,
    this.technique = 0,
    this.espritEquipe = 0,
    this.experience = 0,
    this.moyenne = 0,
  });
}
