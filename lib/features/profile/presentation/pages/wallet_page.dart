import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/domain/usecases/get_current_user.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的钱包')),
      body: FutureBuilder<User?>(
        future: GetIt.I<GetCurrentUser>().call(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (user == null) {
            return const Center(child: Text('请先登录'));
          }
          return ListView(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                color: AppTheme.primaryColor,
                child: Column(
                  children: [
                    const Text('余额', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text('¥${user.walletBalance.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                      ),
                      child: const Text('提现'),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('收支记录', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              ..._mockRecords.map((r) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: r['amount'] > 0
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      child: Icon(
                        r['amount'] > 0 ? Icons.arrow_downward : Icons.arrow_upward,
                        color: r['amount'] > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(r['title'] as String),
                    subtitle: Text(r['date'] as String),
                    trailing: Text(
                      '${r['amount'] > 0 ? '+' : ''}¥${(r['amount'] as num).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: r['amount'] > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }

  static final List<Map<String, dynamic>> _mockRecords = [
    {'title': '攻略被购买', 'date': '2025-03-28', 'amount': 9.9},
    {'title': '攻略被购买', 'date': '2025-03-25', 'amount': 9.9},
    {'title': '提现到支付宝', 'date': '2025-03-20', 'amount': -50.0},
    {'title': '攻略被购买', 'date': '2025-03-18', 'amount': 4.9},
    {'title': '攻略被购买', 'date': '2025-03-15', 'amount': 9.9},
  ];
}
