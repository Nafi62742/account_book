import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';

import 'package:vault_quest/core/constants/category_list.dart';
import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/core/constants/image_assets.dart';

Widget pieCustom({
  required BuildContext context,
  required int index,
  required Map<String, double> map,
  required List<Color> colorList,
}) {
  return PieChart(
    ringStrokeWidth: 34,
    chartType: ChartType.ring,
    chartValuesOptions: const ChartValuesOptions(
      showChartValueBackground: false,
      showChartValues: true,
      showChartValuesInPercentage: true,
      showChartValuesOutside: false,
    ),
    colorList: colorList,
    dataMap: map,

    chartRadius: MediaQuery.of(context).size.width / 2.2,
    chartLegendSpacing: 32,
    centerText: typeData[index],
    legendOptions: const LegendOptions(
      showLegendsInRow: false,
      legendPosition: LegendPosition.right,
      showLegends: true,
      legendShape: BoxShape.circle,
      legendTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.colorTextB,
      ),
    ),
  );
}

Widget typeView({
  required BuildContext context,
  required double size,
  required int index,
}) {
  return Image.asset(
    detailsImages[index],
    // 'assets/${typeData[index].toLowerCase()}.png',
    // 'assets/assets.png',
    height: MediaQuery.of(context).size.width * size,
    width: MediaQuery.of(context).size.width * size,
    fit: BoxFit.cover,
    //'assets/icons/logo.png',
  );
}
