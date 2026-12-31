import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/talkora_controller.dart';
import 'screens/home_screen.dart';
import 'screens/lessons_screen.dart';
import 'screens/login_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

class TalkoraApp extends StatefulWidget {
  const TalkoraApp({super.key, this.controller});

  final TalkoraController? controller;

  @override
  State<TalkoraApp> createState() => _TalkoraAppState();
}

class _TalkoraAppState extends State<TalkoraApp> {
  late final TalkoraController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TalkoraController();
    if (!_controller.isLoaded) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final destinations = <Widget>[
          HomeScreen(
            controller: _controller,
            onNavigateTab: (index) => setState(() => _selectedIndex = index),
          ),
          LessonsScreen(controller: _controller),
          PracticeScreen(controller: _controller),
          ProgressScreen(controller: _controller),
          ProfileScreen(
            controller: _controller,
            onNavigateTab: (index) => setState(() => _selectedIndex = index),
          ),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.progress.themeMode,
          home: AnimatedSwitcher(
            duration: AppDurations.entrance,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: child,
            ),
            child: !_controller.isLoaded
                ? const Scaffold(
                    key: ValueKey('loading'),
                    body: SizedBox.shrink(),
                  )
                : !_controller.progress.hasSeenWelcome
                    ? WelcomeScreen(
                        key: const ValueKey('welcome'),
                        onGetStarted: () {
                          setState(() => _selectedIndex = 0);
                          _controller.completeWelcome();
                        },
                      )
                    : !_controller.isSignedIn
                        ? LoginScreen(
                            key: const ValueKey('login'),
                            controller: _controller,
                          )
                        : !_controller.progress.hasCompletedProfileSetup
                            ? ProfileSetupScreen(
                                key: const ValueKey('profile_setup'),
                                controller: _controller,
                              )
                            : Builder(
                                key: const ValueKey('shell'),
                                builder: (ctx) {
                                  final borderColor =
                                      Theme.of(ctx).colorScheme.outlineVariant;
                                  return Scaffold(
                                    body: TweenAnimationBuilder<double>(
                                      key: ValueKey(_selectedIndex),
                                      tween: Tween<double>(begin: 0.92, end: 1.0),
                                      duration: AppDurations.normal,
                                      curve: Curves.easeOutCubic,
                                      builder: (_, value, child) => Opacity(
                                        opacity: value,
                                        child: child,
                                      ),
                                      child: IndexedStack(
                                        index: _selectedIndex,
                                        children: destinations,
                                      ),
                                    ),
                                    bottomNavigationBar: DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: Border(
                                          top: BorderSide(color: borderColor),
                                        ),
                                      ),
                                      child: NavigationBar(
                                        selectedIndex: _selectedIndex,
                                        onDestinationSelected: (index) {
                                          if (index == _selectedIndex) return;
                                          setState(() => _selectedIndex = index);
                                        },
                                        destinations: const [
                                          NavigationDestination(
                                            icon: Icon(Icons.home_outlined),
                                            selectedIcon:
                                                Icon(Icons.home_rounded),
                                            label: 'Home',
                                          ),
                                          NavigationDestination(
                                            icon:
                                                Icon(Icons.menu_book_outlined),
                                            selectedIcon:
                                                Icon(Icons.menu_book_rounded),
                                            label: 'Learn',
                                          ),
                                          NavigationDestination(
                                            icon: Icon(Icons.forum_outlined),
                                            selectedIcon:
                                                Icon(Icons.forum_rounded),
                                            label: 'Practice',
                                          ),
                                          NavigationDestination(
                                            icon: Icon(Icons.insights_outlined),
                                            selectedIcon:
                                                Icon(Icons.insights_rounded),
                                            label: 'Progress',
                                          ),
                                          NavigationDestination(
                                            icon: Icon(Icons.person_outline_rounded),
                                            selectedIcon:
                                                Icon(Icons.person_rounded),
                                            label: 'Profile',
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
          ),
        );
      },
    );
  }
}
