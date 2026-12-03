import 'package:mobile/data/models/common/json_parsers.dart';

class EggGraphPointModel {
  const EggGraphPointModel({
    required this.date,
    required this.henCount,
    required this.eggCount,
  });

  factory EggGraphPointModel.fromJson(Map<String, dynamic> json) =>
      EggGraphPointModel(
        date: requireString(json['date'], 'date'),
        henCount: requireInt(json['hen_count'], 'hen_count'),
        eggCount: requireInt(json['egg_count'], 'egg_count'),
      );

  final String date;
  final int henCount;
  final int eggCount;

  Map<String, dynamic> toJson() => {
    'date': date,
    'hen_count': henCount,
    'egg_count': eggCount,
  };
}
