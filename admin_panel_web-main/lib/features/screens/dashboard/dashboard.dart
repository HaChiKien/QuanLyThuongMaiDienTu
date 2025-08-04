import 'package:ecommerce_admin_panel/features/screens/dashboard/widget/charts_section.dart';
import 'package:ecommerce_admin_panel/features/screens/dashboard/widget/recent_orders_card.dart';
import 'package:ecommerce_admin_panel/features/screens/dashboard/widget/top_cards.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        title: const Text("Tổng quan", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.only(right: 16.0, left: 16),
        child: Column(
          children: const [
            TopCards(),
            SizedBox(height: 10),
            ChartsSection(),
            SizedBox(height: 10),
            RecentOrdersCard(),
          ],
        ),
      ),
    );
  }
}
