import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/config/env_config.dart';
import 'core/network/tmdb_client.dart';
import 'core/theme/wafito_theme.dart';
import 'data/repositories/tmdb_repository.dart';
import 'logic/home/home_cubit.dart';
import 'logic/search/search_bloc.dart';
import 'logic/watchlist/watchlist_cubit.dart';
import 'presentation/pages/main_shell_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final envConfig = EnvConfig.fromDotEnv();
  final client = TmdbClient(envConfig: envConfig);
  final repository = TmdbRepository(client);

  runApp(WafitoApp(repository: repository));
}

class WafitoApp extends StatelessWidget {
  final TmdbRepository repository;

  const WafitoApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => HomeCubit(repository)..loadHome(),
          ),
          BlocProvider(
            create: (_) => SearchBloc(repository),
          ),
          BlocProvider(
            create: (_) => WatchlistCubit(),
          ),
        ],
        child: MaterialApp(
          title: 'Wafito - Watch Film Together',
          debugShowCheckedModeBanner: false,
          theme: WafitoTheme.darkTheme,
          home: const MainShellPage(),
        ),
      ),
    );
  }
}
