import 'dart:async';
import 'dart:developer';

import 'package:doneify_reimagined/core/constants/app_texts.dart';
import 'package:doneify_reimagined/core/constants/placeholders.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/logout_helper.dart';
import 'package:doneify_reimagined/core/repository/delete_task_repository.dart';
import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:doneify_reimagined/core/theme/app_font_styles.dart';
import 'package:doneify_reimagined/core/theme/custom_global_loader.dart';
import 'package:doneify_reimagined/core/widgets/toast_helper.dart';
import 'package:doneify_reimagined/features/home/widgets/labeled_divider.dart';
import 'package:doneify_reimagined/features/task_form/screens/task_form.dart';
import 'package:doneify_reimagined/features/home/data/models/get_all_tasks_model.dart';
import 'package:doneify_reimagined/features/home/data/models/get_tasks_query.dart';
import 'package:doneify_reimagined/features/home/data/models/priority.dart';
import 'package:doneify_reimagined/features/home/data/repository/get_all_tasks_repository.dart';
import 'package:doneify_reimagined/features/home/provider/tasks_filter_provider.dart';
import 'package:doneify_reimagined/features/home/widgets/no_tasks.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final allPriorities = ['All', ...Priority.values];
  Timer? _debounce;
  List<Tasks> tasks = [];
  int page = 1;
  bool isLoadingMore = false;
  bool hasMore = true;
  TextEditingController searchController = TextEditingController();
  late ScrollController _scrollController;
  String? deletingTaskId;
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    final provider = context.read<TasksFilterProvider>();
    _fetchTasks(
      GetTasksQuery(
        priority: provider.selectedPriority,
        search: provider.searchQuery,
        page: page,
        startDate: provider.startDate,
        endDate: provider.endDate,
      ),
    );
    log(
      'Query Sent - ${provider.selectedPriority} - ${provider.searchQuery} - $page',
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || isLoadingMore || !hasMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= (maxScroll - 100)) {
      _loadMoreTasks();
    }
  }

  Future<void> _fetchTasks(
    GetTasksQuery query, {
    bool isLoadMore = false,
  }) async {
    if (!isLoadMore) {
      setState(() {
        tasks = [];
        hasMore = true;
        page = 1;
      });
    }

    setState(() {
      isLoadingMore = true;
    });

    try {
      final response = await GetAllTasksRepository.getAllTasks(query);

      final fetchedTasks = response.data?.tasks ?? [];
      final pagination = response.data?.pagination;

      setState(() {
        if (isLoadMore) {
          tasks.addAll(fetchedTasks);
        } else {
          tasks = fetchedTasks;
        }

        hasMore = (pagination?.page ?? 0) < (pagination?.totalPages ?? 0);

        page = (pagination?.page ?? 1) + 1;

        isLoadingMore = false;
      });
    } catch (e) {
      log('Error fetching tasks: $e');
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  void _loadMoreTasks() {
    final provider = context.read<TasksFilterProvider>();
    _fetchTasks(
      GetTasksQuery(
        priority: provider.selectedPriority == 'All'
            ? null
            : provider.selectedPriority,
        search: provider.searchQuery,
        page: page,
        startDate: provider.startDate,
        endDate: provider.endDate,
      ),
      isLoadMore: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primary,
        leading: GestureDetector(
          onTap: () async {
            const storage = FlutterSecureStorage();
            final token = await storage.read(key: 'token');
            final refreshToken = await storage.read(key: 'refresh_token');
            log('Token ⚡️ - $token');
            log('Refresh Token 🦋 - $refreshToken');
          },
        ),
        title: Text(
          AppTexts.doneify,
          style: AppFontStyles.appBarStyle(context, height),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () async {
                await LogoutHelper.logout(context);
              },
              child: Icon(
                Icons.logout_rounded,
                color: AppColors.white,
                size: height * 0.026,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Container(
              color: AppColors.white,
              child: Consumer<TasksFilterProvider>(
                builder:
                    (
                      BuildContext context,
                      TasksFilterProvider filterProvider,
                      Widget? child,
                    ) {
                      final selectedPriority = filterProvider.selectedPriority;
                      return Column(
                        crossAxisAlignment: .start,
                        children: [
                          const SizedBox(height: 20),
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: searchController,
                                    onChanged: (value) {
                                      if (_debounce?.isActive ?? false) {
                                        _debounce!.cancel();
                                      }

                                      _debounce = Timer(
                                        const Duration(milliseconds: 500),
                                        () {
                                          final filterProvider = context
                                              .read<TasksFilterProvider>();
                                          filterProvider.setSearchQuery(value);
                                          if (mounted) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                                  if (_scrollController
                                                      .hasClients) {
                                                    _scrollController.jumpTo(0);
                                                  }
                                                });
                                          }
                                          _fetchTasks(
                                            GetTasksQuery(
                                              priority: context
                                                  .read<TasksFilterProvider>()
                                                  .selectedPriority,
                                              search:
                                                  filterProvider.searchQuery,
                                              startDate:
                                                  filterProvider.startDate,
                                              endDate: filterProvider.endDate,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    decoration: InputDecoration(
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: AppColors.grey,
                                      ),
                                      hintText: 'Search By Name Or Description',
                                      suffixIcon:
                                          searchController.text.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                searchController.clear();

                                                context
                                                    .read<TasksFilterProvider>()
                                                    .setSearchQuery('');

                                                _fetchTasks(
                                                  GetTasksQuery(
                                                    priority: context
                                                        .read<
                                                          TasksFilterProvider
                                                        >()
                                                        .selectedPriority,
                                                    search: '',
                                                    startDate: filterProvider
                                                        .startDate,
                                                    endDate:
                                                        filterProvider.endDate,
                                                  ),
                                                );
                                              },
                                              child: Icon(
                                                Icons.close_rounded,
                                                color: AppColors.grey,
                                                size: height * 0.03,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () {
                                    DateTime tempStart =
                                        context
                                            .read<TasksFilterProvider>()
                                            .startDate ??
                                        DateTime.now();
                                    DateTime tempEnd =
                                        context
                                            .read<TasksFilterProvider>()
                                            .endDate ??
                                        DateTime.now();

                                    showModalBottomSheet(
                                      context: context,
                                      builder: (context) {
                                        return SafeArea(
                                          child: Container(
                                            color: Colors.white,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    CupertinoButton(
                                                      child: Text(
                                                        'Clear',
                                                        style:
                                                            AppFontStyles.priorityDropDownStyle(
                                                              context,
                                                              height,
                                                            ),
                                                      ),
                                                      onPressed: () {
                                                        context
                                                            .read<
                                                              TasksFilterProvider
                                                            >()
                                                            .clearDateRange();
                                                        Navigator.pop(context);
                                                        _fetchTasks(
                                                          GetTasksQuery(),
                                                        );
                                                      },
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
                                                        context
                                                            .read<
                                                              TasksFilterProvider
                                                            >()
                                                            .setDateRange(
                                                              tempStart,
                                                              tempEnd,
                                                            );

                                                        Navigator.pop(context);

                                                        final provider = context
                                                            .read<
                                                              TasksFilterProvider
                                                            >();

                                                        _fetchTasks(
                                                          GetTasksQuery(
                                                            priority:
                                                                provider.selectedPriority ==
                                                                    'All'
                                                                ? null
                                                                : provider
                                                                      .selectedPriority,
                                                            search: provider
                                                                .searchQuery,
                                                            startDate: provider
                                                                .startDate,
                                                            endDate: provider
                                                                .endDate,
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                  ),
                                                  child: LabeledDivider(
                                                    title: 'From',
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                SizedBox(
                                                  height: 150,
                                                  child: CupertinoDatePicker(
                                                    mode:
                                                        CupertinoDatePickerMode
                                                            .date,
                                                    initialDateTime: tempStart,
                                                    onDateTimeChanged: (date) {
                                                      tempStart = date;
                                                    },
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                  ),
                                                  child: LabeledDivider(
                                                    title: 'To',
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                SizedBox(
                                                  height: 150,
                                                  child: CupertinoDatePicker(
                                                    mode:
                                                        CupertinoDatePickerMode
                                                            .date,
                                                    initialDateTime: tempEnd,
                                                    onDateTimeChanged: (date) {
                                                      tempEnd = date;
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
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.date_range_rounded,
                                        color: AppColors.white,
                                        size: height * 0.03,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: allPriorities.map((item) {
                                final isAll = item == 'All';

                                final label = isAll
                                    ? 'All'
                                    : (item as Priority).label;

                                final isSelected = selectedPriority == label;

                                return GestureDetector(
                                  onTap: () {
                                    filterProvider.setPriority(label);
                                    _fetchTasks(
                                      GetTasksQuery(
                                        priority: label == 'All' ? null : label,
                                        search: filterProvider.searchQuery,
                                        startDate: filterProvider.startDate,
                                        endDate: filterProvider.endDate,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    margin: const EdgeInsets.only(right: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.lightGrey,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: height * 0.016,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.darkGrey,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      );
                    },
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? const Center(child: NoTasksWidget())
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: tasks.length + (isLoadingMore ? 1 : 0),
                      padding: const EdgeInsets.only(bottom: 200),
                      itemBuilder: (context, index) {
                        if (index == tasks.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CustomGlobalLoader()),
                          );
                        }

                        final taskData = tasks[index];

                        final priority = Priority.values.firstWhere(
                          (p) =>
                              p.name.toLowerCase() ==
                              (taskData.priority ?? '').toLowerCase(),
                          orElse: () => Priority.none,
                        );

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: ListTile(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (context) =>
                                      TaskForm(tasks: taskData),
                                ),
                              );

                              if (result == true) {
                                _fetchTasks(
                                  GetTasksQuery(
                                    priority: context
                                        .read<TasksFilterProvider>()
                                        .selectedPriority,
                                    search: context
                                        .read<TasksFilterProvider>()
                                        .searchQuery,
                                  ),
                                );
                              }
                            },
                            tileColor: priority.bgColor,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: priority.textColor),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            leading: CircleAvatar(
                              backgroundColor: priority.textColor,
                              radius: 20,
                              child: Text(
                                priority.label[0],
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: priority.bgColor,
                                ),
                              ),
                            ),
                            title: Text(
                              taskData.name ?? Placeholders.notAvailable,
                            ),
                            trailing: GestureDetector(
                              onTap: () async {
                                try {
                                  if (taskData.sId == null) {
                                    ToastHelper.show('Task Not Found');
                                    return;
                                  }

                                  setState(() {
                                    deletingTaskId = taskData.sId;
                                  });

                                  final response =
                                      await DeleteTaskRepository.deleteTask(
                                        taskData.sId!,
                                      );

                                  if (response.code == 200 ||
                                      response.code == 204) {
                                    ToastHelper.show('Deleted');

                                    _fetchTasks(
                                      GetTasksQuery(
                                        priority: context
                                            .read<TasksFilterProvider>()
                                            .selectedPriority,
                                        search: context
                                            .read<TasksFilterProvider>()
                                            .searchQuery,
                                      ),
                                    );
                                  } else {
                                    ToastHelper.show(
                                      response.message ??
                                          Placeholders.somethingWentWrong,
                                    );
                                  }
                                } catch (error) {
                                  ToastHelper.show(error.toString());
                                } finally {
                                  setState(() {
                                    deletingTaskId = null;
                                  });
                                }
                              },
                              child: deletingTaskId == taskData.sId
                                  ? const CustomGlobalLoader()
                                  : Icon(
                                      Icons.delete_rounded,
                                      color: priority.textColor,
                                      size: height * 0.03,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            CupertinoPageRoute(builder: (context) => const TaskForm()),
          );
        },
        child: Icon(Icons.add, color: AppColors.white, size: height * 0.026),
      ),
    );
  }
}
