import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/app_bottom_nav.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.fab,
    this.showBack = true,
    this.bottomNavIndex,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? fab;
  final bool showBack;
  final int? bottomNavIndex;

  @override
  Widget build(BuildContext context) {
    final canPop = GoRouter.of(context).canPop();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: false,
        leading: showBack && canPop ? const BackButton() : null,
        actions: actions,
      ),
      floatingActionButton: fab,
      bottomNavigationBar: bottomNavIndex != null ? AppBottomNav(currentIndex: bottomNavIndex!) : null,
      body: SafeArea(child: body),
    );
  }
}
