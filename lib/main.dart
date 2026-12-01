import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/warga_provider.dart';
import 'screens/auth/auth_gate.dart';
import 'services/auth_service.dart';
import 'services/warga_service.dart';
import 'utils/app_theme.dart';
import 'providers/iuran_provider.dart';
import 'services/iuran_service.dart';
import 'providers/surat_provider.dart';
import 'services/surat_service.dart';
import 'providers/pengumuman_provider.dart';
import 'services/pengumuman_service.dart';
import 'providers/dashboard_provider.dart';
import 'providers/pengguna_provider.dart';
import 'services/pengguna_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const RukunKitaApp());
}

class RukunKitaApp extends StatelessWidget {
  const RukunKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())),
        ChangeNotifierProvider(create: (_) => WargaProvider(WargaService())),
        ChangeNotifierProvider(create: (_) => IuranProvider(IuranService())),
        ChangeNotifierProvider(create: (_) => SuratProvider(SuratService())),
        ChangeNotifierProvider(create: (_) => PengumumanProvider(PengumumanService())),
        ChangeNotifierProvider(create: (_) => PenggunaProvider(PenggunaService())),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(
            WargaService(),
            IuranService(),
            SuratService(),
            PengumumanService(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Rukun Kita',
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}