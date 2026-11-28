# My Circle / Anturajul meu — 1.4.0 proposal

Source: [Anturajul meu research](https://github.com/androidacvtivity/bancusoft/blob/main/drumul-spre-milion/idei/anturajul-meu.md).
Status: MVP design; commercial demand not validated.

## Scope
Fourth navigation destination, RO Anturaj / EN My Circle. Full screen title Anturajul meu / My Circle. Keep existing Ideas default and existing data.
Manual person CRUD, search, multiple circles per person, person details, manually managed links to existing problems, questions and ideas. Two clearly labeled fictional bilingual examples, seeded once, editable and deletable.

## Model
- Person: id, name (only required user field), occupation, domain, locality, howMet, interests, skills, optional phone/email, notes, createdAt, updatedAt.
- Circle: id, name, createdAt, updatedAt.
- Membership: personId + circleId (composite key).
- PersonProblemLink, PersonQuestionLink, PersonIdeaLink: corresponding IDs, optional context, createdAt; composite keys.
- No automated scoring of people, no social scraping or automatic contact import.
- Interactions, graph and reminders deferred.

## Persistence
SQLite migration v7 to v8: create people, circles, person_circle_links, person_problem_links, person_question_links, person_idea_links. Foreign keys with ON DELETE CASCADE only for link records. Deleting a person must not delete associated ideas, questions or problems. Preserve existing records and seed marker. Seed examples with distinct stable IDs and app_metadata marker my_circle_demo_v1, without recreating after deletion. Do not recreate deleted existing discovery examples.
Use typed models, repository interface, SQLite implementation, in-memory test implementation. Keep feature modular.

## Privacy
Offline-first, no account or new network requests. SQLite alone is not encrypted: evaluate database encryption, device backup policy and secure deletion before public release; avoid real personal data during prototyping. Minimize fields, no hidden monitoring or employer data. Export and deletion policy and legal review before launch.

## Acceptance
- Upgrade existing database without data loss.
- Fresh install and migration seed exactly two fictional people, without duplication on restart.
- Delete examples and verify they do not return.
- Add/edit/delete person, search, assign multiple circles and manage entity links.
- Refresh related screens on navigation.
- RO/EN UI, dark/light mode, Android/iOS.
- Automated domain, repository, migration and widget tests; flutter analyze/test; manual device validation before merge.
- No version bump or release until validated.

## Later
1.5: relationship map and manual person-to-person connections.
1.6: interaction history and reminders.
1.7: manually recorded collaboration opportunities.
