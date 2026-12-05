import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/circle/domain/person_problem_link.dart';
import 'package:idearadar/features/circle/domain/person_question_link.dart';
import 'package:idearadar/features/circle/domain/person_idea_link.dart';
import 'package:idearadar/features/ideas/data/idea_repository.dart';
import 'package:idearadar/features/ideas/domain/idea.dart';
import 'package:idearadar/features/ideas/domain/idea_assumption.dart';
import 'package:idearadar/features/ideas/domain/idea_note.dart';
import 'package:idearadar/features/ideas/domain/idea_source.dart';
import 'package:idearadar/features/problems/domain/problem.dart';
import 'package:idearadar/features/problems/domain/problem_idea_link.dart';
import 'package:idearadar/features/problems/domain/problem_question_link.dart';
import 'package:idearadar/features/questions/domain/question.dart';
import 'package:idearadar/features/questions/domain/question_idea_link.dart';

class InMemoryIdeaRepository implements IdeaRepository {
  InMemoryIdeaRepository({
    List<Idea> seedIdeas = const [],
    List<IdeaNote> seedNotes = const [],
    List<IdeaSource> seedSources = const [],
    List<IdeaAssumption> seedAssumptions = const [],
    List<Question> seedQuestions = const [],
    List<QuestionIdeaLink> seedQuestionIdeaLinks = const [],
    List<Problem> seedProblems = const [],
    List<ProblemIdeaLink> seedProblemIdeaLinks = const [],
    List<ProblemQuestionLink> seedProblemQuestionLinks = const [],
  }) : _ideas = List<Idea>.from(seedIdeas),
       _notes = List<IdeaNote>.from(seedNotes),
       _sources = List<IdeaSource>.from(seedSources),
       _assumptions = List<IdeaAssumption>.from(seedAssumptions),
       _questions = List<Question>.from(seedQuestions),
       _questionIdeaLinks = List<QuestionIdeaLink>.from(seedQuestionIdeaLinks),
       _problems = List<Problem>.from(seedProblems),
       _problemIdeaLinks = List<ProblemIdeaLink>.from(seedProblemIdeaLinks),
       _problemQuestionLinks = List<ProblemQuestionLink>.from(
         seedProblemQuestionLinks,
       );

  final List<Idea> _ideas;
  final List<IdeaNote> _notes;
  final List<IdeaSource> _sources;
  final List<IdeaAssumption> _assumptions;
  final List<Question> _questions;
  final List<QuestionIdeaLink> _questionIdeaLinks;
  final List<Problem> _problems;
  final List<ProblemIdeaLink> _problemIdeaLinks;
  final List<ProblemQuestionLink> _problemQuestionLinks;

  @override
  Future<void> initialize() async {}

  @override
  Future<List<Idea>> getIdeas() async {
    return List<Idea>.unmodifiable(_ideas);
  }

  @override
  Future<void> addIdea(Idea idea) async {
    _ideas.insert(0, idea);
  }

  @override
  Future<void> updateIdea(Idea idea) async {
    final index = _ideas.indexWhere((current) => current.id == idea.id);
    if (index == -1) {
      throw StateError('Idea not found: ${idea.id}');
    }

    _ideas[index] = idea;
  }

  @override
  Future<void> deleteIdea(String ideaId) async {
    final removedIdeas = _ideas.where((idea) => idea.id == ideaId).length;
    if (removedIdeas != 1) {
      throw StateError('Idea not found: $ideaId');
    }

    _ideas.removeWhere((idea) => idea.id == ideaId);
    _notes.removeWhere((note) => note.ideaId == ideaId);
    _sources.removeWhere((source) => source.ideaId == ideaId);
    _assumptions.removeWhere((assumption) => assumption.ideaId == ideaId);
    _questionIdeaLinks.removeWhere((link) => link.ideaId == ideaId);
    _problemIdeaLinks.removeWhere((link) => link.ideaId == ideaId);
    _personIdeaLinks.removeWhere((link) => link.ideaId == ideaId);
  }

