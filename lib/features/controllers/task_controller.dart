import 'dart:convert';
import 'package:get/get.dart';
import 'package:task_manager/features/models/task_model.dart';
import 'package:task_manager/utils/device_utility/t_device_utility.dart';
import 'package:task_manager/utils/local_storage/storage_utility.dart';

class TaskController extends GetxController {
  final RxList<Task> tasks = <Task>[].obs;
  late String _deviceId;

  @override
  void onInit() {
    super.onInit();
    _initController();
  }

  Future<void> _initController() async {
    _deviceId = await TDeviceUtils.getDeviceId();
    print("line 19$_deviceId");
    await getTasks();
  }

  /// Get all tasks from local storage
  Future<void> getTasks() async {
    final jsonString = StorageService().readForUser("tasks", _deviceId);

    if (jsonString != null) {
      final List decoded = jsonDecode(jsonString);
      final List<Task> loadedTasks =
          decoded.map((json) => Task.fromJson(json)).toList();
      print("line 31${loadedTasks.length}");
      tasks.assignAll(loadedTasks);
    } else {
      tasks.clear();
    }
  }

  /// Save current task list to storage
  Future<void> _saveTasksToStorage() async {
    final jsonString = jsonEncode(tasks.map((e) => e.toJson()).toList());
    await StorageService().writeForUser("tasks", jsonString, _deviceId);
    print("line 42 Task Saved");
  }

  /// Add new task
  Future<void> addTask(Task task) async {
    final newTask = task.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),// for auto assign unique ID
    );
    print(newTask.startDate);
    tasks.add(newTask);
    await _saveTasksToStorage();
  }

  /// Edit existing task by ID
  Future<void> editTask(Task updatedTask) async {
    final index = tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      tasks[index] = updatedTask;
      tasks.refresh();
      await _saveTasksToStorage();
    }
  }

  /// Optional: Delete task
  Future<void> deleteTask(String taskId) async {
    tasks.removeWhere((t) => t.id == taskId);
    tasks.refresh();
    await _saveTasksToStorage();
  }
}
