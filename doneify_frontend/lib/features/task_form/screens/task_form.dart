import 'dart:developer';
import 'dart:math' as math;
import 'package:doneify_reimagined/core/providers/user_model_provider.dart';
import 'package:doneify_reimagined/core/repository/fetch_user_details_repository.dart';
import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:doneify_reimagined/core/theme/app_font_styles.dart';
import 'package:doneify_reimagined/core/widgets/field_label.dart';
import 'package:doneify_reimagined/core/widgets/gradient_elevated_button.dart';
import 'package:doneify_reimagined/core/widgets/toast_helper.dart';
import 'package:doneify_reimagined/features/task_form/models/create_task_body.dart';
import 'package:doneify_reimagined/features/task_form/repository/task_repository.dart';
import 'package:doneify_reimagined/features/home/data/models/get_all_tasks_model.dart';
import 'package:doneify_reimagined/features/home/data/models/priority.dart';
import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TaskForm extends StatefulWidget {
  final Tasks? tasks;
  const TaskForm({super.key, this.tasks});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  bool isLoading = false;
  DateTime? selectedDueDate;
  final GlobalKey priorityKey = GlobalKey();

  String initialName = '';
  String initialDescription = '';
  String initialPriority = '';
  String initialDueDate = '';

  @override
  void initState() {
    super.initState();
    log('Task ID - ${widget.tasks?.sId}');
    _setInitialValues();
    nameController.addListener(() => setState(() {}));
    descriptionController.addListener(() => setState(() {}));
    priorityController.addListener(() => setState(() {}));
  }

  void _setInitialValues() {
    final data = widget.tasks;
    if (data == null) return;

    initialName = data.name ?? '';
    initialDescription = data.description ?? '';
    initialPriority = data.priority ?? '';
    initialDueDate = data.dueDate ?? '';

    nameController.text = initialName;
    descriptionController.text = initialDescription;
    priorityController.text = initialPriority;
    dueDateController.text = initialDueDate;

    if (data.dueDate != null && data.dueDate!.isNotEmpty) {
      try {
        final parsedDate = DateTime.parse(data.dueDate!);
        selectedDueDate = parsedDate;
        dueDateController.text = DateFormat('dd MMM yyyy').format(parsedDate);
      } catch (_) {
        dueDateController.text = data.dueDate!;
      }
    } else {
      dueDateController.text = '';
    }
  }

  bool isUpdated() {
    final currentName = nameController.text.trim();
    final currentDescription = descriptionController.text.trim();
    final currentPriority = priorityController.text.trim();
    final currentDueDate = selectedDueDate != null
        ? DateFormat('yyyy-MM-dd').format(selectedDueDate!)
        : '';
    final initialFormattedDueDate = initialDueDate.isNotEmpty
        ? DateFormat('yyyy-MM-dd').format(DateTime.parse(initialDueDate))
        : '';
    return currentName != initialName ||
        currentDescription != initialDescription ||
        currentPriority != initialPriority ||
        currentDueDate != initialFormattedDueDate;
  }

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priorityController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();

  void showPriorityMenu({
    required BuildContext context,
    required GlobalKey priorityKey,
    required double height,
  }) {
    final RenderBox renderBox =
        priorityKey.currentContext!.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    final Size size = renderBox.size;

    const horizontalMargin = 20.0;
    final screenWidth = MediaQuery.of(context).size.width;

    const priorities = Priority.values;

    showMenu(
      context: context,
      constraints: BoxConstraints(
        minWidth: screenWidth - (horizontalMargin * 2),
      ),
      color: Colors.white,
      position: RelativeRect.fromLTRB(
        horizontalMargin,
        offset.dy + size.height,
        horizontalMargin,
        0,
      ),
      items: priorities.map((priority) {
        return PopupMenuItem(
          child: Text(
            priority.label,
            style: AppFontStyles.priorityDropDownStyle(context, height),
          ),
          onTap: () {
            Future.delayed(Duration.zero, () {
              priorityController.text = priority.label;
            });
          },
        );
      }).toList(),
    );
  }

  bool get isSaveEnabled => widget.tasks == null || isUpdated();

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priorityController.dispose();
    dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return AbsorbPointer(
      absorbing: isLoading,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: GestureDetector(
            onTap: () {
              if (!isLoading) Navigator.pop(context);
            },
            child: Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.white,
              size: height * 0.02,
            ),
          ),
          title: Text(
            'Create New Task',
            style: AppFontStyles.appBarStyle(context, height),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              const FieldLabel(title: 'Name'),
              const SizedBox(height: 10),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Enter Name'),
              ),
              const SizedBox(height: 20),
              const FieldLabel(title: 'Description'),
              const SizedBox(height: 10),
              TextFormField(
                maxLines: 3,
                controller: descriptionController,
                decoration: const InputDecoration(
                  hintText: 'Enter Description',
                ),
              ),
              const SizedBox(height: 20),
              const FieldLabel(title: 'Priority'),
              const SizedBox(height: 10),
              GestureDetector(
                key: priorityKey,
                onTapDown: (details) {
                  showPriorityMenu(
                    context: context,
                    priorityKey: priorityKey,
                    height: height,
                  );
                },
                child: AbsorbPointer(
                  child: TextFormField(
                    readOnly: true,
                    controller: priorityController,
                    decoration: InputDecoration(
                      hintText: 'Select Priority',
                      suffixIcon: Transform.rotate(
                        angle: math.pi / 2,
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.grey,
                          size: height * 0.02,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const FieldLabel(title: 'Due Date'),
              const SizedBox(height: 10),
              TextFormField(
                readOnly: true,
                controller: dueDateController,
                onTap: () {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);

                  showModalBottomSheet(
                    context: context,
                    builder: (context) {
                      DateTime tempDate = selectedDueDate ?? today;
                      return SafeArea(
                        child: Container(
                          color: Colors.white,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CupertinoButton(
                                    child: Text(
                                      'Cancel',
                                      style:
                                          AppFontStyles.priorityDropDownStyle(
                                            context,
                                            height,
                                          ),
                                    ),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  CupertinoButton(
                                    child: Text(
                                      'Done',
                                      style:
                                          AppFontStyles.priorityDropDownStyle(
                                            context,
                                            height,
                                          ),
                                    ),
                                    onPressed: () {
                                      selectedDueDate = tempDate;
                                      dueDateController.text = DateFormat(
                                        'dd MMM yyyy',
                                      ).format(tempDate);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 250,
                                child: CupertinoDatePicker(
                                  mode: CupertinoDatePickerMode.date,
                                  initialDateTime: selectedDueDate ?? today,
                                  minimumDate: today,
                                  maximumDate: DateTime(2100),
                                  onDateTimeChanged: (DateTime newDate) {
                                    tempDate = newDate;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                decoration: InputDecoration(
                  hintText: 'Select Due Date',
                  suffixIcon: Icon(
                    Icons.calendar_month,
                    size: height * 0.02,
                    color: AppColors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: CustomGradientButton(
            onPressed: () async {
              if (!isSaveEnabled) {
                ToastHelper.show('No Changes To Save');
                return;
              }

              try {
                final name = nameController.text.trim();
                final description = descriptionController.text.trim();
                final priority = priorityController.text.trim();

                if (name.isEmpty ||
                    description.isEmpty ||
                    priority.isEmpty ||
                    selectedDueDate == null) {
                  ToastHelper.show('Please Fill All Fields');
                  return;
                }

                setState(() {
                  isLoading = true;
                });

                final response = await TaskRepository.createOrEditTask(
                  body: CreateTaskBody(
                    name: name,
                    description: description,
                    priority: priority,
                    dueDate: selectedDueDate!,
                  ),
                  taskId: widget.tasks?.sId,
                );

                if (response.code == 201 || response.code == 200) {
                  final userData =
                      await FetchUserDetailsRepository.fetchUserDetails();
                  if (context.mounted) {
                    ToastHelper.show(
                      widget.tasks != null
                          ? 'Task Updated ✅'
                          : 'Task Created 🥳',
                    );
                    context.read<UserModelProvider>().updateTodoCounts(
                      userData.data!.todoCounts!,
                    );
                    Navigator.pop(context, true);
                  }
                } else {
                  ToastHelper.show(response.message ?? 'Something went wrong');
                }
              } catch (error) {
                ToastHelper.show(error.toString());
              } finally {
                setState(() {
                  isLoading = false;
                });
              }
            },
            title: widget.tasks != null ? 'Update' : 'Save',
            isLoading: isLoading,
          ),
        ),
      ),
    );
  }
}
