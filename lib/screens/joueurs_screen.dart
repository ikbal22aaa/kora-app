import 'package:flutter/material.dart';
import '../config/colors.dart';
import '../config/constants.dart';
import '../services/database_service.dart';
import '../widgets/user_card.dart';
import 'joueur_profile_screen.dart';

class JoueursScreen extends StatefulWidget {
  const JoueursScreen({super.key});

  @override
  State<JoueursScreen> createState() => _JoueursScreenState();
}

class _JoueursScreenState extends State<JoueursScreen> {
  List<Map<String, dynamic>> _joueurs = [];
  bool _loading = true;
  String? _selectedPosition;
  String? _selectedWilaya;
  String? _selectedNiveau;
  int? _ageMin;
  int? _ageMax;
  final _searchCtrl = TextEditingController();
  final _ageMinCtrl = TextEditingController();
  final _ageMaxCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadJoueurs();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _ageMinCtrl.dispose();
    _ageMaxCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadJoueurs() async {
    setState(() => _loading = true);
    final data = await DatabaseService.instance.getJoueursWithUsers(
      position: _selectedPosition,
      wilaya: _selectedWilaya,
      niveau: _selectedNiveau,
      ageMin: _ageMin,
      ageMax: _ageMax,
      search: _searchCtrl.text.isNotEmpty ? _searchCtrl.text : null,
    );
    if (!mounted) return;
    setState(() {
      _joueurs = data;
      _loading = false;
    });
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Filtrer les joueurs', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: _selectedPosition,
                  decoration: const InputDecoration(labelText: 'Position'),
                  items: [const DropdownMenuItem(value: null, child: Text('Tous')), ...AppConstants.positions.map((p) => DropdownMenuItem(value: p, child: Text(p)))],
                  onChanged: (v) => setModalState(() => _selectedPosition = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedWilaya,
                  decoration: const InputDecoration(labelText: 'Wilaya'),
                  items: [const DropdownMenuItem(value: null, child: Text('Toutes')), ...AppConstants.wilayas.map((w) => DropdownMenuItem(value: w, child: Text(w)))],
                  onChanged: (v) => setModalState(() => _selectedWilaya = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedNiveau,
                  decoration: const InputDecoration(labelText: 'Niveau'),
                  items: [const DropdownMenuItem(value: null, child: Text('Tous')), ...AppConstants.niveaux.map((n) => DropdownMenuItem(value: n, child: Text(n)))],
                  onChanged: (v) => setModalState(() => _selectedNiveau = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ageMinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Âge min'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _ageMaxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Âge max'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    _ageMin = _ageMinCtrl.text.isNotEmpty ? int.tryParse(_ageMinCtrl.text) : null;
                    _ageMax = _ageMaxCtrl.text.isNotEmpty ? int.tryParse(_ageMaxCtrl.text) : null;
                    Navigator.pop(ctx);
                    _loadJoueurs();
                  },
                  child: const Text('Appliquer les filtres'),
                ),
                TextButton(
                  onPressed: () {
                    setModalState(() {
                      _selectedPosition = null;
                      _selectedWilaya = null;
                      _selectedNiveau = null;
                      _ageMinCtrl.clear();
                      _ageMaxCtrl.clear();
                      _ageMin = null;
                      _ageMax = null;
                    });
                  },
                  child: const Text('Réinitialiser'),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) => _loadJoueurs());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Joueurs'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: _showFilters),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un joueur...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); _loadJoueurs(); })
                    : null,
              ),
              onSubmitted: (_) => _loadJoueurs(),
            ),
          ),
          if (_selectedPosition != null || _selectedWilaya != null || _selectedNiveau != null || _ageMin != null || _ageMax != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (_selectedPosition != null)
                    Chip(label: Text(_selectedPosition!), onDeleted: () { setState(() => _selectedPosition = null); _loadJoueurs(); }),
                  if (_selectedWilaya != null)
                    Chip(label: Text(_selectedWilaya!), onDeleted: () { setState(() => _selectedWilaya = null); _loadJoueurs(); }),
                  if (_selectedNiveau != null)
                    Chip(label: Text(_selectedNiveau!), onDeleted: () { setState(() => _selectedNiveau = null); _loadJoueurs(); }),
                  if (_ageMin != null)
                    Chip(label: Text('≥${_ageMin}ans'), onDeleted: () { setState(() => _ageMin = null); _loadJoueurs(); }),
                  if (_ageMax != null)
                    Chip(label: Text('≤${_ageMax}ans'), onDeleted: () { setState(() => _ageMax = null); _loadJoueurs(); }),
                ],
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _joueurs.isEmpty
                    ? const Center(child: Text('Aucun joueur trouvé', style: TextStyle(color: AppColors.textSecondary)))
                    : ListView.builder(
                        itemCount: _joueurs.length,
                        itemBuilder: (ctx, i) {
                          final j = _joueurs[i];
                          return UserCard(
                            name: j['nom'] as String,
                            position: j['position'] as String?,
                            wilaya: j['wilaya'] as String?,
                            age: j['age']?.toString(),
                            rating: (j['rating'] as num?)?.toDouble() ?? 0,
                            subtitle: j['description'] as String?,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => JoueurProfileScreen(userId: j['id'] as String)),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
