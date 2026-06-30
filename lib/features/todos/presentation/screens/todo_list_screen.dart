import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/sync_status_banner.dart';
import '../widgets/todo_item_tile.dart';
import '../widgets/todo_filter_row.dart';
import '../widgets/task_skeleton_loader.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  void _loadTodos() {
    context.read<TodoBloc>().add(LoadTodosEvent());
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final months = [
      'Jun',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final monthStr = now.month == 6 ? 'Jun' : months[now.month - 1];
    return '${weekdays[now.weekday - 1]}, $monthStr ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : const Color(0xFFF8FAFC),
      appBar: null,
      body: SafeArea(
        child: BlocConsumer<TodoBloc, TodoState>(
          listener: (context, state) {
            if (state is TodoErrorState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            bool isOffline = false;
            bool isSyncing = false;
            int pendingCount = 0;
            Widget listWidget = const SizedBox.shrink();
            int completedCount = 0;
            int totalCount = 0;

            if (state is TodoLoadingState) {
              return const TaskSkeletonLoader();
            }

            if (state is TodosLoadedState) {
              isOffline = state.isOffline;
              isSyncing = state.isSyncing;
              pendingCount = state.pendingCount;
              totalCount = state.todos.length;
              completedCount = state.todos.where((t) => t.isCompleted).length;

              final filteredTodos = state.todos.where((todo) {
                if (_filter == 'active') return !todo.isCompleted;
                if (_filter == 'completed') return todo.isCompleted;
                return true;
              }).toList();

              if (filteredTodos.isEmpty) {
                listWidget = Center(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist_outlined,
                          size: 64,
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : Colors.grey.shade200,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks match criteria',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.grey : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                listWidget = RefreshIndicator(
                  onRefresh: () async => _loadTodos(),
                  color: AppColors.theme,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    itemCount: filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = filteredTodos[index];
                      return TodoItemTile(
                        todo: todo,
                        onChanged: (val) {
                          if (val != null) {
                            context.read<TodoBloc>().add(
                              ToggleTodoEvent(id: todo.id, isCompleted: val),
                            );
                          }
                        },
                      );
                    },
                  ),
                );
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SyncStatusBanner(
                  isOffline: isOffline,
                  isSyncing: isSyncing,
                  pendingCount: pendingCount,
                  onSyncPressed: () {
                    context.read<TodoBloc>().add(SyncPendingTodosEvent());
                  },
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My tasks',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Inter',
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getFormattedDate(),
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Inter',
                          color: isDark
                              ? const Color(0xFF64748B)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isDark
                          ? null
                          : Border.all(color: Colors.grey.shade100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.2 : 0.04,
                          ),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Today's progress",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            Text(
                              "$completedCount of $totalCount done",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                                color: isDark
                                    ? const Color(0xFF2DD4BF)
                                    : const Color(0xFF0F766E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: totalCount > 0
                                ? completedCount / totalCount
                                : 0.0,
                            backgroundColor: isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFF1F5F9),
                            color: const Color(0xFF2DD4BF),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: TodoFilterRow(
                    selectedFilter: _filter,
                    isDark: isDark,
                    onFilterChanged: (val) {
                      setState(() {
                        _filter = val;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(child: listWidget),
              ],
            );
          },
        ),
      ),
    );
  }
}
