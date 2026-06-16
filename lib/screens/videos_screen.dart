import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/colors.dart';
import '../config/constants.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/joueur_video.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  List<JoueurVideo> _videos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final joueur = await DatabaseService.instance.getJoueurByUserId(user.id!);
    if (joueur?.id != null) {
      final videos = await DatabaseService.instance.getVideosForJoueur(joueur!.id!);
      if (!mounted) return;
      setState(() {
        _videos = videos;
        _loading = false;
      });
    } else {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _addVideo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _AddVideoSheet(onAdded: _loadVideos),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Vidéos'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addVideo,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _videos.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.video_library, size: 64, color: AppColors.gray400),
                      SizedBox(height: 16),
                      Text('Aucune vidéo', style: TextStyle(color: AppColors.textSecondary)),
                      SizedBox(height: 8),
                      Text('Ajoutez vos premières vidéos', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadVideos,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _videos.length,
                    itemBuilder: (ctx, i) {
                      final v = _videos[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: AppColors.gray100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.play_circle_fill, color: AppColors.primary, size: 32),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(v.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        if (v.description != null)
                                          Text(v.description!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary), maxLines: 2),
                                        if (v.createdAt != null)
                                          Text(v.createdAt!, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Switch(
                                        value: v.isPublic,
                                        onChanged: (_) async {
                                          await DatabaseService.instance.toggleVideoVisibility(v.id!);
                                          _loadVideos();
                                        },
                                        activeTrackColor: AppColors.primary,
                                      ),
                                      Text(v.isPublic ? 'Public' : 'Privé', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                    ],
                                  ),
                                ],
                              ),
                              if (v.videoType != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(v.videoType!, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500)),
                                ),
                              ],
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    await DatabaseService.instance.deleteVideo(v.id!);
                                    _loadVideos();
                                  },
                                  icon: const Icon(Icons.delete, color: AppColors.danger, size: 16),
                                  label: const Text('Supprimer', style: TextStyle(color: AppColors.danger, fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _AddVideoSheet extends StatefulWidget {
  final VoidCallback onAdded;
  const _AddVideoSheet({required this.onAdded});

  @override
  State<_AddVideoSheet> createState() => _AddVideoSheetState();
}

class _AddVideoSheetState extends State<_AddVideoSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  String _videoType = 'Performance';
  bool _isPublic = true;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un titre'), backgroundColor: AppColors.danger),
      );
      return;
    }

    final auth = context.read<AuthService>();
    final joueur = await DatabaseService.instance.getJoueurByUserId(auth.currentUser!.id!);
    if (joueur?.id == null) return;

    await DatabaseService.instance.insertVideo(JoueurVideo(
      joueurId: joueur!.id!,
      title: _titleCtrl.text,
      description: _descCtrl.text.isNotEmpty ? _descCtrl.text : null,
      videoType: _videoType,
      isPublic: _isPublic,
      videoUrl: _urlCtrl.text.isNotEmpty ? _urlCtrl.text : null,
    ));

    if (!mounted) return;
    Navigator.pop(context);
    widget.onAdded();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vidéo ajoutée'), backgroundColor: AppColors.success),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Ajouter une Vidéo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _urlCtrl,
              decoration: const InputDecoration(
                labelText: 'URL de la vidéo',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _videoType,
              decoration: const InputDecoration(labelText: 'Type'),
              items: AppConstants.videoTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _videoType = v!),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Vidéo publique'),
              subtitle: Text(_isPublic ? 'Visible par tous' : 'Visible par vous uniquement'),
              value: _isPublic,
              onChanged: (v) => setState(() => _isPublic = v),
              activeTrackColor: AppColors.primary,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}
