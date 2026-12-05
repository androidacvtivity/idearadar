import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idearadar/app/idea_radar_app.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/ideas/data/in_memory_idea_repository.dart';

Future<void> openCircle(WidgetTester tester, InMemoryIdeaRepository repository) async {
  await tester.pumpWidget(IdeaRadarApp(repository: repository));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('my_circle_tab')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('My Circle validates and saves a new person', (tester) async {
    final repository = InMemoryIdeaRepository();
    await openCircle(tester, repository);
    await tester.tap(find.byKey(const Key('new_person_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save_person_button')));
    await tester.pumpAndSettle();
    expect(await repository.getPeople(), isEmpty);
    await tester.enterText(find.byKey(const Key('person_name_field')), 'Demo person');
    await tester.tap(find.byKey(const Key('save_person_button')));
    await tester.pumpAndSettle();
    expect((await repository.getPeople()).single.name, 'Demo person');
    expect(find.text('Demo person'), findsOneWidget);
  });

  testWidgets('My Circle filters people by circle and search', (tester) async {
    final repository = InMemoryIdeaRepository();
    final now = DateTime.utc(2026, 12, 5);
    await repository.addPerson(Person(id: 'p1', name: 'Alex Demo', createdAt: now, updatedAt: now));
    await repository.addPerson(Person(id: 'p2', name: 'Emma Demo', createdAt: now, updatedAt: now));
    await repository.addCircle(Circle(id: 'c1', name: 'Work', createdAt: now, updatedAt: now));
    await repository.addPersonCircleLink(const PersonCircleLink(personId: 'p1', circleId: 'c1'));
    await openCircle(tester, repository);
    await tester.tap(find.byKey(const Key('circle_filter_c1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('circle_person_p1')), findsOneWidget);
    expect(find.byKey(const Key('circle_person_p2')), findsNothing);
    await tester.tap(find.byKey(const Key('circle_filter_c1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('circle_search_field')), 'Emma');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('circle_person_p1')), findsNothing);
    expect(find.byKey(const Key('circle_person_p2')), findsOneWidget);
  });

  testWidgets('Person details can assign circle membership', (tester) async {
    final repository = InMemoryIdeaRepository();
    final now = DateTime.utc(2026, 12, 5);
    await repository.addPerson(Person(id: 'p1', name: 'Demo person', createdAt: now, updatedAt: now));
    await repository.addCircle(Circle(id: 'c1', name: 'Friends', createdAt: now, updatedAt: now));
    await openCircle(tester, repository);
    await tester.tap(find.byKey(const Key('circle_person_p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('person_membership_c1')));
    await tester.pumpAndSettle();
    expect((await repository.getPersonCircleLinks(personId: 'p1')).single.circleId, 'c1');
    await tester.tap(find.byKey(const Key('person_membership_c1')));
    await tester.pumpAndSettle();
    expect(await repository.getPersonCircleLinks(personId: 'p1'), isEmpty);
  });
}
