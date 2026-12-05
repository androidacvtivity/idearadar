import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/circle/domain/person_problem_link.dart';
import 'package:idearadar/features/circle/domain/person_question_link.dart';
import 'package:idearadar/features/circle/domain/person_idea_link.dart';

abstract interface class CircleRepository {
  Future<List<Person>> getPeople();
  Future<void> addPerson(Person value);
  Future<void> updatePerson(Person value);
  Future<void> deletePerson(String id);

  Future<List<Circle>> getCircles();
  Future<void> addCircle(Circle value);
  Future<void> updateCircle(Circle value);
  Future<void> deleteCircle(String id);
  Future<List<PersonCircleLink>> getPersonCircleLinks({String? personId, String? circleId});
  Future<void> addPersonCircleLink(PersonCircleLink link);
  Future<void> deletePersonCircleLink(String personId, String circleId);

  Future<List<PersonProblemLink>> getPersonProblemLinks({String? personId, String? problemId});
  Future<void> addPersonProblemLink(PersonProblemLink link);
  Future<void> deletePersonProblemLink(String personId, String problemId);

  Future<List<PersonQuestionLink>> getPersonQuestionLinks({String? personId, String? questionId});
  Future<void> addPersonQuestionLink(PersonQuestionLink link);
  Future<void> deletePersonQuestionLink(String personId, String questionId);

  Future<List<PersonIdeaLink>> getPersonIdeaLinks({String? personId, String? ideaId});
  Future<void> addPersonIdeaLink(PersonIdeaLink link);
  Future<void> deletePersonIdeaLink(String personId, String ideaId);
}
