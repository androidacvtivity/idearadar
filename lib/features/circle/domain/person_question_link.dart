class PersonQuestionLink {
  const PersonQuestionLink({
    required this.personId,
    required this.questionId,
    required this.createdAt,
    this.context = '',
  });

  final String personId;
  final String questionId;
  final DateTime createdAt;
  final String context;
}
