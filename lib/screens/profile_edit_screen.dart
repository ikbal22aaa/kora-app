import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../config/constants.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';


class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _tailleCtrl = TextEditingController();
  final _poidsCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _objectifCtrl = TextEditingController();
  final _nationaliteCtrl = TextEditingController();
  final _languesCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _anciensClubsCtrl = TextEditingController();
  final _diplomesCtrl = TextEditingController();
  String? _position;
  String? _wilaya;
  String? _niveau;
  String? _piedFort;
  String? _specialite;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _ageCtrl.dispose();
    _tailleCtrl.dispose();
    _poidsCtrl.dispose();
    _descCtrl.dispose();
    _objectifCtrl.dispose();
    _nationaliteCtrl.dispose();
    _languesCtrl.dispose();
    _experienceCtrl.dispose();
    _anciensClubsCtrl.dispose();
    _diplomesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    _nomCtrl.text = user.nom;

    if (user.userType == 'joueur') {
      final joueur = await DatabaseService.instance.getJoueurByUserId(user.id!);
      if (joueur != null) {
        _ageCtrl.text = joueur.age?.toString() ?? '';
        _tailleCtrl.text = joueur.taille?.toString() ?? '';
        _poidsCtrl.text = joueur.poids?.toString() ?? '';
        _descCtrl.text = joueur.description ?? '';
        _objectifCtrl.text = joueur.objectif ?? '';
        _position = joueur.position;
        _wilaya = joueur.wilaya;
        _niveau = joueur.niveau;
        _piedFort = joueur.piedFort;
      }
    } else if (user.userType == 'entraineur') {
      final entraineur = await DatabaseService.instance.getEntraineurByUserId(user.id!);
      if (entraineur != null) {
        _nationaliteCtrl.text = entraineur.nationalite ?? '';
        _languesCtrl.text = entraineur.langues ?? '';
        _experienceCtrl.text = entraineur.experience ?? '';
        _anciensClubsCtrl.text = entraineur.anciensClubs ?? '';
        _diplomesCtrl.text = entraineur.diplomes ?? '';
        _specialite = entraineur.specialite;
      }
    }

    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    if (user.userType == 'joueur') {
      final joueur = await DatabaseService.instance.getJoueurByUserId(user.id!);
      if (joueur != null) {
        await DatabaseService.instance.updateJoueur(joueur.copyWith(
          age: int.tryParse(_ageCtrl.text),
          position: _position,
          wilaya: _wilaya,
          niveau: _niveau,
          taille: double.tryParse(_tailleCtrl.text),
          poids: double.tryParse(_poidsCtrl.text),
          piedFort: _piedFort,
          description: _descCtrl.text.isNotEmpty ? _descCtrl.text : null,
          objectif: _objectifCtrl.text.isNotEmpty ? _objectifCtrl.text : null,
        ));
      }
    } else if (user.userType == 'entraineur') {
      final entraineur = await DatabaseService.instance.getEntraineurByUserId(user.id!);
      if (entraineur != null) {
        await DatabaseService.instance.updateEntraineur(entraineur.copyWith(
          nationalite: _nationaliteCtrl.text.isNotEmpty ? _nationaliteCtrl.text : null,
          langues: _languesCtrl.text.isNotEmpty ? _languesCtrl.text : null,
          experience: _experienceCtrl.text.isNotEmpty ? _experienceCtrl.text : null,
          anciensClubs: _anciensClubsCtrl.text.isNotEmpty ? _anciensClubsCtrl.text : null,
          diplomes: _diplomesCtrl.text.isNotEmpty ? _diplomesCtrl.text : null,
          specialite: _specialite,
        ));
      }
    }

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil mis à jour'), backgroundColor: AppColors.success),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    final isJoueur = user?.userType == 'joueur';
    final isEntraineur = user?.userType == 'entraineur';

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier mon Profil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nomCtrl,
                      decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person)),
                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),

                    if (isJoueur) ...[
                      TextFormField(
                        controller: _ageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Âge', prefixIcon: Icon(Icons.cake)),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _position,
                        decoration: const InputDecoration(labelText: 'Position', prefixIcon: Icon(Icons.sports_soccer)),
                        items: AppConstants.positions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                        onChanged: (v) => setState(() => _position = v),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _wilaya,
                        decoration: const InputDecoration(labelText: 'Wilaya', prefixIcon: Icon(Icons.location_on)),
                        items: AppConstants.wilayas.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                        onChanged: (v) => setState(() => _wilaya = v),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _niveau,
                        decoration: const InputDecoration(labelText: 'Niveau', prefixIcon: Icon(Icons.trending_up)),
                        items: AppConstants.niveaux.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                        onChanged: (v) => setState(() => _niveau = v),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _tailleCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Taille (m)'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _poidsCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Poids (kg)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _piedFort,
                        decoration: const InputDecoration(labelText: 'Pied fort', prefixIcon: Icon(Icons.directions_walk)),
                        items: AppConstants.pieds.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                        onChanged: (v) => setState(() => _piedFort = v),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _objectifCtrl,
                        decoration: const InputDecoration(labelText: 'Objectif', prefixIcon: Icon(Icons.flag)),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descCtrl,
                        decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description)),
                        maxLines: 4,
                      ),
                    ],

                    if (isEntraineur) ...[
                      TextFormField(
                        controller: _nationaliteCtrl,
                        decoration: const InputDecoration(labelText: 'Nationalité', prefixIcon: Icon(Icons.flag)),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _languesCtrl,
                        decoration: const InputDecoration(labelText: 'Langues', prefixIcon: Icon(Icons.language)),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _specialite,
                        decoration: const InputDecoration(labelText: 'Spécialité', prefixIcon: Icon(Icons.star)),
                        items: AppConstants.specialites.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) => setState(() => _specialite = v),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _experienceCtrl,
                        decoration: const InputDecoration(labelText: 'Expérience', prefixIcon: Icon(Icons.work_history)),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _anciensClubsCtrl,
                        decoration: const InputDecoration(labelText: 'Anciens clubs', prefixIcon: Icon(Icons.business)),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _diplomesCtrl,
                        decoration: const InputDecoration(labelText: 'Diplômes', prefixIcon: Icon(Icons.school)),
                        maxLines: 2,
                      ),
                    ],

                    if (user?.userType == 'club') ...[
                      const Text('Les informations du club peuvent être modifiées via la messagerie.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
                          : const Text('Enregistrer'),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }
}
