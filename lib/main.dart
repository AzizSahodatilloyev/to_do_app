import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:to_do_app/core/routes/app_routes.dart';
import 'package:to_do_app/features/auth/bloc/auth_bloc.dart';
import 'package:to_do_app/features/auth/bloc/auth_event.dart';
import 'package:to_do_app/features/auth/data/models/user_model.dart';
import 'package:to_do_app/features/auth/data/repositories/auth_repo.dart';
import 'package:to_do_app/features/home/bloc/task_bloc.dart';
import 'package:to_do_app/features/home/data/models/task_model.dart';
import 'package:to_do_app/features/home/data/repositories/task_repo.dart';
import 'package:to_do_app/features/settings/bloc/settings_bloc.dart';
import 'package:to_do_app/features/settings/bloc/settings_event.dart';
import 'package:to_do_app/features/settings/bloc/settings_state.dart';
import 'package:to_do_app/features/settings/data/repositories/settings_repo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(TaskModelAdapter());

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('uz'), Locale('ru')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc(AuthRepo())..add(AuthStatus()),
        ),
        BlocProvider(
          create: (context) =>
              SettingsBloc(SettingsRepo())..add(SettingsLoad()),
        ),
        BlocProvider(create: (context) => TaskBloc(TaskRepo())),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final isDark = state is SettingsLoaded && state.themeMode == 'dark';
          return MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            onGenerateRoute: AppRoutes.onGenerateRoutes,
            initialRoute: '/splash', // Changed from '/' to '/splash'
          );
        },
      ),
    );
  }
}
