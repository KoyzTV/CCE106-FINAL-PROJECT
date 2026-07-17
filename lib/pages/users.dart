import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../widgets/forms/app_text_field.dart';
import '../../widgets/buttons/app_primary_button.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/pagination_controls.dart';
import '../../widgets/common/role_badge.dart';
import '../../widgets/common/responsive_data_table.dart';
import '../../widgets/common/search_bar_widget.dart';
import '../../widgets/dialogs/confirm_dialog.dart';
import '../../widgets/cards/user_list_card.dart';
import '../../utils/responsive.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _searchController = TextEditingController();

  UserRole _selectedRole = UserRole.cashier;
  UserRole? _selectedFilterRole;
  bool _isCreatingUser = false;
  int _currentPage = 1;
  static const int _pageSize = 5;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _createUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCreatingUser = true);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final success = await userProvider.createStaffUser(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _selectedRole,
    );

    setState(() => _isCreatingUser = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Staff user created successfully!'),
          backgroundColor: context.colors.success,
        ),
      );
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _passwordController.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to create staff user.'),
          backgroundColor: context.colors.error,
        ),
      );
    }
  }

  void _showEditRoleDialog(UserModel user, UserProvider provider) {
    UserRole tempRole = user.role;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Edit Role for ${user.name}',
            style:
                AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 300,
            child: DropdownButtonFormField<UserRole>(
              value: tempRole,
              isExpanded: true,
              items: UserRole.values.map((role) {
                return DropdownMenuItem(
                  value: role,
                  child: Text(
                    role.name.toUpperCase(),
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setDialogState(() => tempRole = val);
                }
              },
              decoration: const InputDecoration(
                labelText: 'Role Selection',
                prefixIcon: Icon(Icons.badge_outlined),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              style: AppTypography.bodyMedium.copyWith(
                color: context.colors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                await provider.updateUserRole(user, tempRole);
                navigator.pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      body: LayoutBuilder(builder: (context, constraints) {
        final isDesktop = Responsive.isDesktopWidth(constraints.maxWidth);

        return isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildUserListPanel(userProvider, isDesktop),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    flex: 2,
                    child: _buildFormPanel(),
                  ),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildUserListPanel(userProvider, isDesktop),
                    const Divider(height: 32),
                    _buildFormPanel(),
                  ],
                ),
              );
      }),
    );
  }

  Widget _buildUserListPanel(UserProvider userProvider, bool isDesktop) {
    final filteredUsers = userProvider.filteredUsers;
    final totalPages =
        filteredUsers.isEmpty ? 1 : (filteredUsers.length / _pageSize).ceil();

    if (_currentPage > totalPages && totalPages > 0) {
      _currentPage = totalPages;
    }

    final startIndex = (_currentPage - 1) * _pageSize;
    final endIndex = startIndex + _pageSize;
    final paginatedUsers = filteredUsers.isEmpty
        ? <UserModel>[]
        : filteredUsers.sublist(
            startIndex,
            endIndex > filteredUsers.length ? filteredUsers.length : endIndex,
          );

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Staff Management',
            style: AppTypography.headlineMediumMobile
                .copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage store access credentials and roles',
            style: AppTypography.bodyMedium
                .copyWith(color: context.colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),

          isDesktop
              ? Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SearchBarWidget(
                        controller: _searchController,
                        hintText: 'Search by name or email...',
                        onChanged: (val) {
                          userProvider.setSearchQuery(val);
                          setState(() {
                            _currentPage = 1;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildRoleFilter(userProvider),
                    ),
                  ],
                )
              : Column(
                  children: [
                    SearchBarWidget(
                      controller: _searchController,
                      hintText: 'Search by name or email...',
                      onChanged: (val) {
                        userProvider.setSearchQuery(val);
                        setState(() {
                          _currentPage = 1;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: _buildRoleFilter(userProvider),
                    ),
                  ],
                ),
          const SizedBox(height: 24),

          // User table / card list
          if (!isDesktop)
            _buildUserListBody(userProvider, filteredUsers, paginatedUsers,
                totalPages, isDesktop)
          else
            Expanded(
              child: _buildUserListBody(userProvider, filteredUsers,
                  paginatedUsers, totalPages, isDesktop),
            ),
        ],
      ),
    );
  }

  Widget _buildRoleFilter(UserProvider userProvider) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<UserRole?>(
          value: _selectedFilterRole,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          hint: Text(
            'ALL ROLES',
            style: AppTypography.labelMedium.copyWith(
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          items: const [
            DropdownMenuItem<UserRole?>(
              value: null,
              child: Text(
                'ALL ROLES',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            DropdownMenuItem<UserRole?>(
              value: UserRole.admin,
              child: Text(
                'ADMIN',
                style: TextStyle(fontSize: 12),
              ),
            ),
            DropdownMenuItem<UserRole?>(
              value: UserRole.manager,
              child: Text(
                'MANAGER',
                style: TextStyle(fontSize: 12),
              ),
            ),
            DropdownMenuItem<UserRole?>(
              value: UserRole.cashier,
              child: Text(
                'CASHIER',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
          onChanged: (val) {
            userProvider.setRoleFilter(val);
            setState(() {
              _selectedFilterRole = val;
              _currentPage = 1;
            });
          },
          icon: Icon(
            Icons.arrow_drop_down,
            color: context.colors.onSurfaceVariant,
            size: 24,
          ),
          dropdownColor: context.colors.surfaceContainerLowest,
          style: AppTypography.bodyMedium.copyWith(
            color: context.colors.onSurface,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildUserListBody(
    UserProvider userProvider,
    List<UserModel> filteredUsers,
    List<UserModel> paginatedUsers,
    int totalPages,
    bool isDesktop,
  ) {
    if (userProvider.isLoading && filteredUsers.isEmpty) {
      return const AppLoading();
    }

    if (filteredUsers.isEmpty) {
      return const EmptyState(
        icon: Icons.people_outline,
        title: 'No staff members found',
        message: 'Create a new staff account using the form.',
      );
    }

    return Column(
      mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (!isDesktop)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: paginatedUsers.length,
            itemBuilder: (context, index) {
              final u = paginatedUsers[index];
              return UserListCard(
                user: u,
                onToggleActive: (val) async {
                  await userProvider.updateUserStatus(u, val);
                },
                onEditRole: () => _showEditRoleDialog(u, userProvider),
                onDelete: () {
                  showDialog(
                    context: context,
                    builder: (context) => ConfirmDialog(
                      title: 'Delete Staff Account',
                      content:
                          'Are you sure you want to delete ${u.name}? This will remove all their profile data.',
                      confirmText: 'Delete',
                      isDestructive: true,
                      onConfirm: () async {
                        await userProvider.deleteUser(u.id);
                      },
                    ),
                  );
                },
              );
            },
          )
        else
          Expanded(
            child: ResponsiveDataTable(
              columns: const [
                DataColumn(label: Text('Staff Member')),
                DataColumn(label: Text('Role')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: paginatedUsers.map((u) {
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundImage: u.profileImageUrl.isNotEmpty
                                ? NetworkImage(u.profileImageUrl)
                                : null,
                            child: u.profileImageUrl.isEmpty
                                ? const Icon(Icons.person, size: 18)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                u.name,
                                style: AppTypography.bodyMedium
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                u.email,
                                style: AppTypography.labelMedium.copyWith(
                                    color: context.colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(RoleBadge(role: u.role)),
                    DataCell(
                      Switch(
                        value: u.isActive,
                        activeColor: context.colors.success,
                        onChanged: (val) async {
                          await userProvider.updateUserStatus(u, val);
                        },
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit_outlined,
                                color: context.colors.primary, size: 20),
                            onPressed: () =>
                                _showEditRoleDialog(u, userProvider),
                            tooltip: 'Edit Role',
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline,
                                color: context.colors.error, size: 20),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => ConfirmDialog(
                                  title: 'Delete Staff Account',
                                  content:
                                      'Are you sure you want to delete ${u.name}? This will remove all their profile data.',
                                  confirmText: 'Delete',
                                  isDestructive: true,
                                  onConfirm: () async {
                                    await userProvider.deleteUser(u.id);
                                  },
                                ),
                              );
                            },
                            tooltip: 'Delete User',
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        if (totalPages > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: PaginationControls(
              currentPage: _currentPage,
              totalPages: totalPages,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _buildFormPanel() {
    return Container(
      color: context.colors.surfaceContainerLowest,
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Staff Account',
              style: AppTypography.headlineMediumMobile
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Register new staff profile directly in the database',
              style: AppTypography.bodyMedium
                  .copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            // Name Field
            AppTextField(
              controller: _nameController,
              hintText: 'Jane Doe',
              labelText: 'Full Name',
              prefixIcon: const Icon(Icons.person_outline),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Email Field
            AppTextField(
              controller: _emailController,
              hintText: 'jane@minimarket.com',
              labelText: 'Email Address',
              prefixIcon: const Icon(Icons.mail_outline),
              validator: (v) {
                if (v!.trim().isEmpty) return 'Required';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                    .hasMatch(v.trim())) return 'Invalid email';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone Field
            AppTextField(
              controller: _phoneController,
              hintText: '09123456789',
              labelText: 'Phone Number',
              prefixIcon: const Icon(Icons.call_outlined),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Role Dropdown - FIXED with proper styling
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: context.colors.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<UserRole>(
                  value: _selectedRole,
                  isExpanded: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  hint: Text(
                    'Select Role',
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  items: UserRole.values.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(
                        role.name.toUpperCase(),
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.colors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedRole = val);
                    }
                  },
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: context.colors.onSurfaceVariant,
                  ),
                  dropdownColor: context.colors.surfaceContainerLowest,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Password Field
            AppTextField(
              controller: _passwordController,
              hintText: '••••••••',
              labelText: 'Temporary Password',
              obscureText: true,
              prefixIcon: const Icon(Icons.lock_outline),
              validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
            ),
            const SizedBox(height: 28),

            AppPrimaryButton(
              text: 'Create Account',
              isLoading: _isCreatingUser,
              onPressed: _createUser,
            ),
          ],
        ),
      ),
    );
  }
}
