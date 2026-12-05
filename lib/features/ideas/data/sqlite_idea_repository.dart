import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/circle/domain/person_problem_link.dart';
import 'package:idearadar/features/circle/domain/person_question_link.dart';
import 'package:idearadar/features/circle/domain/person_idea_link.dart';
import 'package:idearadar/features/ideas/data/idea_database.dart';
import 'package:idearadar/features/ideas/data/idea_repository.dart';
import 'package:idearadar/features/ideas/domain/idea.dart';
import 'package:idearadar/features/ideas/domain/idea_assumption.dart';
import 'package:idearadar/features/ideas/domain/idea_evaluation.dart';
import 'package:idearadar/features/ideas/domain/idea_note.dart';
import 'package:idearadar/features/ideas/domain/idea_source.dart';
import 'package:idearadar/features/ideas/domain/idea_status.dart';
import 'package:idearadar/features/problems/domain/problem.dart';
import 'package:idearadar/features/problems/domain/problem_idea_link.dart';
import 'package:idearadar/features/problems/domain/problem_question_link.dart';
import 'package:idearadar/features/questions/domain/question.dart';
import 'package:idearadar/features/questions/domain/question_idea_link.dart';
import 'package:sqflite/sqflite.dart';

class SqliteIdeaRepository implements IdeaRepository {
  SqliteIdeaRepository(this._ideaDatabase);

  final IdeaDatabase _ideaDatabase;

  @override
  Future<void> initialize() {
    return _ideaDatabase.initialize();
  }

  @override
  Future<List<Idea>> getIdeas() async {
    final database = await _ideaDatabase.database;
    final records = await database.query(
      IdeaDatabase.ideasTable,
      orderBy: 'updated_at DESC',
    );

    return records.map(_ideaFromMap).toList(growable: false);
  }

  @override
  Future<void> addIdea(Idea idea) async {
    final database = await _ideaDatabase.database;
    await database.insert(
      IdeaDatabase.ideasTable,
      _ideaToMap(idea),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateIdea(Idea idea) async {
    final database = await _ideaDatabase.database;
    final updatedRows = await database.update(
      IdeaDatabase.ideasTable,
      _ideaToMap(idea),
      where: 'id = ?',
      whereArgs: [idea.id],
    );

    if (updatedRows != 1) {
      throw StateError('Idea not found: ${idea.id}');
    }
  }

  @override
  Future<void> deleteIdea(String ideaId) async {
    final database = await _ideaDatabase.database;
    final deletedRows = await database.delete(
      IdeaDatabase.ideasTable,
      where: 'id = ?',
      whereArgs: [ideaId],
    );

    if (deletedRows != 1) {
      throw StateError('Idea not found: $ideaId');
    }
  }

  @override
  Future<List<IdeaNote>> getNotes(String ideaId) async {
    final database = await _ideaDatabase.database;
    final records = await database.query(
      IdeaDatabase.notesTable,
      where: 'idea_id = ?',
      whereArgs: [ideaId],
      orderBy: 'updated_at DESC',
    );
    return records.map(_noteFromMap).toList(growable: false);
  }

  @override
  Future<void> addNote(IdeaNote note) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.notesTable, _noteToMap(note));
  }

  @override
  Future<void> updateNote(IdeaNote note) async {
    final database = await _ideaDatabase.database;
    final updatedRows = await database.update(
      IdeaDatabase.notesTable,
      _noteToMap(note),
      where: 'id = ?',
      whereArgs: [note.id],
    );
    if (updatedRows != 1) {
      throw StateError('Note not found: ${note.id}');
    }
  }

  @override
  Future<void> deleteNote(String noteId) async {
    final database = await _ideaDatabase.database;
    final deletedRows = await database.delete(
      IdeaDatabase.notesTable,
      where: 'id = ?',
      whereArgs: [noteId],
    );
    if (deletedRows != 1) {
      throw StateError('Note not found: $noteId');
    }
  }

  @override
  Future<List<IdeaSource>> getSources(String ideaId) async {
    final database = await _ideaDatabase.database;
    final records = await database.query(
      IdeaDatabase.sourcesTable,
      where: 'idea_id = ?',
      whereArgs: [ideaId],
      orderBy: 'accessed_at DESC',
    );
    return records.map(_sourceFromMap).toList(growable: false);
  }

