import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'model/player/player.dart';
import 'screens/main_screen/main_screen.dart';
import 'screens/new_game_screen/new_game_screen.dart';
import 'screens/credits_screen/credits_screen.dart';
import 'screens/new_game_screen/new_game_notifier.dart';
import 'screens/game_screen/game_screen.dart';
import 'conquer_ui/routes.dart';

// _________
// \_   ___ \  ____   ____   ________ __   ___________
// /    \  \/ /  _ \ /    \ / ____/  |  \_/ __ \_  __ \
// \     \___(  <_> )   |  < <_|  |  |  /\  ___/|  | \/
//  \______  /\____/|___|  /\__   |____/  \___  >__|
//         \/            \/    |__|           \/

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Conquer',
      theme: ThemeData(brightness: Brightness.dark),
      initialRoute: '/',
      onGenerateRoute: _generateRoute,
    );
  }
}

Route<dynamic>? _generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case '/':
      return FadeToBlackRoute(
        settings: settings,
        builder: (_) => const MainMenuScreen(),
      );

    case '/new-game':
      return FadeToBlackRoute(
        settings: settings,
        builder: (_) => const NewGameScreen(),
      );

    case '/credits':
      return FadeToBlackRoute(
        settings: settings,
        builder: (_) => const CreditsScreen(),
      );

    case '/game':
      final args = settings.arguments as Map<String, dynamic>;
      return VideoTransitionRoute(
        settings: settings,
        builder: (_) => GameView(
          config: args['config'] as NewGameConfigState,
          players: args['players'] as List<Player>,
        ),
      );
  }
  return null;
}
