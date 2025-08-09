import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_manager/features/views/home/home_view.dart';

// import 'utils/constants/colors.dart';
import 'utils/constants/text_strings.dart';


final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();


class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
          title: TTexts.appName,
          debugShowCheckedModeBanner: false,
          home: HomeView()
        );
  }
}
