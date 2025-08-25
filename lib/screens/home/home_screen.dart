import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/todo_provider.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/todo_item_widget.dart';
import '../../widgets/glassmorphism_container.dart';
import '../profile/profile_screen.dart';
import 'add_todo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final todoProvider = context.read<TodoProvider>();
    final appProvider = context.read<AppProvider>();

    if (authProvider.currentUserId != null) {
      await todoProvider.loadTodos(authProvider.currentUserId!);
      await appProvider.updateLocation();
      await appProvider.updateWeather();
    }
  }

  Future<void> _handleRefresh() async {
    final authProvider = context.read<AuthProvider>();
    final todoProvider = context.read<TodoProvider>();
    final appProvider = context.read<AppProvider>();

    if (authProvider.currentUserId != null) {
      await Future.wait([
        todoProvider.refresh(authProvider.currentUserId!),
        appProvider.refreshAll(),
      ]);
    }
  }

  void _showAddTodoDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTodoScreen()),
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Fond glassmorphisme
            Positioned.fill(
              child: Image.asset(
                'assets/images/ucad-coud.png',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            Positioned.fill(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingLarge),
                  child: GlassmorphismContainer(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height,
                    borderRadius: 32,
                    blur: 16,
                    child: Column(
                      children: [
                        _buildHeader(),
                        _buildSearchBar(),
                        _buildStatsRow(),
                        _buildTabBar(),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildAllTodos(),
                              _buildPendingTodos(),
                              _buildCompletedTodos(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        backgroundColor: AppColors.primary.withOpacity(0.8),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppSizes.borderRadiusLarge),
          bottomRight: Radius.circular(AppSizes.borderRadiusLarge),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.appName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return Text(
                        'Bonjour ${authProvider.currentUser?.email ?? 'Utilisateur'}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      );
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  // Météo
                  Consumer<AppProvider>(
                    builder: (context, appProvider, child) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingMedium,
                          vertical: AppSizes.paddingSmall,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(AppSizes.borderRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wb_sunny,
                                color: Colors.white, size: 16),
                            const SizedBox(width: AppSizes.paddingSmall),
                            Text(
                              appProvider.weatherDisplay,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(width: AppSizes.paddingMedium),

                  // Bouton profil
                  GestureDetector(
                    onTap: _navigateToProfile,
                    child: Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          backgroundImage: authProvider
                                      .currentUser?.profileImagePath !=
                                  null
                              ? AssetImage(
                                  authProvider.currentUser!.profileImagePath!)
                              : null,
                          child:
                              authProvider.currentUser?.profileImagePath == null
                                  ? const Icon(Icons.person,
                                      color: AppColors.primary)
                                  : null,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingMedium),

          // Statut de synchronisation
          Consumer<TodoProvider>(
            builder: (context, todoProvider, child) {
              if (todoProvider.syncStatus != null) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingMedium,
                    vertical: AppSizes.paddingSmall,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        todoProvider.syncStatus!.statusIcon,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(width: AppSizes.paddingSmall),
                      Text(
                        todoProvider.syncStatus!.statusMessage,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: AppStrings.searchTodos,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadius),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) => setState(() {}),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
      child: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          final stats = todoProvider.getTodoStats();
          return Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total',
                  stats['total']?.toString() ?? '0',
                  Icons.list_alt,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: _buildStatCard(
                  'En cours',
                  stats['pending']?.toString() ?? '0',
                  Icons.pending_actions,
                  AppColors.warning,
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: _buildStatCard(
                  'Terminées',
                  stats['completed']?.toString() ?? '0',
                  Icons.check_circle,
                  AppColors.success,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppSizes.iconMedium),
            const SizedBox(height: AppSizes.paddingSmall),
            Text(
              value,
              style: AppStyles.titleMedium.copyWith(color: color),
            ),
            Text(
              title,
              style: AppStyles.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicator: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSizes.borderRadius),
        ),
        tabs: const [
          Tab(text: 'Toutes'),
          Tab(text: 'En cours'),
          Tab(text: 'Terminées'),
        ],
      ),
    );
  }

  Widget _buildAllTodos() {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, child) {
        final todos = _searchController.text.isEmpty
            ? todoProvider.todos
            : todoProvider.searchTodos(_searchController.text);

        return _buildTodoList(todos);
      },
    );
  }

  Widget _buildPendingTodos() {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, child) {
        final todos = _searchController.text.isEmpty
            ? todoProvider.pendingTodos
            : todoProvider
                .searchTodos(_searchController.text)
                .where((todo) => !todo.isDone)
                .toList();

        return _buildTodoList(todos);
      },
    );
  }

  Widget _buildCompletedTodos() {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, child) {
        final todos = _searchController.text.isEmpty
            ? todoProvider.completedTodos
            : todoProvider
                .searchTodos(_searchController.text)
                .where((todo) => todo.isDone)
                .toList();

        return _buildTodoList(todos);
      },
    );
  }

  Widget _buildTodoList(List todos) {
    if (todos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 64,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: AppSizes.paddingMedium),
            Text(
              AppStrings.noTodos,
              style: AppStyles.bodyLarge,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        itemCount: todos.length,
        itemBuilder: (context, index) {
          return TodoItemWidget(todo: todos[index]);
        },
      ),
    );
  }
}
