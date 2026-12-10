import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'application/diagnose_use_case.dart';
import 'infrastructure/diagnoser_factory.dart';
import 'infrastructure/open_meteo_client.dart';
import 'infrastructure/treatment_repo.dart';
import 'presentation/screens/main_screen.dart';
import 'presentation/theme.dart';
import 'presentation/state/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final treatmentRepo = await JsonTreatmentRepository.load();
    final climateRepo = OpenMeteoClient();
    final diagnoser = await DiagnoserFactory.build(
      treatments: treatmentRepo,
      climateRepo: climateRepo,
    );
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()),
          Provider.value(value: DiagnoseUseCase(diagnoser)),
        ],
        child: const GlycineVisionApp(),
      ),
    );
  } catch (e) {
    runApp(MaterialApp(
      home: Scaffold(body: Center(child: Text('Error al iniciar: $e'))),
    ));
  }
}

class GlycineVisionApp extends StatelessWidget {
  const GlycineVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glycine Vision DSS',
      theme: AppTheme.themeData(),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
