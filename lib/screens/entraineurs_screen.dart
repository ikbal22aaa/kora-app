import 'package:flutter/material.dart';
import '../config/colors.dart';
import '../config/constants.dart';
import '../services/database_service.dart';
import '../widgets/user_card.dart';
import 'entraineur_profile_screen.dart';

class EntraineursScreen extends StatefulWidget {
  const EntraineursScreen({super.key});

  @override
  State<EntraineursScreen> createState() => _EntraineursScreenState();
}

class _EntraineursScreenState extends State<EntraineursScreen> {
  List<Map<String, dynamic>> _entraineurs = [];
  bool _loading = true;
  String? _selectedSpecialite;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEntraineurs();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadEntraineurs() async {
    setState(() => _loading = true);
    final data = await DatabaseService.instance.getEntraineursWithUsers(
      specialite: _selectedSpecialite,
      search: _searchCtrl.text.isNotEmpty ? _searchCtrl.text : null,
    );
    if (!mounted) return;
    setState(() {
      _entraineurs = data;
      _loading = false;
    });
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Filtrer les entraîneurs', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedSpecialite,
                decoration: const InputDecoration(labelText: 'Spécialité'),
                items: [const DropdownMenuItem(value: null, child: Text('Toutes')), ...AppConstants.specialites.map((s) => DropdownMenuItem(value: s, child: Text(s)))],
                onChanged: (v) => setModalState(() => _selectedSpecialite = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () { Navigator.pop(ctx); _loadEntraineurs(); },
                child: const Text('Appliquer les filtres'),
              ),
              TextButton(
                onPressed: () { setModalState(() => _selectedSpecialite = null); },
                child: const Text('Réinitialiser'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entraîneurs'),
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
                hintText: 'Rechercher un entraîneur...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); _loadEntraineurs(); })
                    : null,
              ),
              onSubmitted: (_) => _loadEntraineurs(),
            ),
          ),
          if (_selectedSpecialite != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Chip(
                label: Text(_selectedSpecialite!),
                onDeleted: () { setState(() => _selectedSpecialite = null); _loadEntraineurs(); },
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _entraineurs.isEmpty
                    ? const Center(child: Text('Aucun entraîneur trouvé', style: TextStyle(color: AppColors.textSecondary)))
                    : ListView.builder(
                        itemCount: _entraineurs.length,
                        itemBuilder: (ctx, i) {
                          final e = _entraineurs[i];
                          return UserCard(
                            name: e['nom'] as String,
                            subtitle: e['specialite'] as String?,
                            role: 'entraineur',
                            rating: (e['rating'] as num?)?.toDouble() ?? 0,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => EntraineurProfileScreen(userId: e['id'] as String)),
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
