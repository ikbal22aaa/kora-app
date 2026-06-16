import 'package:flutter/material.dart';
import '../config/colors.dart';
import '../services/database_service.dart';
import '../models/evaluation.dart';

class EntraineurProfileScreen extends StatefulWidget {
  final String userId;

  const EntraineurProfileScreen({super.key, required this.userId});

  @override
  State<EntraineurProfileScreen> createState() => _EntraineurProfileScreenState();
}

class _EntraineurProfileScreenState extends State<EntraineurProfileScreen> {
  Map<String, dynamic>? _profile;
  List<Evaluation> _evaluations = [];
  double _avgRating = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await DatabaseService.instance.getEntraineurProfile(widget.userId);
    final evals = await DatabaseService.instance.getEvaluationsForUser(widget.userId);
    final avg = await DatabaseService.instance.getAverageRating(widget.userId);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _evaluations = evals;
      _avgRating = avg;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Entraîneur')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text('Profil non trouvé'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                              child: Text(
                                (_profile!['nom'] as String).isNotEmpty ? (_profile!['nom'] as String)[0].toUpperCase() : '?',
                                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.secondary),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(_profile!['nom'] as String, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                            if (_profile!['specialite'] != null)
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(_profile!['specialite'] as String, style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w600)),
                              ),
                            if (_avgRating > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ...List.generate(5, (i) => Icon(
                                    i < _avgRating.round() ? Icons.star : Icons.star_border,
                                    color: AppColors.warning, size: 28,
                                  )),
                                  const SizedBox(width: 8),
                                  Text(_avgRating.toStringAsFixed(1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.warning)),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Informations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 16),
                              _InfoRow(label: 'Nationalité', value: _profile!['nationalite'] as String? ?? '-'),
                              _InfoRow(label: 'Langues', value: _profile!['langues'] as String? ?? '-'),
                              _InfoRow(label: 'Spécialité', value: _profile!['specialite'] as String? ?? '-'),
                              _InfoRow(label: 'Expérience', value: _profile!['experience'] as String? ?? '-'),
                              _InfoRow(label: 'Anciens clubs', value: _profile!['anciens_clubs'] as String? ?? '-'),
                              _InfoRow(label: 'Diplômes', value: _profile!['diplomes'] as String? ?? '-'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_evaluations.isNotEmpty) ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Évaluations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 12),
                                ..._evaluations.map((e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                                        child: Text(
                                          (e.evaluatorName ?? '?')[0].toUpperCase(),
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.secondary),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(e.evaluatorName ?? 'Inconnu', style: const TextStyle(fontWeight: FontWeight.w600)),
                                            Row(
                                              children: List.generate(5, (i) => Icon(
                                                i < e.rating ? Icons.star : Icons.star_border,
                                                color: AppColors.warning, size: 16,
                                              )),
                                            ),
                                            if (e.comment != null) Text(e.comment!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
