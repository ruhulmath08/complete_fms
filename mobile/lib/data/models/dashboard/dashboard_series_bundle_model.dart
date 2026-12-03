import 'package:mobile/data/models/dashboard/dashboard_series_point_model.dart';
import 'package:mobile/data/models/dashboard/egg_graph_point_model.dart';

class DashboardSeriesBundleModel {
  const DashboardSeriesBundleModel({
    required this.eggProduction,
    required this.milk,
    required this.cowProduction,
    required this.expensesCost,
    required this.income,
  });

  factory DashboardSeriesBundleModel.fromJson(Map<String, dynamic> json) {
    List<DashboardSeriesPointModel> points(String key) {
      final raw = json[key] as List<dynamic>? ?? const [];
      return raw
          .map(
            (e) =>
                DashboardSeriesPointModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    }

    final eggs = json['egg_production'] as List<dynamic>? ?? const [];
    return DashboardSeriesBundleModel(
      eggProduction: eggs
          .map((e) => EggGraphPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      milk: points('milk'),
      cowProduction: points('cow_production'),
      expensesCost: points('expenses_cost'),
      income: points('income'),
    );
  }

  final List<EggGraphPointModel> eggProduction;
  final List<DashboardSeriesPointModel> milk;
  final List<DashboardSeriesPointModel> cowProduction;
  final List<DashboardSeriesPointModel> expensesCost;
  final List<DashboardSeriesPointModel> income;

  Map<String, dynamic> toJson() => {
    'egg_production': eggProduction.map((e) => e.toJson()).toList(),
    'milk': milk.map((e) => e.toJson()).toList(),
    'cow_production': cowProduction.map((e) => e.toJson()).toList(),
    'expenses_cost': expensesCost.map((e) => e.toJson()).toList(),
    'income': income.map((e) => e.toJson()).toList(),
  };
}
