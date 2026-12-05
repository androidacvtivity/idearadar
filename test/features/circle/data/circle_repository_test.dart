import 'package:flutter_test/flutter_test.dart';
import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/circle/domain/person_problem_link.dart';
import 'package:idearadar/features/circle/domain/person_question_link.dart';
import 'package:idearadar/features/circle/domain/person_idea_link.dart';
import 'package:idearadar/features/ideas/data/in_memory_idea_repository.dart';
import 'package:idearadar/features/ideas/domain/idea.dart';
import 'package:idearadar/features/problems/domain/problem.dart';
import 'package:idearadar/features/questions/domain/question.dart';

void main() {
  final now = DateTime.utc(2026, 12, 5);
  late InMemoryIdeaRepository repo;
  final person = Person(id: 'p1', name: 'Demo', createdAt: now, updatedAt: now);
  final circle = Circle(id: 'c1', name: 'Friends', createdAt: now, updatedAt: now);
  final idea = Idea(id: 'i1', title: 'Idea', createdAt: now, updatedAt: now);
  final problem = Problem(id: 'pr1', title: 'Problem', createdAt: now, updatedAt: now);
  final question = Question(id: 'q1', title: 'Question', createdAt: now, updatedAt: now);

  setUp(() async {
    repo = InMemoryIdeaRepository();
    await repo.addPerson(person);
    await repo.addCircle(circle);
    await repo.addIdea(idea);
    await repo.addProblem(problem);
    await repo.addQuestion(question);
  });

  Future<void> linkAll() async {
    await repo.addPersonCircleLink(const PersonCircleLink(personId: 'p1', circleId: 'c1'));
    await repo.addPersonIdeaLink(PersonIdeaLink(personId: 'p1', ideaId: 'i1', createdAt: now));
    await repo.addPersonProblemLink(PersonProblemLink(personId: 'p1', problemId: 'pr1', createdAt: now));
    await repo.addPersonQuestionLink(PersonQuestionLink(personId: 'p1', questionId: 'q1', createdAt: now));
  }

  test('person and circle CRUD preserve IDs and reject duplicates', () async {
    await repo.updatePerson(person.copyWith(name: 'New name'));
    await repo.updateCircle(circle.copyWith(name: 'Colleagues'));
    expect((await repo.getPeople()).single.name, 'New name');
    expect((await repo.getCircles()).single.name, 'Colleagues');
    await expectLater(repo.addPerson(person), throwsStateError);
    await expectLater(repo.addCircle(circle), throwsStateError);
    await repo.deletePerson('p1');
    await repo.deleteCircle('c1');
    expect(await repo.getPeople(), isEmpty);
    expect(await repo.getCircles(), isEmpty);
  });

  test('multiple circles and duplicate membership are handled', () async {
    await repo.addCircle(Circle(id: 'c2', name: 'Work', createdAt: now, updatedAt: now));
    const membership = PersonCircleLink(personId: 'p1', circleId: 'c1');
    await repo.addPersonCircleLink(membership);
    await repo.addPersonCircleLink(membership);
    await repo.addPersonCircleLink(const PersonCircleLink(personId: 'p1', circleId: 'c2'));
    expect(await repo.getPersonCircleLinks(personId: 'p1'), hasLength(2));
    expect(await repo.getPersonCircleLinks(circleId: 'c1'), hasLength(1));
    await repo.deleteCircle('c1');
    expect(await repo.getPersonCircleLinks(personId: 'p1'), hasLength(1));
    expect(await repo.getPeople(), hasLength(1));
  });

  test('deleting person removes only relationships', () async {
    await linkAll();
    await repo.deletePerson('p1');
    expect(await repo.getPersonCircleLinks(), isEmpty);
    expect(await repo.getPersonIdeaLinks(), isEmpty);
    expect(await repo.getPersonProblemLinks(), isEmpty);
    expect(await repo.getPersonQuestionLinks(), isEmpty);
    expect(await repo.getCircles(), hasLength(1));
    expect(await repo.getIdeas(), hasLength(1));
    expect(await repo.getProblems(), hasLength(1));
    expect(await repo.getQuestions(), hasLength(1));
  });

  test('deleting linked targets preserves person', () async {
    await linkAll();
    await repo.deleteIdea('i1');
    await repo.deleteProblem('pr1');
    await repo.deleteQuestion('q1');
    expect(await repo.getPersonIdeaLinks(), isEmpty);
    expect(await repo.getPersonProblemLinks(), isEmpty);
    expect(await repo.getPersonQuestionLinks(), isEmpty);
    expect(await repo.getPeople(), hasLength(1));
  });

  test('relationship updates context, filters and unlinks', () async {
    await linkAll();
    await repo.addPersonIdeaLink(PersonIdeaLink(personId: 'p1', ideaId: 'i1', createdAt: now, context: 'Updated'));
    final links = await repo.getPersonIdeaLinks(personId: 'p1', ideaId: 'i1');
    expect(links.single.context, 'Updated');
    expect(await repo.getPersonIdeaLinks(ideaId: 'missing'), isEmpty);
    await repo.deletePersonIdeaLink('p1', 'i1');
    expect(await repo.getPersonIdeaLinks(), isEmpty);
    expect(await repo.getIdeas(), hasLength(1));
  });

  test('cannot link missing endpoints', () async {
    await expectLater(repo.addPersonCircleLink(const PersonCircleLink(personId: 'missing', circleId: 'c1')), throwsStateError);
    await expectLater(repo.addPersonIdeaLink(PersonIdeaLink(personId: 'p1', ideaId: 'missing', createdAt: now)), throwsStateError);
    expect(await repo.getPersonCircleLinks(), isEmpty);
    expect(await repo.getPersonIdeaLinks(), isEmpty);
  });
}
