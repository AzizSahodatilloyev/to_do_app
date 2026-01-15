import 'package:flutter/material.dart';
import 'package:to_do_app/core/routes/app_pages.dart';
import 'package:to_do_app/features/auth/presentation/login.dart';
import 'package:to_do_app/features/auth/presentation/register_page.dart';
import 'package:to_do_app/features/main_page.dart';
import 'package:to_do_app/features/splash.dart';

class AppRoutes {
  static Route<dynamic> onGenerateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case AppPages.splash:
        return MaterialPageRoute(builder: (context) => SplashPage());
      case AppPages.logIn:
        return MaterialPageRoute(
          builder: (context) => LoginPage(),
        );
      case AppPages.register:
        return MaterialPageRoute(
          builder: (context) => RegisterPage(),
        );
      case AppPages.home:
        return MaterialPageRoute(
          builder: (context) => const MainPage(), 
        );
      case AppPages.settings:
        return MaterialPageRoute(
          builder: (context) => const MainPage(), 
        );
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        body: Center(
          child: Text('404 page not found', style: TextStyle(fontSize: 24.0)),
        ),
      ),
    );
  }
}
