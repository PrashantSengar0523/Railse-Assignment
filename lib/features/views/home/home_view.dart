import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:task_manager/common/widgets/app_button/t_app_button.dart';
import 'package:task_manager/common/widgets/containers/rounded_container.dart';
import 'package:task_manager/common/widgets/text_fields/t_custom_bottom_sheet_input.dart';
import 'package:task_manager/common/widgets/text_fields/text_field.dart';
import 'package:task_manager/features/controllers/task_controller.dart';
import 'package:task_manager/features/models/task_model.dart';
import 'package:task_manager/utils/constants/colors.dart';
import 'package:task_manager/utils/constants/sizes.dart';
import 'package:task_manager/utils/formatters/formatter.dart';
import 'package:task_manager/utils/popups/dialogs.dart';
import 'package:task_manager/utils/system_overlay/t_system_overlay_ui.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final TaskController controller = Get.put(
    TaskController(),
    tag: "TaskController",
  );

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme;
    TSystemOverlayUi.setStatusBarTheme(Brightness.light);
    return Scaffold(
      backgroundColor: TColors.white,
      body: Column(
        children: [
          /// App bar
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              right: TSizes.md,
              left: TSizes.md,
              top: TSizes.lg * 2,
              bottom: TSizes.md,
            ),
            decoration: BoxDecoration(
              color: TColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  "Task Manager",
                  style: textStyle.headlineSmall?.copyWith(
                    color: TColors.textWhite,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Obx(() {
              final tasks = controller.tasks;
              return ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: TSizes.md,
                  vertical: TSizes.md,
                ),
                separatorBuilder:
                    (_, __) => SizedBox(height: TSizes.spaceBtwItems),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return TaskCard(textStyle: textStyle, task: task);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAddTaskDialog(context);
        },
        backgroundColor: TColors.primary,
        child: Icon(Iconsax.add, color: TColors.white),
      ),
    );
  }

  void showAddTaskDialog(BuildContext context) {
    final TextEditingController taskNameController = TextEditingController();
    final TextEditingController assignedToController = TextEditingController();
    final TextEditingController startDateController = TextEditingController();
    final TextEditingController endDateController = TextEditingController();
    final TextEditingController selectedPriority = TextEditingController();
    final Rx<DateTime?> selectedStartDate = Rx<DateTime?>(null);
    final Rx<DateTime?> selectedEndDate = Rx<DateTime?>(null);

    TDialogs.defaultDialog(
      context: context,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Add Your Task", style: Theme.of(context).textTheme.titleLarge),
        
            SizedBox(height: TSizes.spaceBtwItems),
        
            TTextField(controller: taskNameController, hintText: "Task Name"),
        
            SizedBox(height: TSizes.spaceBtwInputFields),
        
            TTextField(controller: assignedToController, hintText: "Assigned To"),
        
            SizedBox(height: TSizes.spaceBtwInputFields),
        
            TTextField(
              controller: startDateController,
              hintText: "Select Start Date",
              readOnly: true,
              suffixIcon: GestureDetector(
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(), // no past dates
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    selectedStartDate.value = pickedDate;
                    startDateController.text =
                        "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
                  }
                },
                child: Icon(Iconsax.calendar5),
              ),
            ),
        
            SizedBox(height: TSizes.spaceBtwInputFields),
        
        TTextField(
              controller: endDateController,
              hintText: "Select End Date",
              readOnly: true,
              suffixIcon: GestureDetector(
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(), // no past dates
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                  selectedEndDate.value = pickedDate;
                    endDateController.text =
                        "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
                  }
                },
                child: Icon(Iconsax.calendar5),
              ),
            ),
        
            SizedBox(height: TSizes.spaceBtwInputFields),
        
        
            TCustomBottomSheetInput(
              enableSearch: false,
              hintText: 'Set Priority',
              controller: selectedPriority,
              items: ['High', 'Low'],
              onChanged: (value) {
                selectedPriority.text = value;
              },
            ),
        
            SizedBox(height: TSizes.spaceBtwItems),
        
            TAppButton(
              text: "Save",
              onPressed: () {
                // Validate fields
                if (taskNameController.text.isEmpty ||
                    assignedToController.text.isEmpty ||
                    selectedStartDate.value == null || selectedEndDate.value==null) {
                  TDialogs.customToast(
                    message: "Please fil all fields",
                    isSucces: false,
                  );
                  return;
                }
        
                // Now you can pass this data to TaskController
                final task = Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: taskNameController.text,
                  description: '',
                  assignedTo: assignedToController.text,
                  startDate: selectedStartDate.value!,
                  completeDate: selectedEndDate.value!,
                  status: TaskStatus.notStarted,
                  isHighPriority: selectedPriority.text == "High" ? true : false,
                );
        
                controller.addTask(task);
                Get.back(); // Close dialog
              },
            ),
          ],
        ),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  TaskCard({super.key, required this.textStyle, required this.task});

  final TextTheme textStyle;
  final Task task;

  final TaskController controller = Get.find<TaskController>(
    tag: "TaskController",
  );

  String getTaskStatusText(Task task) {
    final now = DateTime.now();
    final startDate = task.startDate; 
    final completeDate = task.completeDate;

    if (task.status == TaskStatus.completed) {
      return "Completed: ${TFormatter.formatDate(completeDate)}";
    }
    if (task.status == TaskStatus.notStarted ) {
      
    }


    if (task.status == TaskStatus.started ||task.status == TaskStatus.notStarted) {
      if (startDate.isBefore(now)) {
        final overdueDuration = now.difference(startDate);
        final overdueText =
            overdueDuration.inDays > 0
                ? "${overdueDuration.inDays} days "
                : "${overdueDuration.inHours} hours ";
        return "Overdue: $overdueText";
      } else {
        final dueDuration = startDate.difference(now);
        final dueText =
            dueDuration.inDays > 0
                ? "in ${dueDuration.inDays} days"
                : "in ${dueDuration.inHours} hours";
        return "Due: $dueText";
      }
    }
    

    return "";
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 48,
          width: 4,
          decoration: BoxDecoration(
            color:
                task.status == TaskStatus.notStarted
                    ? TColors.primary
                    : task.status == TaskStatus.started
                    ? TColors.warning
                    : task.status == TaskStatus.completed
                    ? TColors.success
                    : TColors.darkGrey,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        SizedBox(width: TSizes.spaceBtwItems / 2),
        Expanded(
          child: TRoundedContainer(
            padding: EdgeInsets.all(TSizes.sm),
            margin: EdgeInsets.all(0),
            radius: 12,
            showShadow: true,
            borderColor: TColors.secondary,
            backgroundColor: TColors.light,
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      "Task ${task.id.length / 2}",
                      style: textStyle.bodyMedium?.copyWith(
                        color: TColors.primary,
                        fontSize: TSizes.fontSizeMd,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),

                    Text(
                      getTaskStatusText(task),
                      style: textStyle.bodyMedium?.copyWith(
                        color:
                            task.status == TaskStatus.completed
                                ? TColors.success
                                : task.status == TaskStatus.started
                                ? ((task.startDate.isBefore(DateTime.now()))
                                    ? TColors
                                        .error // overdue
                                    : TColors
                                        .warning // upcoming
                                        )
                                : TColors.warning,
                        fontSize: TSizes.fontSizeSm / 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: TSizes.spaceBtwItems / 4),
                    if(task.status!=TaskStatus.completed)
                    InkWell(
                      onTap: () async{
                         final pickDate = await _pickDate(context, DateTime.now());
                          if(pickDate!=null ){
                            final updateTask = task.copyWith(completeDate: pickDate);
                            controller.editTask(updateTask);
                          }
                      },
                      child: Icon(Iconsax.edit, size: TSizes.iconSm)),
                  ],
                ),
                SizedBox(height: TSizes.spaceBtwItems / 2),
                Row(
                  children: [
                    Text(
                      task.title,
                      style: textStyle.bodyMedium?.copyWith(
                        color: TColors.textPrimary,
                        fontSize: TSizes.fontSizeSm / 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),
                    Text(
                      "${task.status == TaskStatus.started
                          ? "Started:"
                          : task.status == TaskStatus.notStarted
                          ? "Start:"
                          : 'Started:'} ${TFormatter.formatDate(task.startDate)}",
                      style: textStyle.bodyMedium?.copyWith(
                        color: TColors.darkGrey,
                        fontSize: TSizes.fontSizeSm / 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: TSizes.spaceBtwItems / 4),
                    if (task.status == TaskStatus.notStarted)
                      InkWell(
                        onTap: () async{
                          final pickDate = await _pickDate(context, DateTime.now());
                          if(pickDate!=null ){
                            final updateTask = task.copyWith(startDate: pickDate, completeDate: pickDate);
                            controller.editTask(updateTask);
                          }
                        },
                        child: Icon(Iconsax.edit, size: TSizes.iconSm)),
                  ],
                ),
                SizedBox(height: TSizes.spaceBtwItems / 2),
                Row(
                  children: [
                    Row(
                      children: [
                        Text(
                          task.assignedTo,
                          style: textStyle.bodyMedium?.copyWith(
                            color: TColors.textPrimary,
                            fontSize: TSizes.fontSizeSm / 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          task.isHighPriority ? " High Priority" : '',
                          style: textStyle.bodyMedium?.copyWith(
                            color: TColors.error,
                            fontSize: TSizes.fontSizeSm / 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    if (task.status == TaskStatus.notStarted)
                      _actionButton(
                        label: "Start Task",
                        color: TColors.primary,
                        icon: Iconsax.play_circle,
                        onTap: () {
                          final updateTask = task.copyWith(
                            status: TaskStatus.started,
                          );
                          controller.editTask(updateTask);
                        },
                      ),
                    if (task.status == TaskStatus.started)
                      _actionButton(
                        label: "Mark as completed",
                        color: TColors.warning,
                        icon: Iconsax.tick_circle,
                        onTap: () {
                          final updateTask = task.copyWith(
                            status: TaskStatus.completed,
                            completeDate: DateTime.now() 
                          );
                          controller.editTask(updateTask);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    Color? color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: TSizes.iconSm, color: color ?? TColors.primary),
          SizedBox(width: 4),
          Text(label, style: TextStyle(color: color ?? TColors.primary)),
        ],
      ),
    );
  }

  Future<DateTime?> _pickDate(
    BuildContext context,
    DateTime initialDate,
  ) async {
    return await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
  }
}