  @override
  Future<List<IdeaNote>> getNotes(String ideaId) async {
    final notes = _notes.where((note) => note.ideaId == ideaId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<IdeaNote>.unmodifiable(notes);
  }

  @override
  Future<void> addNote(IdeaNote note) async {
    if (!_ideas.any((idea) => idea.id == note.ideaId)) {
      throw StateError('Idea not found: ${note.ideaId}');
    }
    _notes.insert(0, note);
  }

  @override
  Future<void> updateNote(IdeaNote note) async {
    final index = _notes.indexWhere((current) => current.id == note.id);
    if (index == -1) {
      throw StateError('Note not found: ${note.id}');
    }
    _notes[index] = note;
  }

  @override
  Future<void> deleteNote(String noteId) async {
    final removedNotes = _notes.where((note) => note.id == noteId).length;
    if (removedNotes != 1) {
      throw StateError('Note not found: $noteId');
    }
    _notes.removeWhere((note) => note.id == noteId);
  }

  @override
  Future<List<IdeaSource>> getSources(String ideaId) async {
    final sources = _sources.where((source) => source.ideaId == ideaId).toList()
      ..sort((a, b) => b.accessedAt.compareTo(a.accessedAt));
    return List<IdeaSource>.unmodifiable(sources);
  }

  @override
  Future<void> addSource(IdeaSource source) async {
    if (!_ideas.any((idea) => idea.id == source.ideaId)) {
      throw StateError('Idea not found: ${source.ideaId}');
    }
    _sources.insert(0, source);
  }

  @override
  Future<void> updateSource(IdeaSource source) async {
    final index = _sources.indexWhere((current) => current.id == source.id);
    if (index == -1) {
      throw StateError('Source not found: ${source.id}');
    }
    _sources[index] = source;
  }

  @override
  Future<void> deleteSource(String sourceId) async {
    final removedSources = _sources
        .where((source) => source.id == sourceId)
        .length;
    if (removedSources != 1) {
      throw StateError('Source not found: $sourceId');
    }
    _sources.removeWhere((source) => source.id == sourceId);
  }

  @override
  Future<List<IdeaAssumption>> getAssumptions(String ideaId) async {
    final assumptions = _assumptions
        .where((assumption) => assumption.ideaId == ideaId)
        .toList();
    return List<IdeaAssumption>.unmodifiable(assumptions);
  }

  @override
  Future<void> addAssumption(IdeaAssumption assumption) async {
    if (!_ideas.any((idea) => idea.id == assumption.ideaId)) {
      throw StateError('Idea not found: ${assumption.ideaId}');
    }
    _assumptions.add(assumption);
  }

  @override
  Future<void> updateAssumption(IdeaAssumption assumption) async {
    final index = _assumptions.indexWhere(
      (current) => current.id == assumption.id,
    );
    if (index == -1) {
      throw StateError('Assumption not found: ${assumption.id}');
    }
    _assumptions[index] = assumption;
  }

  @override
  Future<void> deleteAssumption(String assumptionId) async {
    final removed = _assumptions
        .where((assumption) => assumption.id == assumptionId)
        .length;
    if (removed != 1) {
      throw StateError('Assumption not found: $assumptionId');
    }
    _assumptions.removeWhere((assumption) => assumption.id == assumptionId);
  }

  @override
  Future<List<Question>> getQuestions() async {
    final questions = List<Question>.from(_questions)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<Question>.unmodifiable(questions);
  }

  @override
  Future<void> addQuestion(Question question) async {
    _questions.insert(0, question);
  }

  @override
  Future<void> updateQuestion(Question question) async {
    final index = _questions.indexWhere((current) => current.id == question.id);
    if (index == -1) throw StateError('Question not found: ${question.id}');
    _questions[index] = question;
  }

  @override
  Future<void> deleteQuestion(String questionId) async {
    final removed = _questions.where((q) => q.id == questionId).length;
    if (removed != 1) throw StateError('Question not found: $questionId');
    _questions.removeWhere((q) => q.id == questionId);
    _questionIdeaLinks.removeWhere((link) => link.questionId == questionId);
    _problemQuestionLinks.removeWhere((link) => link.questionId == questionId);
    _personQuestionLinks.removeWhere((link) => link.questionId == questionId);
  }

  @override
  Future<List<QuestionIdeaLink>> getQuestionIdeaLinks({
    String? questionId,
    String? ideaId,
  }) async {
    final links = _questionIdeaLinks.where((link) {
      if (questionId != null && link.questionId != questionId) return false;
      if (ideaId != null && link.ideaId != ideaId) return false;
      return true;
    }).toList();
    return List<QuestionIdeaLink>.unmodifiable(links);
  }

  @override
  Future<void> addQuestionIdeaLink(QuestionIdeaLink link) async {
    if (!_questions.any((q) => q.id == link.questionId)) {
      throw StateError('Question not found: ${link.questionId}');
    }
    if (!_ideas.any((idea) => idea.id == link.ideaId)) {
      throw StateError('Idea not found: ${link.ideaId}');
    }
    _questionIdeaLinks.removeWhere(
      (current) =>
          current.questionId == link.questionId &&
          current.ideaId == link.ideaId,
    );
    _questionIdeaLinks.add(link);
  }

  @override
  Future<void> deleteQuestionIdeaLink(String questionId, String ideaId) async {
    _questionIdeaLinks.removeWhere(
      (link) => link.questionId == questionId && link.ideaId == ideaId,
    );
  }

  @override
  Future<List<Problem>> getProblems() async {
    final problems = List<Problem>.from(_problems)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<Problem>.unmodifiable(problems);
  }

  @override
  Future<void> addProblem(Problem problem) async {
    _problems.insert(0, problem);
  }

  @override
  Future<void> updateProblem(Problem problem) async {
    final index = _problems.indexWhere((current) => current.id == problem.id);
    if (index == -1) throw StateError('Problem not found: ${problem.id}');
    _problems[index] = problem;
  }

  @override
  Future<void> deleteProblem(String problemId) async {
    final removed = _problems.where((p) => p.id == problemId).length;
    if (removed != 1) throw StateError('Problem not found: $problemId');
    _problems.removeWhere((p) => p.id == problemId);
    _problemIdeaLinks.removeWhere((link) => link.problemId == problemId);
    _problemQuestionLinks.removeWhere((link) => link.problemId == problemId);
    _personProblemLinks.removeWhere((link) => link.problemId == problemId);
  }

  @override
  Future<List<ProblemIdeaLink>> getProblemIdeaLinks({
    String? problemId,
    String? ideaId,
  }) async {
    final links = _problemIdeaLinks.where((link) {
      if (problemId != null && link.problemId != problemId) return false;
      if (ideaId != null && link.ideaId != ideaId) return false;
      return true;
    }).toList();
    return List<ProblemIdeaLink>.unmodifiable(links);
  }

  @override
  Future<void> addProblemIdeaLink(ProblemIdeaLink link) async {
    if (!_problems.any((problem) => problem.id == link.problemId)) {
      throw StateError('Problem not found: ${link.problemId}');
    }
    if (!_ideas.any((idea) => idea.id == link.ideaId)) {
      throw StateError('Idea not found: ${link.ideaId}');
    }
    _problemIdeaLinks.removeWhere(
      (current) =>
          current.problemId == link.problemId && current.ideaId == link.ideaId,
    );
    _problemIdeaLinks.add(link);
  }

  @override
  Future<void> deleteProblemIdeaLink(String problemId, String ideaId) async {
    _problemIdeaLinks.removeWhere(
      (link) => link.problemId == problemId && link.ideaId == ideaId,
    );
  }

  @override
  Future<List<ProblemQuestionLink>> getProblemQuestionLinks({
    String? problemId,
    String? questionId,
  }) async {
    final links = _problemQuestionLinks.where((link) {
      if (problemId != null && link.problemId != problemId) return false;
      if (questionId != null && link.questionId != questionId) return false;
      return true;
    }).toList();
    return List<ProblemQuestionLink>.unmodifiable(links);
  }

  @override
  Future<void> addProblemQuestionLink(ProblemQuestionLink link) async {
    if (!_problems.any((problem) => problem.id == link.problemId)) {
      throw StateError('Problem not found: ${link.problemId}');
    }
    if (!_questions.any((question) => question.id == link.questionId)) {
      throw StateError('Question not found: ${link.questionId}');
    }
    _problemQuestionLinks.removeWhere(
      (current) =>
          current.problemId == link.problemId &&
          current.questionId == link.questionId,
    );
    _problemQuestionLinks.add(link);
  }

  @override
  Future<void> deleteProblemQuestionLink(
    String problemId,
    String questionId,
  ) async {
    _problemQuestionLinks.removeWhere(
      (link) => link.problemId == problemId && link.questionId == questionId,
    );
  }

  final _people = <Person>[];
  final _circles = <Circle>[];
  final _personCircleLinks = <PersonCircleLink>[];
  final _personProblemLinks = <PersonProblemLink>[];
  final _personQuestionLinks = <PersonQuestionLink>[];
  final _personIdeaLinks = <PersonIdeaLink>[];

  @override
  Future<List<Person>> getPeople() async {
    final values = List<Person>.of(_people);
    values.sort((a, b) {
      final order = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
    return List.unmodifiable(values);
  }

  void _validatePerson(Person value) {
    if (value.id.trim().isEmpty || value.name.trim().isEmpty) {
      throw ArgumentError('ID and name must not be empty');
    }
  }

  @override
  Future<void> addPerson(Person value) async {
    _validatePerson(value);
    if (_people.any((item) => item.id == value.id)) {
      throw StateError('Person already exists: ${value.id}');
    }
    _people.add(value);
  }

  @override
  Future<void> updatePerson(Person value) async {
    _validatePerson(value);
    final index = _people.indexWhere((item) => item.id == value.id);
    if (index < 0) throw StateError('Person not found: ${value.id}');
    _people[index] = value;
  }

  @override
  Future<void> deletePerson(String id) async {
    final index = _people.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Person not found: $id');
    _people.removeAt(index);
    _personCircleLinks.removeWhere((link) => link.personId == id);
    _personProblemLinks.removeWhere((link) => link.personId == id);
    _personQuestionLinks.removeWhere((link) => link.personId == id);
    _personIdeaLinks.removeWhere((link) => link.personId == id);
  }

  @override
  Future<List<Circle>> getCircles() async {
    final values = List<Circle>.of(_circles);
    values.sort((a, b) {
      final order = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
    return List.unmodifiable(values);
  }

  void _validateCircle(Circle value) {
    if (value.id.trim().isEmpty || value.name.trim().isEmpty) {
      throw ArgumentError('ID and name must not be empty');
    }
  }

  @override
  Future<void> addCircle(Circle value) async {
    _validateCircle(value);
    if (_circles.any((item) => item.id == value.id)) {
      throw StateError('Circle already exists: ${value.id}');
    }
    _circles.add(value);
  }

  @override
  Future<void> updateCircle(Circle value) async {
    _validateCircle(value);
    final index = _circles.indexWhere((item) => item.id == value.id);
    if (index < 0) throw StateError('Circle not found: ${value.id}');
    _circles[index] = value;
  }

  @override
  Future<void> deleteCircle(String id) async {
    final index = _circles.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Circle not found: $id');
    _circles.removeAt(index);
    _personCircleLinks.removeWhere((link) => link.circleId == id);
  }

  @override
  Future<List<PersonCircleLink>> getPersonCircleLinks({String? personId, String? circleId}) async {
    final values = _personCircleLinks.where((link) =>
      (personId == null || link.personId == personId) &&
      (circleId == null || link.circleId == circleId)
    ).toList();
    values.sort((a, b) {
      final personOrder = a.personId.compareTo(b.personId);
      return personOrder == 0 ? a.circleId.compareTo(b.circleId) : personOrder;
    });
    return List.unmodifiable(values);
  }

  @override
  Future<void> addPersonCircleLink(PersonCircleLink link) async {
    if (!_people.any((value) => value.id == link.personId) ||
        !_circles.any((value) => value.id == link.circleId)) {
      throw StateError('Cannot link missing person or circle');
    }
    final index = _personCircleLinks.indexWhere((value) =>
      value.personId == link.personId && value.circleId == link.circleId);
    if (index >= 0) {
      return;
    } else {
      _personCircleLinks.add(link);
    }
  }

  @override
  Future<void> deletePersonCircleLink(String personId, String circleId) async {
    _personCircleLinks.removeWhere((link) => link.personId == personId && link.circleId == circleId);
  }

  @override
  Future<List<PersonProblemLink>> getPersonProblemLinks({String? personId, String? problemId}) async {
    final values = _personProblemLinks.where((link) =>
      (personId == null || link.personId == personId) &&
      (problemId == null || link.problemId == problemId)
    ).toList();
    values.sort((a, b) {
      final dateOrder = b.createdAt.compareTo(a.createdAt);
      if (dateOrder != 0) return dateOrder;
      final personOrder = a.personId.compareTo(b.personId);
      return personOrder == 0 ? a.problemId.compareTo(b.problemId) : personOrder;
    });
    return List.unmodifiable(values);
  }

  @override
  Future<void> addPersonProblemLink(PersonProblemLink link) async {
    if (!_people.any((value) => value.id == link.personId) ||
        !_problems.any((value) => value.id == link.problemId)) {
      throw StateError('Cannot link missing person or problem');
    }
    final index = _personProblemLinks.indexWhere((value) =>
      value.personId == link.personId && value.problemId == link.problemId);
    if (index >= 0) {
      _personProblemLinks[index] = link;
    } else {
      _personProblemLinks.add(link);
    }
  }

  @override
  Future<void> deletePersonProblemLink(String personId, String problemId) async {
    _personProblemLinks.removeWhere((link) => link.personId == personId && link.problemId == problemId);
  }

  @override
  Future<List<PersonQuestionLink>> getPersonQuestionLinks({String? personId, String? questionId}) async {
    final values = _personQuestionLinks.where((link) =>
      (personId == null || link.personId == personId) &&
      (questionId == null || link.questionId == questionId)
    ).toList();
    values.sort((a, b) {
      final dateOrder = b.createdAt.compareTo(a.createdAt);
      if (dateOrder != 0) return dateOrder;
      final personOrder = a.personId.compareTo(b.personId);
      return personOrder == 0 ? a.questionId.compareTo(b.questionId) : personOrder;
    });
    return List.unmodifiable(values);
  }

  @override
  Future<void> addPersonQuestionLink(PersonQuestionLink link) async {
    if (!_people.any((value) => value.id == link.personId) ||
        !_questions.any((value) => value.id == link.questionId)) {
      throw StateError('Cannot link missing person or question');
    }
    final index = _personQuestionLinks.indexWhere((value) =>
      value.personId == link.personId && value.questionId == link.questionId);
    if (index >= 0) {
      _personQuestionLinks[index] = link;
    } else {
      _personQuestionLinks.add(link);
    }
  }

  @override
  Future<void> deletePersonQuestionLink(String personId, String questionId) async {
    _personQuestionLinks.removeWhere((link) => link.personId == personId && link.questionId == questionId);
  }

  @override
  Future<List<PersonIdeaLink>> getPersonIdeaLinks({String? personId, String? ideaId}) async {
    final values = _personIdeaLinks.where((link) =>
      (personId == null || link.personId == personId) &&
      (ideaId == null || link.ideaId == ideaId)
    ).toList();
    values.sort((a, b) {
      final dateOrder = b.createdAt.compareTo(a.createdAt);
      if (dateOrder != 0) return dateOrder;
      final personOrder = a.personId.compareTo(b.personId);
      return personOrder == 0 ? a.ideaId.compareTo(b.ideaId) : personOrder;
    });
    return List.unmodifiable(values);
  }

  @override
  Future<void> addPersonIdeaLink(PersonIdeaLink link) async {
    if (!_people.any((value) => value.id == link.personId) ||
        !_ideas.any((value) => value.id == link.ideaId)) {
      throw StateError('Cannot link missing person or idea');
    }
    final index = _personIdeaLinks.indexWhere((value) =>
      value.personId == link.personId && value.ideaId == link.ideaId);
    if (index >= 0) {
      _personIdeaLinks[index] = link;
    } else {
      _personIdeaLinks.add(link);
    }
  }

  @override
  Future<void> deletePersonIdeaLink(String personId, String ideaId) async {
    _personIdeaLinks.removeWhere((link) => link.personId == personId && link.ideaId == ideaId);
  }
}
