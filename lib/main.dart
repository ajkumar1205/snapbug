import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/di/service_locator.dart';
import 'package:snapbug/core/theme/app_theme.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_cubit.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_cubit.dart';
import 'package:snapbug/features/collections/presentation/pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();
  runApp(const SnapBugApp());
}

class SnapBugApp extends StatelessWidget {
  const SnapBugApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<AssistiveCubit>.value(value: sl<AssistiveCubit>()),
            BlocProvider<CollectionsCubit>.value(value: sl<CollectionsCubit>()),
          ],
          child: MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.dark,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const HomePage(),
          ),
        );
      },
    );
  }
}
