import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import '../../providers/transaction_provider.dart';
import '../../providers/waste_provider.dart';
import '../../utils/constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedPeriod = 'month';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final transactionProvider = context.read<TransactionProvider>();
    final wasteProvider = context.read<WasteProvider>();
    
    await Future.wait([
      transactionProvider.fetchAllTransactions(),
      wasteProvider.fetchWasteTypes(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export - Coming Soon')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period Selector
              _buildPeriodSelector(),
              const SizedBox(height: 24),

              // KPI Cards
              _buildKPICards(),
              const SizedBox(height: 24),

              // Transaction Trend Chart
              _buildSectionTitle('Trend Transaksi'),
              const SizedBox(height: 12),
              _buildTransactionTrendChart(),
              const SizedBox(height: 24),

              // Waste Category Distribution
              _buildSectionTitle('Distribusi Kategori Sampah'),
              const SizedBox(height: 12),
              _buildWasteCategoryChart(),
              const SizedBox(height: 24),

              // Top Performers
              _buildSectionTitle('Top Warga Aktif'),
              const SizedBox(height: 12),
              _buildTopPerformersTable(),
              const SizedBox(height: 24),

              // Waste Type Performance
              _buildSectionTitle('Performa Jenis Sampah'),
              const SizedBox(height: 12),
              _buildWasteTypePerformance(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Periode Waktu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Hari Ini'),
                  selected: _selectedPeriod == 'day',
                  onSelected: (selected) {
                    setState(() => _selectedPeriod = 'day');
                  },
                ),
                ChoiceChip(
                  label: const Text('Minggu Ini'),
                  selected: _selectedPeriod == 'week',
                  onSelected: (selected) {
                    setState(() => _selectedPeriod = 'week');
                  },
                ),
                ChoiceChip(
                  label: const Text('Bulan Ini'),
                  selected: _selectedPeriod == 'month',
                  onSelected: (selected) {
                    setState(() => _selectedPeriod = 'month');
                  },
                ),
                ChoiceChip(
                  label: const Text('Tahun Ini'),
                  selected: _selectedPeriod == 'year',
                  onSelected: (selected) {
                    setState(() => _selectedPeriod = 'year');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKPICards() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final stats = _calculateStats(provider.transactions);
        
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildKPICard(
                    'Total Revenue',
                    'Rp ${_formatNumber(stats['revenue']!.toInt())}',
                    stats['revenueGrowth']!,
                    Icons.attach_money,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildKPICard(
                    'Total Transaksi',
                    stats['transactionCount']!.toInt().toString(),
                    stats['transactionGrowth']!,
                    Icons.receipt_long,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildKPICard(
                    'Volume Sampah',
                    '${stats['weight']!.toStringAsFixed(1)} kg',
                    stats['weightGrowth']!,
                    Icons.scale,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildKPICard(
                    'Rata-rata/Transaksi',
                    'Rp ${_formatNumber(stats['avgTransaction']!.toInt())}',
                    0.0,
                    Icons.trending_up,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildKPICard(
    String title,
    String value,
    double growth,
    IconData icon,
    Color color,
  ) {
    final isPositive = growth >= 0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textLight,
                        ),
                  ),
                ),
                Icon(icon, color: color, size: 24),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (growth != 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: isPositive ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${growth.abs().toStringAsFixed(1)}% vs bulan lalu',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isPositive ? Colors.green : Colors.red,
                        ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTrendChart() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final chartData = _prepareChartData(provider.transactions);
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: _buildSimpleLineChart(chartData),
                ),
                const SizedBox(height: 16),
                Text(
                  'Grafik menunjukkan jumlah transaksi per hari dalam 7 hari terakhir',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textLight,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSimpleLineChart(List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return Center(
        child: Text(
          'Belum ada data',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey,
              ),
        ),
      );
    }

    final maxValue = data.map((e) => e['value'] as int).reduce((a, b) => a > b ? a : b);
    
    return CustomPaint(
      painter: LineChartPainter(data, maxValue),
      child: Container(),
    );
  }

  Widget _buildWasteCategoryChart() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final distribution = provider.getWasteTypeDistribution();
        
        if (distribution.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Belum ada data')),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: distribution.entries.map((entry) {
                final total = distribution.values.reduce((a, b) => a + b);
                final percentage = (entry.value / total * 100);
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            '${entry.value.toStringAsFixed(1)} kg (${percentage.toStringAsFixed(1)}%)',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getCategoryColor(entry.key),
                        ),
                        minHeight: 8,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopPerformersTable() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final topUsers = _getTopUsers(provider.transactions);
        
        return Card(
          child: Column(
            children: [
              ...topUsers.asMap().entries.map((entry) {
                final index = entry.key;
                final user = entry.value;
                
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: index < 3 
                        ? [Colors.amber, Colors.grey, Colors.brown][index]
                        : Colors.blue,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(user['name'] as String),
                  subtitle: Text(
                    '${user['count']} transaksi • ${user['weight']} kg',
                  ),
                  trailing: Text(
                    'Rp ${_formatNumber(user['revenue'] as int)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                  ),
                );
              }),
              if (topUsers.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Belum ada data'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWasteTypePerformance() {
    return Consumer2<TransactionProvider, WasteProvider>(
      builder: (context, transactionProvider, wasteProvider, child) {
        final distribution = transactionProvider.getWasteTypeDistribution();
        
        if (distribution.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Belum ada data')),
            ),
          );
        }
        
        return Card(
          child: Column(
            children: distribution.entries.map((entry) {
              return ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: _getCategoryColor(entry.key),
                ),
                title: Text(entry.key),
                subtitle: LinearProgressIndicator(
                  value: entry.value / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getCategoryColor(entry.key),
                  ),
                ),
                trailing: Text(
                  '${entry.value.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  // Helper Methods
  Map<String, double> _calculateStats(List transactions) {
    // Simple mock calculation - replace with actual logic
    return {
      'revenue': 12500000,
      'revenueGrowth': 15.5,
      'transactionCount': 245,
      'transactionGrowth': 12.3,
      'weight': 1250.5,
      'weightGrowth': 8.7,
      'avgTransaction': 51020,
    };
  }

  List<Map<String, dynamic>> _prepareChartData(List transactions) {
    // Mock data for last 7 days
    return List.generate(7, (index) {
      final date = DateTime.now().subtract(Duration(days: 6 - index));
      return {
        'label': DateFormat('dd/MM').format(date),
        'value': 10 + (index * 5) % 30,
      };
    });
  }

  List<Map<String, dynamic>> _getTopUsers(List transactions) {
    // Mock top users
    return [
      {'name': 'Budi Santoso', 'count': 45, 'weight': 123.5, 'revenue': 495000},
      {'name': 'Ani Wijaya', 'count': 38, 'weight': 98.3, 'revenue': 392000},
      {'name': 'Dewi Lestari', 'count': 32, 'weight': 87.2, 'revenue': 348000},
      {'name': 'Eko Prasetyo', 'count': 28, 'weight': 76.8, 'revenue': 307000},
      {'name': 'Fitri Handayani', 'count': 25, 'weight': 68.9, 'revenue': 275000},
    ];
  }

  Color _getCategoryColor(String category) {
    final colors = {
      'Plastik': Colors.blue,
      'Kertas': Colors.orange,
      'Logam': Colors.grey,
      'Kaca': Colors.cyan,
      'Organik': Colors.green,
    };
    return colors[category] ?? Colors.purple;
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}

// Custom Line Chart Painter
class LineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final int maxValue;

  LineChartPainter(this.data, this.maxValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    // Draw grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    if (data.isEmpty) return;

    final path = Path();
    final points = <Offset>[];
    final spacing = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final value = data[i]['value'] as int;
      final x = i * spacing;
      final y = size.height - (value / maxValue * size.height);
      
      points.add(Offset(x, y));
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw line
    canvas.drawPath(path, paint);

    // Draw points
    for (final point in points) {
      canvas.drawCircle(point, 5, pointPaint);
    }

    // Draw labels
    for (int i = 0; i < data.length; i++) {
      final label = data[i]['label'] as String;
      final textSpan = TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 10,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textAlign: ui.TextAlign.center,
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(i * spacing - 15, size.height + 5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}