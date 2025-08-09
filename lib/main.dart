import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:task_manager/app.dart';
import 'package:task_manager/features/controllers/task_controller.dart';

void main() async{

  //--- Initailized Binding
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();  

  Get.put(TaskController(),tag: "TaskController");

  runApp(const App());
}

