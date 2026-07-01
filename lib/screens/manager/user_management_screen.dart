import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/user_provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fetch users when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Show dialog to Add or Edit User
  void _showUserFormDialog(BuildContext context, {User? user}) {
    final isEdit = user != null;
    final formKey = GlobalKey<FormState>();
    
    // Form fields
    String name = user?.name ?? '';
    String email = user?.email ?? '';
    String role = user?.role ?? 'User';
    bool isActive = user?.isActive ?? true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E2F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                isEdit ? 'Chỉnh sửa tài khoản' : 'Thêm tài khoản mới',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Name Input
                        TextFormField(
                          initialValue: name,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Họ và tên', Icons.person),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Họ tên không được để trống';
                            }
                            return null;
                          },
                          onSaved: (value) => name = value!.trim(),
                        ),
                        const SizedBox(height: 16),
                        
                        // Email Input
                        TextFormField(
                          initialValue: email,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Email/Tài khoản', Icons.email),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email không được để trống';
                            }
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(value)) {
                              return 'Định dạng Email không hợp lệ';
                            }
                            return null;
                          },
                          onSaved: (value) => email = value!.trim(),
                        ),
                        const SizedBox(height: 16),
                        
                        // Role Dropdown Selection
                        DropdownButtonFormField<String>(
                          value: role,
                          dropdownColor: const Color(0xFF2A2A40),
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Phân quyền', Icons.shield),
                          items: const [
                            DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                            DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                            DropdownMenuItem(value: 'User', child: Text('User')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => role = value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Status Switch
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Trạng thái hoạt động',
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                            Switch(
                              value: isActive,
                              activeThumbColor: Colors.tealAccent,
                              activeTrackColor: Colors.tealAccent.withValues(alpha: 0.3),
                              inactiveThumbColor: Colors.grey,
                              inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
                              onChanged: (value) {
                                setDialogState(() => isActive = value);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy', style: TextStyle(color: Colors.white54, fontSize: 16)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: const Color(0xFF1E1E2F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      
                      final userProvider = context.read<UserProvider>();
                      bool success;
                      
                      if (isEdit) {
                        final updatedUser = user.copyWith(
                          name: name,
                          email: email,
                          role: role,
                          isActive: isActive,
                        );
                        success = await userProvider.updateUser(updatedUser);
                      } else {
                        final newUser = User(
                          id: '', // Generated by Service
                          name: name,
                          email: email,
                          role: role,
                          isActive: isActive,
                        );
                        success = await userProvider.addUser(newUser);
                      }
                      
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                        
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isEdit ? 'Cập nhật tài khoản thành công!' : 'Tạo tài khoản mới thành công!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          // Error snackbar is triggered by listener or manually
                          final err = userProvider.errorMessage ?? 'Thao tác thất bại';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(err),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      }
                    }
                  },
                  child: Text(
                    isEdit ? 'Lưu thay đổi' : 'Thêm mới', 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Show delete confirmation dialog
  void _showDeleteConfirmDialog(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E2F),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.amberAccent, size: 28),
              SizedBox(width: 8),
              Text('Xác nhận xóa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Bạn có chắc chắn muốn xóa tài khoản "${user.name}" (${user.email}) khỏi hệ thống?',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Bỏ qua', style: TextStyle(color: Colors.white54, fontSize: 16)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () async {
                final userProvider = context.read<UserProvider>();
                final success = await userProvider.deleteUser(user.id);
                
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Xóa tài khoản thành công!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    final err = userProvider.errorMessage ?? 'Xóa tài khoản thất bại';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                }
              },
              child: const Text('Xóa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _buildInputDecoration(String hintText, IconData icon) {
    return InputDecoration(
      labelText: hintText,
      labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.tealAccent, size: 20),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white10),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.tealAccent),
        borderRadius: BorderRadius.circular(14),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.redAccent),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.redAccent),
        borderRadius: BorderRadius.circular(14),
      ),
      filled: true,
      fillColor: const Color(0xFF2A2A40),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          // Calculate User Stats for Dashboard UI Cards (unfiltered data)
          final totalCount = provider.allUsers.length;
          final activeCount = provider.allUsers.where((u) => u.isActive).length;
          final inactiveCount = totalCount - activeCount;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Appbar title
                  const SizedBox(height: 4),
                  const Text(
                    'QUẢN LÝ THÀNH VIÊN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Dashboard stats layout
                  _buildDashboardStats(totalCount, activeCount, inactiveCount),
                  const SizedBox(height: 24),

                  // Search and Actions Group bar
                  _buildSearchAndActionBar(context, provider),
                  const SizedBox(height: 16),

                  // Error notice panel if error occurs
                  if (provider.errorMessage != null) _buildErrorBanner(context, provider),

                  // User list area
                  Expanded(
                    child: _buildUserListContent(context, provider),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.tealAccent,
        foregroundColor: const Color(0xFF0F0F1A),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Thêm tài khoản', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showUserFormDialog(context),
      ),
    );
  }

  Widget _buildDashboardStats(int total, int active, int inactive) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Tổng cộng',
            '$total',
            Icons.people_alt,
            const Color(0xFF6A11CB),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Đang hoạt động',
            '$active',
            Icons.supervised_user_circle,
            const Color(0xFF11998e),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Bị vô hiệu hóa',
            '$inactive',
            Icons.person_off_rounded,
            const Color(0xffff5300)
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(icon, size: 50, color: Colors.white10),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndActionBar(BuildContext context, UserProvider provider) {
    return Row(
      children: [
        // Search Input field
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2F),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => provider.setSearchQuery(val),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo tên, email, chức vụ...',
                hintStyle: const TextStyle(color: Colors.white24),
                prefixIcon: const Icon(Icons.search, color: Colors.tealAccent, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white38),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Reload Button
        Container(
          height: 52,
          width: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2F),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.tealAccent),
            tooltip: 'Tải lại danh sách',
            onPressed: () => provider.loadUsers(),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(BuildContext context, UserProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              provider.errorMessage!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.redAccent, size: 18),
            onPressed: () => provider.clearError(),
          ),
        ],
      ),
    );
  }

  Widget _buildUserListContent(BuildContext context, UserProvider provider) {
    if (provider.isLoading && provider.users.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.tealAccent)),
      );
    }

    if (provider.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.white.withValues(alpha: 0.15)),
            const SizedBox(height: 12),
            Text(
              provider.searchQuery.isNotEmpty ? 'Không tìm thấy kết quả phù hợp' : 'Danh sách trống',
              style: const TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: provider.users.length,
      padding: const EdgeInsets.only(bottom: 80),
      itemBuilder: (context, index) {
        final user = provider.users[index];
        return _buildUserCard(context, user);
      },
    );
  }

  Widget _buildUserCard(BuildContext context, User user) {
    // Generate role badge color
    Color badgeColor;
    Color badgeTextColor;
    switch (user.role.toLowerCase()) {
      case 'admin':
        badgeColor = const Color(0xFFFEE2E2);
        badgeTextColor = Colors.redAccent;
        break;
      case 'manager':
        badgeColor = const Color(0xFFDBEAFE);
        badgeTextColor = Colors.blueAccent;
        break;
      default:
        badgeColor = const Color(0xFFDCFCE7);
        badgeTextColor = Colors.green;
        break;
    }

    // Avatar Color Gradient background based on initials
    final initials = user.name.split(' ').map((name) => name[0]).take(2).join().toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
      ),
      child: Row(
        children: [
          // Elegant Initials Avatar with Gradient outline
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0072FF).withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // User Info Detail column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Role Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        user.role,
                        style: TextStyle(
                          color: badgeTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Active Status Dot indicator
                    Container(
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: user.isActive ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      user.isActive ? 'Hoạt động' : 'Tạm khóa',
                      style: TextStyle(
                        color: user.isActive ? Colors.green : Colors.red,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Operations Action Button set
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Edit button
              ClipOval(
                child: Material(
                  color: Colors.transparent,
                  child: IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Colors.tealAccent, size: 22),
                    tooltip: 'Chỉnh sửa',
                    onPressed: () => _showUserFormDialog(context, user: user),
                  ),
                ),
              ),
              // Delete button
              ClipOval(
                child: Material(
                  color: Colors.transparent,
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                    tooltip: 'Xóa tài khoản',
                    onPressed: () => _showDeleteConfirmDialog(context, user),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
