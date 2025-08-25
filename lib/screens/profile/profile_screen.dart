import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/todo_provider.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _pickProfileImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null && context.mounted) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.updateProfileImage(image.path);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil mise à jour'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.logout),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();
    }
  }

  Future<void> _forceSync(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final todoProvider = context.read<TodoProvider>();

    if (authProvider.currentUserId != null) {
      await todoProvider.forceSync(authProvider.currentUserId!);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Synchronisation forcée terminée'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.profile),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          children: [
            // Section profil
            _buildProfileSection(context),

            const SizedBox(height: AppSizes.paddingLarge),

            // Statistiques
            _buildStatsSection(),

            const SizedBox(height: AppSizes.paddingLarge),

            // Section état de l'app
            _buildAppStatusSection(),

            const SizedBox(height: AppSizes.paddingLarge),

            // Actions
            _buildActionsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return Column(
              children: [
                // Photo de profil
                GestureDetector(
                  onTap: () => _pickProfileImage(context),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage:
                            authProvider.currentUser?.profileImagePath != null
                                ? AssetImage(
                                    authProvider.currentUser!.profileImagePath!)
                                : null,
                        child:
                            authProvider.currentUser?.profileImagePath == null
                                ? const Icon(
                                    Icons.person,
                                    size: 50,
                                    color: AppColors.primary,
                                  )
                                : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.paddingMedium),

                // Email
                Text(
                  authProvider.currentUser?.email ?? 'Utilisateur',
                  style: AppStyles.titleMedium,
                ),

                const SizedBox(height: AppSizes.paddingSmall),

                Text(
                  'Membre depuis ${DateTime.now().year}',
                  style: AppStyles.caption,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Consumer<TodoProvider>(
          builder: (context, todoProvider, child) {
            final stats = todoProvider.getTodoStats();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Statistiques',
                  style: AppStyles.titleMedium,
                ),
                const SizedBox(height: AppSizes.paddingMedium),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Total',
                        stats['total']?.toString() ?? '0',
                        Icons.list_alt,
                        AppColors.primary,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Terminées',
                        stats['completed']?.toString() ?? '0',
                        Icons.check_circle,
                        AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.paddingMedium),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'En cours',
                        stats['pending']?.toString() ?? '0',
                        Icons.pending_actions,
                        AppColors.warning,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Aujourd\'hui',
                        stats['today']?.toString() ?? '0',
                        Icons.today,
                        AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      margin: const EdgeInsets.all(AppSizes.paddingSmall),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: AppSizes.iconMedium),
          const SizedBox(height: AppSizes.paddingSmall),
          Text(
            value,
            style: AppStyles.titleMedium.copyWith(color: color),
          ),
          Text(
            label,
            style: AppStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildAppStatusSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'État de l\'application',
              style: AppStyles.titleMedium,
            ),

            const SizedBox(height: AppSizes.paddingMedium),

            // Connectivité
            Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    appProvider.isOnline ? Icons.wifi : Icons.wifi_off,
                    color: appProvider.isOnline
                        ? AppColors.success
                        : AppColors.error,
                  ),
                  title: Text(appProvider.connectivityStatus),
                  subtitle: Text(
                    appProvider.isOnline
                        ? 'Connexion internet active'
                        : 'Pas de connexion internet',
                  ),
                );
              },
            ),

            // Synchronisation
            Consumer<TodoProvider>(
              builder: (context, todoProvider, child) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    todoProvider.isSyncing ? Icons.sync : Icons.cloud_done,
                    color: todoProvider.isSyncing
                        ? AppColors.warning
                        : AppColors.success,
                  ),
                  title: Text(todoProvider.syncStatus?.statusMessage ??
                      'Synchronisation'),
                  subtitle: Text(
                    todoProvider.unsyncedCount > 0
                        ? '${todoProvider.unsyncedCount} tâches en attente'
                        : 'Toutes les tâches sont synchronisées',
                  ),
                );
              },
            ),

            // Position et météo
            Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const Icon(Icons.location_on, color: AppColors.primary),
                  title: Text(appProvider.locationDisplay),
                  subtitle: Text(appProvider.weatherDisplay),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context) {
    return Column(
      children: [
        // Forcer la synchronisation
        Card(
          child: ListTile(
            leading: const Icon(Icons.sync, color: AppColors.primary),
            title: const Text('Forcer la synchronisation'),
            subtitle: const Text('Synchroniser manuellement avec le serveur'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _forceSync(context),
          ),
        ),

        const SizedBox(height: AppSizes.paddingMedium),

        // Déconnexion
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text(
              AppStrings.logout,
              style: TextStyle(color: AppColors.error),
            ),
            subtitle: const Text('Se déconnecter de l\'application'),
            trailing:
                const Icon(Icons.arrow_forward_ios, color: AppColors.error),
            onTap: () => _showLogoutDialog(context),
          ),
        ),
      ],
    );
  }
}
