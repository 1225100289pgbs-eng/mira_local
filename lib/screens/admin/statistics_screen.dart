import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/business.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/status_badge.dart';

// Pantalla que muestra las estadísticas generales de los emprendimientos.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtiene los datos de la aplicación y escucha sus cambios.
    final s = context.watch<AppState>();

    // Obtiene los estados posibles de los emprendimientos.
    final statuses = BusinessStatus.values;

    // Cuenta cuántos negocios hay en cada estado.
    final counts = [for (final st in statuses) s.countByStatus(st)];

    // Obtiene el número más alto para establecer la escala de la gráfica.
    final maxCount = counts.fold<int>(0, (a, b) => a > b ? a : b);

    // Obtiene las categorías ordenadas según su cantidad de emprendimientos.
    final ranking = s.categoriesRanking();

    // Determina el valor máximo para calcular el tamaño de las barras de categorías.
    final maxCat = ranking.isEmpty ? 1 : (ranking.first.value == 0 ? 1 : ranking.first.value);

    // Obtiene los emprendimientos con mejores calificaciones.
    final top = s.topRated();

    // Obtiene los emprendimientos que tienen más escaneos de código QR.
    final scanned = s.mostScanned();

    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Muestra la cantidad total de emprendimientos registrados.
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total de emprendimientos',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('${s.totalBusinesses}',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w700)),
              ],
            ),
          ),

          // Gráfica que compara la cantidad de negocios según su estado.
          const SectionTitle('Emprendimientos por estado'),
          AppCard(
            child: SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: (maxCount + 1).toDouble(),
                  alignment: BarChartAlignment.spaceAround,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        // Coloca el nombre del estado y su cantidad debajo de cada barra.
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= statuses.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${statuses[i].label}\n${counts[i]}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Genera una barra por cada estado de los emprendimientos.
                  barGroups: [
                    for (var i = 0; i < statuses.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: counts[i].toDouble(),
                            color: statusColor(statuses[i]),
                            width: 28,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Lista las categorías con más emprendimientos mediante barras de progreso.
          const SectionTitle('Categorías con más emprendimientos'),
          AppCard(
            child: Column(
              children: [
                for (final e in ranking)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(e.key.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              // Representa visualmente la cantidad de negocios de cada categoría.
                              value: e.value / maxCat,
                              minHeight: 8,
                              backgroundColor: AppColors.borde,
                              color: AppColors.adminPrimario,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 30,
                          child: Text('${e.value}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Muestra los emprendimientos ordenados por sus calificaciones.
          const SectionTitle('Negocios mejor calificados'),
          if (top.isEmpty)
            const Text('Aún no hay calificaciones.',
                style: TextStyle(color: AppColors.gris))
          else
            AppCard(
              child: Column(
                children: [
                  for (var i = 0; i < top.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text('${i + 1}.',
                                style: const TextStyle(color: AppColors.gris)),
                          ),
                          Expanded(
                            child: Text(top[i].name,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          // Muestra el promedio de estrellas y la cantidad de calificaciones.
                          RatingStars(
                              value: top[i].average, count: top[i].ratingCount),
                        ],
                      ),
                    ),
                ],
              ),
            ),

          // Muestra los emprendimientos que reciben más escaneos mediante códigos QR.
          const SectionTitle('Negocios más escaneados (QR)'),
          if (scanned.isEmpty)
            const Text('Aún no hay escaneos.',
                style: TextStyle(color: AppColors.gris))
          else
            AppCard(
              child: Column(
                children: [
                  for (final e in scanned)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(e.key.name,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          // Muestra la cantidad de veces que se escaneó cada negocio.
                          Text('${e.value}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}