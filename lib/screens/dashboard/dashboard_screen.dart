import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import '../iuran/iuran_screen.dart';
import '../pengguna/pengguna_screen.dart';
import '../pengumuman/pengumuman_screen.dart';
import '../profil/profil_screen.dart';
import '../surat/surat_screen.dart';
import '../warga/warga_list_screen.dart';

// Satu kartu menu di dashboard.
class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget Function() page;
  const _MenuItem(this.title, this.subtitle, this.icon, this.page);
}

// Satu kartu angka ringkasan.
class _Stat {
  final String label;
  final String value;
  final IconData icon;
  const _Stat(this.label, this.value, this.icon);
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardProvider _dash;

  @override
  void initState() {
    super.initState();
    _dash = context.read<DashboardProvider>();
    final user = context.read<AuthProvider>().user;
    if (user != null) _dash.start(user);
  }

  @override
  void dispose() {
    _dash.stop();
    super.dispose();
  }

  List<_MenuItem> _menusFor(AppUser user) {
    return [
      if (user.canViewWarga)
        _MenuItem('Data Warga', 'Lihat data warga', Icons.groups_rounded,
            () => const WargaListScreen()),
      _MenuItem(
        user.canManageIuran ? 'Kelola Iuran' : 'Iuran Kas',
        user.canManageIuran ? 'Verifikasi pembayaran' : 'Tagihan dan bayar',
        Icons.account_balance_wallet_rounded,
        () => const IuranScreen(),
      ),
      _MenuItem(
        user.canApproveSurat ? 'Persetujuan Surat' : 'Ajukan Surat',
        user.canApproveSurat ? 'Setujui atau tolak' : 'Surat pengantar dll.',
        Icons.description_rounded,
        () => const SuratScreen(),
      ),
      _MenuItem(
        user.canManageAnnouncement ? 'Kelola Pengumuman' : 'Pengumuman',
        'Kabar dari lingkungan',
        Icons.campaign_rounded,
        () => const PengumumanScreen(),
      ),
      if (user.canChangeRole)
        _MenuItem('Kelola Pengguna', 'Atur role pengguna',
            Icons.manage_accounts_rounded, () => const PenggunaScreen()),
      _MenuItem('Profil', 'Akun saya', Icons.person_rounded,
          () => const ProfilScreen()),
    ];
  }

  List<_Stat> _statsFor(AppUser user, DashboardProvider d) {
    String n(int? v) => v == null ? '–' : v.toString();
    return [
      if (user.canViewWarga)
        _Stat('Warga', n(d.jumlahWarga), Icons.groups_rounded),
      if (user.canViewAllIuran)
        _Stat(
          'Total kas',
          d.totalKas == null ? '–' : rupiah(d.totalKas!),
          Icons.savings_rounded,
        ),
      if (user.canViewAllIuran)
        _Stat('Belum bayar', n(d.belumBayar), Icons.hourglass_bottom_rounded)
      else if (user.isWarga)
        _Stat('Tagihan belum bayar', n(d.belumBayar),
            Icons.hourglass_bottom_rounded),
      _Stat(
        user.canApproveSurat ? 'Surat menunggu' : 'Surat saya menunggu',
        n(d.suratMenunggu),
        Icons.pending_actions_rounded,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    // Pengaman: kalau data belum ada, tampilkan loading.
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final d = context.watch<DashboardProvider>();
    final menus = _menusFor(user);
    final stats = _statsFor(user, d);
    final p = d.pengumumanTerbaru;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rukun Kita',
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Kartu sapaan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.teal, AppColors.tealDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selamat datang,',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.8))),
                const SizedBox(height: 4),
                Text(user.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(user.roleLabel,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Ringkasan angka
          const Text('Ringkasan',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              for (final s in stats)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(s.icon, color: AppColors.teal),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                s.value,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            Text(
                              s.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.ink.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // Pengumuman terbaru
          const Text('Pengumuman terbaru',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PengumumanScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: !d.pengumumanSiap
                    ? const Text('Memuat...')
                    : p == null
                        ? Text(
                            'Belum ada pengumuman.',
                            style: TextStyle(
                              color: AppColors.ink.withValues(alpha: 0.65),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.judul,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.createdAt == null
                                    ? 'Baru saja'
                                    : tanggal(p.createdAt!),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.ink.withValues(alpha: 0.6),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.isi,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Menu
          const Text('Menu',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              for (final m in menus)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => m.page()),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.teal.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(m.icon, color: AppColors.teal),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink)),
                              const SizedBox(height: 2),
                              Text(m.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.ink
                                          .withValues(alpha: 0.6))),
                            ],
                          ),
                        ],
                      ),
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