  @override
  Future<void> addSource(IdeaSource source) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.sourcesTable, _sourceToMap(source));
  }

  @override
  Future<void> updateSource(IdeaSource source) async {
    final database = await _ideaDatabase.database;
    final updatedRows = await database.update(
      IdeaDatabase.sourcesTable,
      _sourceToMap(source),
      where: 'id = ?',
      whereArgs: [source.id],
    );
    if (updatedRows != 1) {
      throw StateError('Source not found: ${source.id}');
    }
  }

  @override
  Future<void> deleteSource(String sourceId) async {
    final database = await _ideaDatabase.database;
    final deletedRows = await database.delete(
      IdeaDatabase.sourcesTable,
      where: 'id = ?',
      whereArgs: [sourceId],
    );
    if (deletedRows != 1) {
      throw StateError('Source not found: $sourceId');
    }
  }

  @override
  Future<List<IdeaAssumption>> getAssumptions(String ideaId) async {
    final database = await _ideaDatabase.database;
    final records = await database.query(
      IdeaDatabase.assumptionsTable,
      where: 'idea_id = ?',
      whereArgs: [ideaId],
      orderBy: 'is_critical DESC, rowid ASC',
    );
    return records.map(_assumptionFromMap).toList(growable: false);
  }

  @override
  Future<void> addAssumption(IdeaAssumption assumption) async {
    final database = await _ideaDatabase.database;
    await database.insert(
      IdeaDatabase.assumptionsTable,
      _assumptionToMap(assumption),
    );
  }

  @override
  Future<void> updateAssumption(IdeaAssumption assumption) async {
    final database = await _ideaDatabase.database;
    final updatedRows = await database.update(
      IdeaDatabase.assumptionsTable,
      _assumptionToMap(assumption),
      where: 'id = ?',
      whereArgs: [assumption.id],
    );
    if (updatedRows != 1) {
      throw StateError('Assumption not found: ${assumption.id}');
    }
  }

  @override
  Future<void> deleteAssumption(String assumptionId) async {
    final database = await _ideaDatabase.database;
    final deletedRows = await database.delete(
      IdeaDatabase.assumptionsTable,
      where: 'id = ?',
      whereArgs: [assumptionId],
    );
    if (deletedRows != 1) {
      throw StateError('Assumption not found: $assumptionId');
    }
  }

  @override
  Future<List<Question>> getQuestions() async {
    final database = await _ideaDatabase.database;
    final records = await database.query(
      IdeaDatabase.questionsTable,
      orderBy: 'updated_at DESC',
    );
    return records.map(_questionFromMap).toList(growable: false);
  }

  @override
  Future<void> addQuestion(Question question) async {
    final database = await _ideaDatabase.database;
    await database.insert(
      IdeaDatabase.questionsTable,
      _questionToMap(question),
    );
  }

  @override
  Future<void> updateQuestion(Question question) async {
    final database = await _ideaDatabase.database;
    final updatedRows = await database.update(
      IdeaDatabase.questionsTable,
      _questionToMap(question),
      where: 'id = ?',
      whereArgs: [question.id],
    );
    if (updatedRows != 1) {
      throw StateError('Question not found: ${question.id}');
    }
  }

  @override
  Future<void> deleteQuestion(String questionId) async {
    final database = await _ideaDatabase.database;
    final deletedRows = await database.delete(
      IdeaDatabase.questionsTable,
      where: 'id = ?',
      whereArgs: [questionId],
    );
    if (deletedRows != 1) {
      throw StateError('Question not found: $questionId');
    }
  }

  @override
  Future<List<QuestionIdeaLink>> getQuestionIdeaLinks({
    String? questionId,
    String? ideaId,
  }) async {
    final database = await _ideaDatabase.database;
    final where = <String>[];
    final args = <Object?>[];
    if (questionId != null) {
      where.add('question_id = ?');
      args.add(questionId);
    }
    if (ideaId != null) {
      where.add('idea_id = ?');
      args.add(ideaId);
    }
    final records = await database.query(
      IdeaDatabase.questionIdeaLinksTable,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
    );
    return records.map(_questionIdeaLinkFromMap).toList(growable: false);
  }

  @override
  Future<void> addQuestionIdeaLink(QuestionIdeaLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(
      IdeaDatabase.questionIdeaLinksTable,
      _questionIdeaLinkToMap(link),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteQuestionIdeaLink(String questionId, String ideaId) async {
    final database = await _ideaDatabase.database;
    await database.delete(
      IdeaDatabase.questionIdeaLinksTable,
      where: 'question_id = ? AND idea_id = ?',
      whereArgs: [questionId, ideaId],
    );
  }

  @override
  Future<List<Problem>> getProblems() async {
    final database = await _ideaDatabase.database;
    final records = await database.query(
      IdeaDatabase.problemsTable,
      orderBy: 'updated_at DESC',
    );
    return records.map(_problemFromMap).toList(growable: false);
  }

  @override
  Future<void> addProblem(Problem problem) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.problemsTable, _problemToMap(problem));
  }

  @override
  Future<void> updateProblem(Problem problem) async {
    final database = await _ideaDatabase.database;
    final updatedRows = await database.update(
      IdeaDatabase.problemsTable,
      _problemToMap(problem),
      where: 'id = ?',
      whereArgs: [problem.id],
    );
    if (updatedRows != 1) {
      throw StateError('Problem not found: ${problem.id}');
    }
  }

  @override
  Future<void> deleteProblem(String problemId) async {
    final database = await _ideaDatabase.database;
    final deletedRows = await database.delete(
      IdeaDatabase.problemsTable,
      where: 'id = ?',
      whereArgs: [problemId],
    );
    if (deletedRows != 1) {
      throw StateError('Problem not found: $problemId');
    }
  }

  @override
  Future<List<ProblemIdeaLink>> getProblemIdeaLinks({
    String? problemId,
    String? ideaId,
  }) async {
    final database = await _ideaDatabase.database;
    final where = <String>[];
    final args = <Object?>[];
    if (problemId != null) {
      where.add('problem_id = ?');
      args.add(problemId);
    }
    if (ideaId != null) {
      where.add('idea_id = ?');
      args.add(ideaId);
    }
    final records = await database.query(
      IdeaDatabase.problemIdeaLinksTable,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
    );
    return records.map(_problemIdeaLinkFromMap).toList(growable: false);
  }

  @override
  Future<void> addProblemIdeaLink(ProblemIdeaLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(
      IdeaDatabase.problemIdeaLinksTable,
      _problemIdeaLinkToMap(link),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProblemIdeaLink(String problemId, String ideaId) async {
    final database = await _ideaDatabase.database;
    await database.delete(
      IdeaDatabase.problemIdeaLinksTable,
      where: 'problem_id = ? AND idea_id = ?',
      whereArgs: [problemId, ideaId],
    );
  }

  @override
  Future<List<ProblemQuestionLink>> getProblemQuestionLinks({
    String? problemId,
    String? questionId,
  }) async {
    final database = await _ideaDatabase.database;
    final where = <String>[];
    final args = <Object?>[];
    if (problemId != null) {
      where.add('problem_id = ?');
      args.add(problemId);
    }
    if (questionId != null) {
      where.add('question_id = ?');
      args.add(questionId);
    }
    final records = await database.query(
      IdeaDatabase.problemQuestionLinksTable,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
    );
    return records.map(_problemQuestionLinkFromMap).toList(growable: false);
  }

  @override
  Future<void> addProblemQuestionLink(ProblemQuestionLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(
      IdeaDatabase.problemQuestionLinksTable,
      _problemQuestionLinkToMap(link),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProblemQuestionLink(
    String problemId,
    String questionId,
  ) async {
    final database = await _ideaDatabase.database;
    await database.delete(
      IdeaDatabase.problemQuestionLinksTable,
      where: 'problem_id = ? AND question_id = ?',
      whereArgs: [problemId, questionId],
    );
  }

  Map<String, Object?> _problemToMap(Problem problem) {
    return {
      'id': problem.id,
      'title': problem.title,
      'description': problem.description,
      'affected_users': problem.affectedUsers,
      'frequency': problem.frequency,
      'severity': problem.severity,
      'current_workaround': problem.currentWorkaround,
      'evidence': problem.evidence,
      'status': problem.status.name,
      'created_at': problem.createdAt.toIso8601String(),
      'updated_at': problem.updatedAt.toIso8601String(),
    };
  }

  Problem _problemFromMap(Map<String, Object?> map) {
    return Problem(
      id: map['id']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      affectedUsers: map['affected_users']! as String,
      frequency: map['frequency']! as String,
      severity: map['severity']! as String,
      currentWorkaround: map['current_workaround']! as String,
      evidence: map['evidence']! as String,
      status: ProblemStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => ProblemStatus.observed,
      ),
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }

  Map<String, Object?> _problemIdeaLinkToMap(ProblemIdeaLink link) {
    return {
      'problem_id': link.problemId,
      'idea_id': link.ideaId,
      'relation_type': link.relationType.name,
      'created_at': link.createdAt.toIso8601String(),
    };
  }

  ProblemIdeaLink _problemIdeaLinkFromMap(Map<String, Object?> map) {
    return ProblemIdeaLink(
      problemId: map['problem_id']! as String,
      ideaId: map['idea_id']! as String,
      relationType: ProblemIdeaRelationType.values.firstWhere(
        (type) => type.name == map['relation_type'],
        orElse: () => ProblemIdeaRelationType.related,
      ),
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  Map<String, Object?> _problemQuestionLinkToMap(ProblemQuestionLink link) {
    return {
      'problem_id': link.problemId,
      'question_id': link.questionId,
      'relation_type': link.relationType.name,
      'created_at': link.createdAt.toIso8601String(),
    };
  }

  ProblemQuestionLink _problemQuestionLinkFromMap(Map<String, Object?> map) {
    return ProblemQuestionLink(
      problemId: map['problem_id']! as String,
      questionId: map['question_id']! as String,
      relationType: ProblemQuestionRelationType.values.firstWhere(
        (type) => type.name == map['relation_type'],
        orElse: () => ProblemQuestionRelationType.related,
      ),
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  Map<String, Object?> _questionToMap(Question question) {
    return {
      'id': question.id,
      'title': question.title,
      'details': question.details,
      'answer': question.answer,
      'status': question.status.name,
      'created_at': question.createdAt.toIso8601String(),
      'updated_at': question.updatedAt.toIso8601String(),
      'answered_at': question.answeredAt?.toIso8601String(),
    };
  }

  Question _questionFromMap(Map<String, Object?> map) {
    return Question(
      id: map['id']! as String,
      title: map['title']! as String,
      details: map['details']! as String,
      answer: map['answer']! as String,
      status: QuestionStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => QuestionStatus.open,
      ),
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
      answeredAt: _optionalDate(map['answered_at']),
    );
  }

  Map<String, Object?> _questionIdeaLinkToMap(QuestionIdeaLink link) {
    return {
      'question_id': link.questionId,
      'idea_id': link.ideaId,
      'relation_type': link.relationType.name,
      'created_at': link.createdAt.toIso8601String(),
    };
  }

  QuestionIdeaLink _questionIdeaLinkFromMap(Map<String, Object?> map) {
    return QuestionIdeaLink(
      questionId: map['question_id']! as String,
      ideaId: map['idea_id']! as String,
      relationType: QuestionIdeaRelationType.values.firstWhere(
        (type) => type.name == map['relation_type'],
        orElse: () => QuestionIdeaRelationType.related,
      ),
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  Map<String, Object?> _assumptionToMap(IdeaAssumption assumption) {
    return {
      'id': assumption.id,
      'idea_id': assumption.ideaId,
      'title': assumption.title,
      'assumption_type': assumption.type.name,
      'confidence': assumption.confidence.name,
      'evidence_count': assumption.evidenceCount,
      'next_experiment': assumption.nextExperiment,
      'is_critical': assumption.isCritical ? 1 : 0,
    };
  }

  IdeaAssumption _assumptionFromMap(Map<String, Object?> map) {
    return IdeaAssumption(
      id: map['id']! as String,
      ideaId: map['idea_id']! as String,
      title: map['title']! as String,
      type: IdeaAssumptionType.values.firstWhere(
        (type) => type.name == map['assumption_type'],
        orElse: () => IdeaAssumptionType.custom,
      ),
      confidence: AssumptionConfidence.values.firstWhere(
        (confidence) => confidence.name == map['confidence'],
        orElse: () => AssumptionConfidence.untested,
      ),
      evidenceCount: map['evidence_count']! as int,
      nextExperiment: map['next_experiment'] as String?,
      isCritical: (map['is_critical']! as int) == 1,
    );
  }

  Map<String, Object?> _sourceToMap(IdeaSource source) {
    return {
      'id': source.id,
      'idea_id': source.ideaId,
      'title': source.title,
      'url': source.url,
      'source_type': source.sourceType.name,
      'note': source.note,
      'accessed_at': source.accessedAt.toIso8601String(),
      'created_at': source.createdAt.toIso8601String(),
    };
  }

  IdeaSource _sourceFromMap(Map<String, Object?> map) {
    return IdeaSource(
      id: map['id']! as String,
      ideaId: map['idea_id']! as String,
      title: map['title']! as String,
      url: map['url']! as String,
      sourceType: IdeaSourceType.values.firstWhere(
        (type) => type.name == map['source_type'],
        orElse: () => IdeaSourceType.other,
      ),
      note: map['note']! as String,
      accessedAt: DateTime.parse(map['accessed_at']! as String),
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  Map<String, Object?> _noteToMap(IdeaNote note) {
    return {
      'id': note.id,
      'idea_id': note.ideaId,
      'content': note.content,
      'created_at': note.createdAt.toIso8601String(),
      'updated_at': note.updatedAt.toIso8601String(),
    };
  }

  IdeaNote _noteFromMap(Map<String, Object?> map) {
    return IdeaNote(
      id: map['id']! as String,
      ideaId: map['idea_id']! as String,
      content: map['content']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }

  Map<String, Object?> _ideaToMap(Idea idea) {
    final evaluation = idea.evaluation;

    return {
      'id': idea.id,
      'title': idea.title,
      'summary': idea.summary,
      'problem': idea.problem,
      'solution': idea.solution,
      'domain': idea.domain,
      'target_users': idea.targetUsers,
      'paying_customer': idea.payingCustomer,
      'status': idea.status.name,
      'problem_score': evaluation?.problemScore,
      'market_score': evaluation?.marketScore,
      'demand_score': evaluation?.demandScore,
      'competition_score': evaluation?.competitionScore,
      'data_access_score': evaluation?.dataAccessScore,
      'technical_feasibility_score': evaluation?.technicalFeasibilityScore,
      'monetization_score': evaluation?.monetizationScore,
      'first_client_score': evaluation?.firstClientScore,
      'evaluation_rationale': evaluation?.rationale,
      'created_at': idea.createdAt.toIso8601String(),
      'updated_at': idea.updatedAt.toIso8601String(),
      'next_review_at': idea.nextReviewAt?.toIso8601String(),
      'archived_at': idea.archivedAt?.toIso8601String(),
    };
  }

  Idea _ideaFromMap(Map<String, Object?> map) {
    return Idea(
      id: map['id']! as String,
      title: map['title']! as String,
      summary: map['summary']! as String,
      problem: map['problem']! as String,
      solution: map['solution']! as String,
      domain: map['domain']! as String,
      targetUsers: map['target_users']! as String,
      payingCustomer: map['paying_customer']! as String,
      status: _statusFromName(map['status']! as String),
      evaluation: _evaluationFromMap(map),
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
      nextReviewAt: _optionalDate(map['next_review_at']),
      archivedAt: _optionalDate(map['archived_at']),
    );
  }

  IdeaEvaluation? _evaluationFromMap(Map<String, Object?> map) {
    final problemScore = map['problem_score'] as int?;
    if (problemScore == null) {
      return null;
    }

    return IdeaEvaluation(
      problemScore: problemScore,
      marketScore: map['market_score']! as int,
      demandScore: map['demand_score']! as int,
      competitionScore: map['competition_score']! as int,
      dataAccessScore: map['data_access_score']! as int,
      technicalFeasibilityScore: map['technical_feasibility_score']! as int,
      monetizationScore: map['monetization_score']! as int,
      firstClientScore: map['first_client_score']! as int,
      rationale: map['evaluation_rationale'] as String? ?? '',
    );
  }

  IdeaStatus _statusFromName(String name) {
    return IdeaStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => IdeaStatus.newIdea,
    );
  }

  DateTime? _optionalDate(Object? value) {
    return value == null ? null : DateTime.parse(value as String);
  }

  @override
  Future<List<Person>> getPeople() async {
    final database = await _ideaDatabase.database;
    final rows = await database.query(IdeaDatabase.peopleTable, orderBy: 'name COLLATE NOCASE, id');
    return rows.map((row) => Person(
      id: row['id']! as String,
      name: row['name']! as String,
      occupation: row['occupation']! as String,
      domain: row['domain']! as String,
      locality: row['locality']! as String,
      howMet: row['how_met']! as String,
      interests: row['interests']! as String,
      skills: row['skills']! as String,
      phone: row['phone']! as String,
      email: row['email']! as String,
      notes: row['notes']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
      updatedAt: DateTime.parse(row['updated_at']! as String),
    )).toList(growable: false);
  }

  Map<String, Object?> _personToMap(Person value) {
    if (value.id.trim().isEmpty || value.name.trim().isEmpty) {
      throw ArgumentError('ID and name must not be empty');
    }
    return {
      'id': value.id,
      'name': value.name,
      'occupation': value.occupation,
      'domain': value.domain,
      'locality': value.locality,
      'how_met': value.howMet,
      'interests': value.interests,
      'skills': value.skills,
      'phone': value.phone,
      'email': value.email,
      'notes': value.notes,
      'created_at': value.createdAt.toIso8601String(),
      'updated_at': value.updatedAt.toIso8601String(),
    };
  }

  @override
  Future<void> addPerson(Person value) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.peopleTable, _personToMap(value));
  }

  @override
  Future<void> updatePerson(Person value) async {
    final database = await _ideaDatabase.database;
    final count = await database.update(IdeaDatabase.peopleTable, _personToMap(value), where: 'id = ?', whereArgs: [value.id]);
    if (count != 1) throw StateError('Person not found: ${value.id}');
  }

  @override
  Future<void> deletePerson(String id) async {
    final database = await _ideaDatabase.database;
    final count = await database.delete(IdeaDatabase.peopleTable, where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Person not found: $id');
  }

  @override
  Future<List<Circle>> getCircles() async {
    final database = await _ideaDatabase.database;
    final rows = await database.query(IdeaDatabase.circlesTable, orderBy: 'name COLLATE NOCASE, id');
    return rows.map((row) => Circle(
      id: row['id']! as String,
      name: row['name']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
      updatedAt: DateTime.parse(row['updated_at']! as String),
    )).toList(growable: false);
  }

  Map<String, Object?> _circleToMap(Circle value) {
    if (value.id.trim().isEmpty || value.name.trim().isEmpty) {
      throw ArgumentError('ID and name must not be empty');
    }
    return {
      'id': value.id,
      'name': value.name,
      'created_at': value.createdAt.toIso8601String(),
      'updated_at': value.updatedAt.toIso8601String(),
    };
  }

  @override
  Future<void> addCircle(Circle value) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.circlesTable, _circleToMap(value));
  }

  @override
  Future<void> updateCircle(Circle value) async {
    final database = await _ideaDatabase.database;
    final count = await database.update(IdeaDatabase.circlesTable, _circleToMap(value), where: 'id = ?', whereArgs: [value.id]);
    if (count != 1) throw StateError('Circle not found: ${value.id}');
  }

  @override
  Future<void> deleteCircle(String id) async {
    final database = await _ideaDatabase.database;
    final count = await database.delete(IdeaDatabase.circlesTable, where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Circle not found: $id');
  }

  @override
  Future<List<PersonCircleLink>> getPersonCircleLinks({String? personId, String? circleId}) async {
    final database = await _ideaDatabase.database;
    final filters = <String>[];
    final args = <Object?>[];
    if (personId != null) {
      filters.add('person_id = ?');
      args.add(personId);
    }
    if (circleId != null) {
      filters.add('circle_id = ?');
      args.add(circleId);
    }
    final rows = await database.query(
      IdeaDatabase.personCircleLinksTable,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'person_id, circle_id',
    );
    return rows.map((row) => PersonCircleLink(
      personId: row['person_id']! as String,
      circleId: row['circle_id']! as String,
    )).toList(growable: false);
  }

  @override
  Future<void> addPersonCircleLink(PersonCircleLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.personCircleLinksTable, {
      'person_id': link.personId,
      'circle_id': link.circleId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<void> deletePersonCircleLink(String personId, String circleId) async {
    final database = await _ideaDatabase.database;
    await database.delete(IdeaDatabase.personCircleLinksTable, where: 'person_id = ? AND circle_id = ?', whereArgs: [personId, circleId]);
  }

  @override
  Future<List<PersonProblemLink>> getPersonProblemLinks({String? personId, String? problemId}) async {
    final database = await _ideaDatabase.database;
    final filters = <String>[];
    final args = <Object?>[];
    if (personId != null) {
      filters.add('person_id = ?');
      args.add(personId);
    }
    if (problemId != null) {
      filters.add('problem_id = ?');
      args.add(problemId);
    }
    final rows = await database.query(
      IdeaDatabase.personProblemLinksTable,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC, person_id, problem_id',
    );
    return rows.map((row) => PersonProblemLink(
      personId: row['person_id']! as String,
      problemId: row['problem_id']! as String,
      context: row['context']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
    )).toList(growable: false);
  }

  @override
  Future<void> addPersonProblemLink(PersonProblemLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.personProblemLinksTable, {
      'person_id': link.personId,
      'problem_id': link.problemId,
      'context': link.context,
      'created_at': link.createdAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> deletePersonProblemLink(String personId, String problemId) async {
    final database = await _ideaDatabase.database;
    await database.delete(IdeaDatabase.personProblemLinksTable, where: 'person_id = ? AND problem_id = ?', whereArgs: [personId, problemId]);
  }

  @override
  Future<List<PersonQuestionLink>> getPersonQuestionLinks({String? personId, String? questionId}) async {
    final database = await _ideaDatabase.database;
    final filters = <String>[];
    final args = <Object?>[];
    if (personId != null) {
      filters.add('person_id = ?');
      args.add(personId);
    }
    if (questionId != null) {
      filters.add('question_id = ?');
      args.add(questionId);
    }
    final rows = await database.query(
      IdeaDatabase.personQuestionLinksTable,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC, person_id, question_id',
    );
    return rows.map((row) => PersonQuestionLink(
      personId: row['person_id']! as String,
      questionId: row['question_id']! as String,
      context: row['context']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
    )).toList(growable: false);
  }

  @override
  Future<void> addPersonQuestionLink(PersonQuestionLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.personQuestionLinksTable, {
      'person_id': link.personId,
      'question_id': link.questionId,
      'context': link.context,
      'created_at': link.createdAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> deletePersonQuestionLink(String personId, String questionId) async {
    final database = await _ideaDatabase.database;
    await database.delete(IdeaDatabase.personQuestionLinksTable, where: 'person_id = ? AND question_id = ?', whereArgs: [personId, questionId]);
  }

  @override
  Future<List<PersonIdeaLink>> getPersonIdeaLinks({String? personId, String? ideaId}) async {
    final database = await _ideaDatabase.database;
    final filters = <String>[];
    final args = <Object?>[];
    if (personId != null) {
      filters.add('person_id = ?');
      args.add(personId);
    }
    if (ideaId != null) {
      filters.add('idea_id = ?');
      args.add(ideaId);
    }
    final rows = await database.query(
      IdeaDatabase.personIdeaLinksTable,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC, person_id, idea_id',
    );
    return rows.map((row) => PersonIdeaLink(
      personId: row['person_id']! as String,
      ideaId: row['idea_id']! as String,
      context: row['context']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
    )).toList(growable: false);
  }

  @override
  Future<void> addPersonIdeaLink(PersonIdeaLink link) async {
    final database = await _ideaDatabase.database;
    await database.insert(IdeaDatabase.personIdeaLinksTable, {
      'person_id': link.personId,
      'idea_id': link.ideaId,
      'context': link.context,
      'created_at': link.createdAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> deletePersonIdeaLink(String personId, String ideaId) async {
    final database = await _ideaDatabase.database;
    await database.delete(IdeaDatabase.personIdeaLinksTable, where: 'person_id = ? AND idea_id = ?', whereArgs: [personId, ideaId]);
  }
}
