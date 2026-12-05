import 'package:flutter_test/flutter_test.dart';
import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/circle/domain/person_problem_link.dart';
import 'package:idearadar/features/circle/domain/person_question_link.dart';
import 'package:idearadar/features/circle/domain/person_idea_link.dart';

void main() {
  final now = DateTime.utc(2026, 12, 5);

  test('Person editing preserves identity and creation date', () {
    final person = Person(
      id: 'p1', name: 'Demo', createdAt: now, updatedAt: now,
      notes: 'Example',
    );
    final later = now.add(const Duration(days: 1));
    final edited = person.copyWith(name: 'Edited', notes: '', updatedAt: later);
    expect(edited.id, person.id);
    expect(edited.createdAt, now);
    expect(edited.updatedAt, later);
    expect(edited.name, 'Edited');
    expect(edited.notes, isEmpty);
    expect(person.notes, 'Example');
  });

  test('Circle editing preserves identity', () {
    final circle = Circle(id: 'c1', name: 'Friends', createdAt: now, updatedAt: now);
    expect(circle.copyWith(name: 'Colleagues').id, 'c1');
    expect(circle.copyWith(name: 'Colleagues').name, 'Colleagues');
    expect(circle.name, 'Friends');
  });

  test('A person can belong to multiple circles', () {
    const links = [
      PersonCircleLink(personId: 'p1', circleId: 'c1'),
      PersonCircleLink(personId: 'p1', circleId: 'c2'),
    ];
    expect(links.map((link) => link.circleId).toSet(), {'c1', 'c2'});
    expect(links.every((link) => link.personId == 'p1'), isTrue);
  });

  test('Person links preserve target and optional context', () {
    final problem = PersonProblemLink(personId: 'p1', problemId: 'pr1', createdAt: now);
    final question = PersonQuestionLink(personId: 'p1', questionId: 'q1', createdAt: now);
    final idea = PersonIdeaLink(personId: 'p1', ideaId: 'i1', createdAt: now, context: 'Demo');
    expect(problem.problemId, 'pr1');
    expect(question.questionId, 'q1');
    expect(idea.ideaId, 'i1');
    expect(idea.context, 'Demo');
    expect(problem.context, isEmpty);
  });
}
