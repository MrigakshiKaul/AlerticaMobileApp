import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class SafetyDashboard extends StatelessWidget {
  const SafetyDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_ChartData> chartData = [
      _ChartData('Population Density', 68, 60),
      _ChartData('Criminal Background', 17, 20),
      _ChartData('Lighting', 15, 25),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Safety Dashboard"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Safety Parameters Comparison",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(),
                primaryYAxis: NumericAxis(minimum: 0, maximum: 100, interval: 20),
                legend: Legend(isVisible: true, position: LegendPosition.bottom),
                tooltipBehavior: TooltipBehavior(enable: true),
                series: <CartesianSeries<_ChartData, String>>[ // Updated to use CartesianSeries
                  ColumnSeries<_ChartData, String>(
                    name: 'Actual',
                    dataSource: chartData,
                    xValueMapper: (_ChartData data, _) => data.parameter,
                    yValueMapper: (_ChartData data, _) => data.actualValue,
                    color: Colors.green,
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                  ),
                  ColumnSeries<_ChartData, String>(
                    name: 'Average',
                    dataSource: chartData,
                    xValueMapper: (_ChartData data, _) => data.parameter,
                    yValueMapper: (_ChartData data, _) => data.averageValue,
                    color: Colors.grey,
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data Model for Chart
class _ChartData {
  _ChartData(this.parameter, this.actualValue, this.averageValue);
  final String parameter;
  final double actualValue;
  final double averageValue;
}
