import 'package:go_router/go_router.dart';

import '../../features/events/presentation/event_detail_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/grow/presentation/devotional_detail_screen.dart';
import '../../features/grow/presentation/grow_screen.dart';
import '../../features/grow/presentation/sermon_detail_screen.dart';
import '../../features/grow/presentation/sermons_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/more/presentation/about_church_screen.dart';
import '../../features/more/presentation/church_topic_detail_screen.dart';
import '../../features/more/presentation/core_beliefs_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/sermon_notes/presentation/sermon_note_editor_screen.dart';
import '../../features/sermon_notes/presentation/sermon_notes_screen.dart';
import 'app_shell_scaffold.dart';

abstract final class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return AppShellScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/events',
                  builder: (context, state) => const EventsScreen(),
                  routes: [
                    GoRoute(
                      path: ':uuid',
                      builder: (context, state) => EventDetailScreen(
                        eventUuid: state.pathParameters['uuid']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/grow',
                  builder: (context, state) => const GrowScreen(),
                  routes: [
                    GoRoute(
                      path: 'sermons',
                      builder: (context, state) => const SermonsScreen(),
                      routes: [
                        GoRoute(
                          path: ':uuid',
                          builder: (context, state) => SermonDetailScreen(
                            sermonUuid: state.pathParameters['uuid']!,
                          ),
                        ),
                      ],
                    ),
                    GoRoute(
                      path: 'devotionals/:uuid',
                      builder: (context, state) => DevotionalDetailScreen(
                        devotionalUuid: state.pathParameters['uuid']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/notes',
                  builder: (context, state) => const SermonNotesScreen(),
                  routes: [
                    GoRoute(
                      path: ':uuid',
                      builder: (context, state) => SermonNoteEditorScreen(
                        noteUuid: state.pathParameters['uuid']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  builder: (context, state) => const MoreScreen(),
                  routes: [
                    GoRoute(
                      path: 'about',
                      builder: (context, state) => const AboutChurchScreen(),
                    ),
                    GoRoute(
                      path: 'beliefs',
                      builder: (context, state) => const CoreBeliefsScreen(),
                    ),
                    GoRoute(
                      path: 'location',
                      builder: (context, state) => const ChurchTopicDetailScreen(
                        topic: ChurchTopic.location,
                      ),
                    ),
                    GoRoute(
                      path: 'esl',
                      builder: (context, state) => const ChurchTopicDetailScreen(
                        topic: ChurchTopic.esl,
                      ),
                    ),
                    GoRoute(
                      path: 'giving',
                      builder: (context, state) => const ChurchTopicDetailScreen(
                        topic: ChurchTopic.giving,
                      ),
                    ),
                    GoRoute(
                      path: 'contact',
                      builder: (context, state) => const ChurchTopicDetailScreen(
                        topic: ChurchTopic.contact,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}