import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_header.dart';
import 'diagnose_result_screen.dart';
import 'home_screen.dart';
import 'treatment_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  double _width(BuildContext context) => switch (Theme.of(context).platform) {
        TargetPlatform.windows ||
        TargetPlatform.macOS ||
        TargetPlatform.linux =>
          AppTheme.phoneWidth,
        _ => MediaQuery.sizeOf(context).width.clamp(0.0, AppTheme.phoneWidth),
      };

  Widget _page(Screen screen, double width) => switch (screen) {
        Screen.home => Center(
            child: Container(
              width: width,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: const HomeScreen(),
            ),
          ),
        Screen.diagnoseResult =>
          _scrollable(width, const DiagnoseResultScreen()),
        Screen.treatment => _scrollable(width, const TreatmentScreen()),
      };

  Widget _scrollable(double width, Widget child) => SingleChildScrollView(
        child: Center(
          child: Container(
            width: width,
            padding: const EdgeInsets.all(10),
            child: child,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final width = _width(context);
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      body: SafeArea(
        child: Column(
          children: [
            Center(
              child: SizedBox(
                width: width,
                child: AppHeader(
                  canGoBack: state.canGoBack,
                  onHome: state.goHome,
                  onBack: state.pop,
                ),
              ),
            ),
            Expanded(child: _page(state.currentScreen, width)),
          ],
        ),
      ),
    );
  }
}
