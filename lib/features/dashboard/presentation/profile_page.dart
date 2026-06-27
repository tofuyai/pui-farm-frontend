import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Profil'),
        backgroundColor: AppColors.systemBackground.withOpacity(0.85),
        border: Border(
          bottom: BorderSide(
            color: AppColors.separator.withOpacity(0.2),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final user = authProvider.user;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),

                      // Avatar & Name
                      _buildProfileHeader(user?.name ?? 'User', authProvider),

                      const SizedBox(height: 16),

                      // Account Info Section
                      _buildAccountSection(user, authProvider),

                      const SizedBox(height: 16),

                      // App Info Section
                      _buildAppInfoSection(),

                      const SizedBox(height: 32),

                      // Logout Button
                      _buildLogoutButton(context, authProvider),

                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String name, AuthProvider auth) {
    return Column(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryLight,
                AppColors.primaryDark,
              ],
            ),
            shape: BoxShape.circle,

            border: Border.all(
              color: CupertinoColors.white,
              width: 4,
            ),
          ),
          child: Center(
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                color: CupertinoColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: AppTextStyles.title2(color: AppColors.label).copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: auth.isAdmin
                ? AppColors.primary.withOpacity(0.12)
                : AppColors.secondary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            auth.isAdmin ? 'Administrator' : 'Karyawan',
            style: AppTextStyles.subheadline(
              color: auth.isAdmin ? AppColors.primary : AppColors.secondary,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSection(user, AuthProvider auth) {
    return CupertinoListSection.insetGrouped(
      header: Text(
        'INFORMASI AKUN',
        style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(
          letterSpacing: 0.5,
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: CupertinoColors.transparent,
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      children: [
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.person_fill, color: AppColors.primary, size: 20),
          ),
          title: const Text('Nama Lengkap'),
          additionalInfo: Text(
            user?.name ?? '-',
            style: const TextStyle(color: AppColors.secondaryLabel),
          ),
        ),
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.mail_solid, color: AppColors.info, size: 20),
          ),
          title: const Text('Email'),
          additionalInfo: Text(
            user?.email ?? '-',
            style: const TextStyle(color: AppColors.secondaryLabel),
          ),
        ),
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.phone_fill, color: AppColors.success, size: 20),
          ),
          title: const Text('Telepon'),
          additionalInfo: Text(
            user?.phone ?? '-',
            style: const TextStyle(color: AppColors.secondaryLabel),
          ),
        ),
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.shield_fill, color: AppColors.warning, size: 20),
          ),
          title: const Text('Peran'),
          additionalInfo: Text(
            auth.isAdmin ? 'Admin' : 'Karyawan',
            style: const TextStyle(color: AppColors.secondaryLabel),
          ),
        ),
      ],
    );
  }

  Widget _buildAppInfoSection() {
    return CupertinoListSection.insetGrouped(
      header: Text(
        'TENTANG',
        style: AppTextStyles.caption1(color: AppColors.secondaryLabel).copyWith(
          letterSpacing: 0.5,
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: CupertinoColors.transparent,
      decoration: BoxDecoration(
        color: AppColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      children: [
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.secondaryLabel.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.app_badge_fill, color: AppColors.secondaryLabel, size: 20),
          ),
          title: const Text('Versi'),
          additionalInfo: const Text(
            '1.0.0',
            style: TextStyle(color: AppColors.secondaryLabel),
          ),
        ),
        CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.secondaryLabel.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.building_2_fill, color: AppColors.secondaryLabel, size: 20),
          ),
          title: const Text('Sistem'),
          additionalInfo: const Text(
            'Bird Farm MIS',
            style: TextStyle(color: AppColors.secondaryLabel),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _showLogoutConfirmation(context, authProvider),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.systemBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.error.withOpacity(0.3), width: 0.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.square_arrow_right,
                color: AppColors.error,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Keluar',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context, AuthProvider authProvider) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(
          'Konfirmasi Keluar',
          style: AppTextStyles.title3(color: AppColors.label),
        ),
        message: Text(
          'Apakah Anda yakin ingin keluar dari sesi ini?',
          style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.pop(context); // Tutup action sheet
              await authProvider.logout();
              // Navigasi ke LoginPage ditangani otomatis oleh
              // listener AuthProvider di main.dart via navigatorKey
            },
            child: const Text('Keluar'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
      ),
    );
  }
}