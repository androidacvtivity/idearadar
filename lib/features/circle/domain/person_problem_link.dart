class PersonProblemLink {
  const PersonProblemLink({
    required this.personId,
    required this.problemId,
    required this.createdAt,
    this.context = '',
  });

  final String personId;
  final String problemId;
  final DateTime createdAt;
  final String context;
}
