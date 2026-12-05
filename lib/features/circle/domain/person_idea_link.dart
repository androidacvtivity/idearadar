class PersonIdeaLink {
  const PersonIdeaLink({
    required this.personId,
    required this.ideaId,
    required this.createdAt,
    this.context = '',
  });

  final String personId;
  final String ideaId;
  final DateTime createdAt;
  final String context;
}
