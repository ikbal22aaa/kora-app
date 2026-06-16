import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/evaluation.dart';
import '../widgets/radar_chart_widget.dart';

class EvaluationsScreen extends StatefulWidget {
  const EvaluationsScreen({super.key});

  @override
  State<EvaluationsScreen> createState() => _EvaluationsScreenState();
}

class _EvaluationsScreenState extends State<EvaluationsScreen> {
  List<Evaluation> _evaluations = [];
  double _avgRating = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final db = DatabaseService.instance;
    final evals = await db.getEvaluationsForUser(user.id!);
    final avg = await db.getAverageRating(user.id!);

    if (!mounted) return;
    setState(() {
      _evaluations = evals;
      _avgRating = avg;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Évaluations')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: _evaluations.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 80),
                          const Icon(Icons.star_outline, size: 64, color: AppColors.gray400),
                          const SizedBox(height: 16),
                          const Text('Aucune évaluation', style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          const Text('Les évaluations apparaîtront ici', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        ],
                      )
                    : Column(
                        children: [
                          // Radar chart with demo stats
                          RadarChartWidget(
                            precision: (_avgRating * 0.9).clamp(0, 5),
                            vitesse: (_avgRating * 0.8).clamp(0, 5),
                            force: (_avgRating * 0.7).clamp(0, 5),
                            technique: (_avgRating * 0.85).clamp(0, 5),
                            espritEquipe: (_avgRating * 0.75).clamp(0, 5),
                            experience: (_avgRating * 0.6).clamp(0, 5),
                            moyenne: _avgRating,
                          ),
                          const SizedBox(height: 24),
                          const Text('Évaluations reçues', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          ..._evaluations.map((e) => Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                        child: Text(
                                          (e.evaluatorName ?? '?')[0].toUpperCase(),
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(e.evaluatorName ?? 'Inconnu', style: const TextStyle(fontWeight: FontWeight.w600)),
                                            if (e.evaluatorType != null)
                                              Text(e.evaluatorType!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: List.generate(5, (i) => Icon(
                                          i < e.rating ? Icons.star : Icons.star_border,
                                          color: AppColors.warning, size: 20,
                                        )),
                                      ),
                                    ],
                                  ),
                                  if (e.comment != null) ...[
                                    const SizedBox(height: 12),
                                    Text(e.comment!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4)),
                                  ],
                                ],
                              ),
                            ),
                          )),
                        ],
                      ),
              ),
            ),
    );
  }
}
