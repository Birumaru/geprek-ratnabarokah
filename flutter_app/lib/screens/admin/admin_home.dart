import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/session.dart';
import 'admin_menu.dart';
import 'admin_orders.dart';
import 'admin_summary.dart';

/// Dashboard Admin: Pesanan Masuk, Kelola Menu, Ringkasan, Logout.
class AdminHome extends StatelessWidget {
  const AdminHome({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard Admin'),
          actions: [
            IconButton(tooltip: 'Logout', icon: const Icon(Icons.logout), onPressed: () => context.read<Session>().logout()),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Color(0xFFF5B335),
            tabs: [Tab(text: 'Pesanan'), Tab(text: 'Menu'), Tab(text: 'Ringkasan')],
          ),
        ),
        body: const TabBarView(children: [AdminOrdersTab(), AdminMenuTab(), AdminSummaryTab()]),
      ),
    );
  }
}
