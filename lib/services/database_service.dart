import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/joueur.dart';
import '../models/entraineur.dart';
import '../models/club.dart';
import '../models/evaluation.dart';
import '../models/annonce.dart';
import '../models/message.dart';
import '../models/candidature.dart';
import '../models/notification_model.dart';
import '../models/joueur_video.dart';


class DatabaseService {
  static DatabaseService? _instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Future<void> seedDataIfNeeded() async {
    final snapshot = await _db.collection('users').limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final batch = _db.batch();

    void set(String collection, String id, Map<String, dynamic> data) {
      batch.set(_db.collection(collection).doc(id), data);
    }

    set('users', 'admin1', {
      'nom': 'Administrateur', 'email': 'admin@korajob.com',
      'user_type': 'admin', 'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });

    final joueurs = {
      'joueur1': {'nom': 'Ahmed Benali', 'email': 'ahmed@test.com'},
      'joueur2': {'nom': 'Mohamed Khelil', 'email': 'mohamed@test.com'},
      'joueur3': {'nom': 'Karim Boudjema', 'email': 'karim@test.com'},
    };
    for (final e in joueurs.entries) {
      set('users', e.key, {
        'nom': e.value['nom'], 'email': e.value['email'],
        'user_type': 'joueur', 'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    }

    final entraineurs = {
      'entraineur1': {'nom': 'Youssef Mansouri', 'email': 'youssef@test.com'},
      'entraineur2': {'nom': 'Rachid Belhocine', 'email': 'rachid@test.com'},
    };
    for (final e in entraineurs.entries) {
      set('users', e.key, {
        'nom': e.value['nom'], 'email': e.value['email'],
        'user_type': 'entraineur', 'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    }

    final clubs = {
      'club1': {'nom': 'CR Belouizdad', 'email': 'crb@test.com'},
      'club2': {'nom': 'JS Kabylie', 'email': 'jsk@test.com'},
      'club3': {'nom': 'MC Alger', 'email': 'mca@test.com'},
    };
    for (final e in clubs.entries) {
      set('users', e.key, {
        'nom': e.value['nom'], 'email': e.value['email'],
        'user_type': 'club', 'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    }

    set('joueurs', 'joueur1', {
      'user_id': 'joueur1', 'age': 22, 'position': 'Attaquant',
      'objectif': 'Jouer en première division', 'wilaya': 'Alger',
      'niveau': 'Semi-professionnel', 'taille': 1.80, 'poids': 75.5,
      'pied_fort': 'droit', 'rating': 4.0,
      'description': 'Jeune attaquant talentueux avec une excellente technique et une grande vitesse.',
    });
    set('joueurs', 'joueur2', {
      'user_id': 'joueur2', 'age': 25, 'position': 'Milieu central',
      'objectif': 'Intégrer un grand club', 'wilaya': 'Oran',
      'niveau': 'Professionnel', 'taille': 1.75, 'poids': 70.0,
      'pied_fort': 'droit', 'rating': 5.0,
      'description': 'Milieu de terrain créatif avec une excellente vision du jeu.',
    });
    set('joueurs', 'joueur3', {
      'user_id': 'joueur3', 'age': 20, 'position': 'Défenseur central',
      'objectif': 'Développer mes compétences', 'wilaya': 'Constantine',
      'niveau': 'Amateur', 'taille': 1.85, 'poids': 80.0,
      'pied_fort': 'gauche', 'rating': 0.0,
      'description': 'Défenseur solide avec un bon jeu de tête et une capacité de relance.',
    });

    set('entraineurs', 'entraineur1', {
      'user_id': 'entraineur1', 'nationalite': 'Algérienne',
      'langues': 'Arabe, Français',
      'experience': "15 ans d'expérience dans la formation des jeunes",
      'anciens_clubs': 'CR Belouizdad, JS Kabylie',
      'specialite': 'Formation des jeunes',
      'diplomes': 'Diplôme UEFA B, Licence STAPS', 'rating': 4.0,
    });
    set('entraineurs', 'entraineur2', {
      'user_id': 'entraineur2', 'nationalite': 'Algérienne',
      'langues': 'Arabe, Français, Anglais',
      'experience': "20 ans d'expérience",
      'anciens_clubs': 'MC Alger, USM Alger',
      'specialite': 'Tactique',
      'diplomes': 'Diplôme UEFA A, Master en Sciences du Sport', 'rating': 5.0,
    });

    set('clubs', 'club1', {
      'user_id': 'club1', 'nom_club': 'CR Belouizdad',
      'ville': 'Alger', 'wilaya': 'Alger', 'niveau': 'Professionnel',
      'description': "Club historique d'Alger, multiple champion d'Algérie",
      'telephone': '021 23 45 67', 'email': 'contact@crbelouizdad.dz',
    });
    set('clubs', 'club2', {
      'user_id': 'club2', 'nom_club': 'JS Kabylie',
      'ville': 'Tizi Ouzou', 'wilaya': 'Tizi Ouzou', 'niveau': 'Professionnel',
      'description': 'Club légendaire de Kabylie, connu pour sa formation',
      'telephone': '026 12 34 56', 'email': 'contact@jskabylie.dz',
    });
    set('clubs', 'club3', {
      'user_id': 'club3', 'nom_club': 'MC Alger',
      'ville': 'Alger', 'wilaya': 'Alger', 'niveau': 'Professionnel',
      'description': "Club populaire d'Alger, riche en histoire",
      'telephone': '021 98 76 54', 'email': 'contact@mcalger.dz',
    });

    set('annonces', 'annonce1', {
      'club_id': 'club1', 'titre': 'Recherche attaquant pour la saison 2024-2025',
      'description': 'Nous recherchons un attaquant talentueux...',
      'position_recherchee': 'Attaquant', 'niveau_requis': 'Professionnel',
      'age_min': 18, 'age_max': 28, 'wilaya': 'Alger',
      'date_limite': '2024-12-31', 'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
    });
    set('annonces', 'annonce2', {
      'club_id': 'club2', 'titre': 'Recrutement gardien de but',
      'description': 'Poste de gardien de but disponible...',
      'position_recherchee': 'Gardien de but', 'niveau_requis': 'Amateur',
      'age_min': 20, 'age_max': 30, 'wilaya': 'Tizi Ouzou',
      'date_limite': '2024-11-30', 'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
    });
    set('annonces', 'annonce3', {
      'club_id': 'club3', 'titre': 'Milieu défensif recherché',
      'description': 'Nous cherchons un milieu défensif solide...',
      'position_recherchee': 'Milieu défensif', 'niveau_requis': 'Professionnel',
      'age_min': 22, 'age_max': 32, 'wilaya': 'Alger',
      'date_limite': '2024-12-15', 'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
    });

    set('candidatures', 'cand1', {
      'joueur_id': 'joueur1', 'annonce_id': 'annonce1',
      'message': 'Bonjour, je suis très intéressé par ce poste.',
      'status': 'pending', 'created_at': FieldValue.serverTimestamp(),
    });
    set('candidatures', 'cand2', {
      'joueur_id': 'joueur2', 'annonce_id': 'annonce3',
      'message': 'Je pense correspondre parfaitement au profil recherché.',
      'status': 'pending', 'created_at': FieldValue.serverTimestamp(),
    });
    set('candidatures', 'cand3', {
      'joueur_id': 'joueur3', 'annonce_id': 'annonce2',
      'message': 'Je suis jeune mais très motivé.',
      'status': 'pending', 'created_at': FieldValue.serverTimestamp(),
    });

    set('messages', 'msg1', {
      'sender_id': 'joueur1', 'receiver_id': 'club1',
      'subject': "Candidature pour le poste d'attaquant",
      'message': "Bonjour, je suis intéressé par le poste d'attaquant.",
      'is_read': false, 'created_at': FieldValue.serverTimestamp(),
    });
    set('messages', 'msg2', {
      'sender_id': 'entraineur1', 'receiver_id': 'joueur1',
      'subject': "Proposition d'entraînement",
      'message': "Bonjour Ahmed, j'ai vu votre profil...",
      'is_read': false, 'created_at': FieldValue.serverTimestamp(),
    });
    set('messages', 'msg3', {
      'sender_id': 'club1', 'receiver_id': 'joueur1',
      'subject': 'Réponse à votre candidature',
      'message': 'Merci pour votre candidature.',
      'is_read': false, 'created_at': FieldValue.serverTimestamp(),
    });

    set('notifications', 'notif1', {
      'user_id': 'joueur1',
      'title': 'Nouvelle candidature',
      'message': 'Votre candidature a été envoyée avec succès',
      'type': 'success', 'is_read': false,
      'created_at': FieldValue.serverTimestamp(),
    });
    set('notifications', 'notif2', {
      'user_id': 'joueur1',
      'title': 'Message reçu',
      'message': 'Vous avez reçu un nouveau message de CR Belouizdad',
      'type': 'info', 'is_read': false,
      'created_at': FieldValue.serverTimestamp(),
    });
    set('notifications', 'notif3', {
      'user_id': 'entraineur1',
      'title': 'Nouveau joueur intéressé',
      'message': "Ahmed Benali est intéressé par vos services d'entraînement",
      'type': 'info', 'is_read': false,
      'created_at': FieldValue.serverTimestamp(),
    });

    set('evaluations', 'eval1', {
      'evaluator_id': 'entraineur1', 'evaluated_id': 'joueur1',
      'rating': 4,
      'comment': 'Très bon joueur avec un excellent potentiel.',
      'created_at': FieldValue.serverTimestamp(),
    });
    set('evaluations', 'eval2', {
      'evaluator_id': 'entraineur2', 'evaluated_id': 'joueur2',
      'rating': 5,
      'comment': 'Joueur exceptionnel, très créatif.',
      'created_at': FieldValue.serverTimestamp(),
    });
    set('evaluations', 'eval3', {
      'evaluator_id': 'club1', 'evaluated_id': 'joueur1',
      'rating': 4, 'comment': 'Bon profil pour notre équipe.',
      'created_at': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // --- Users ---

  Future<UserModel?> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    data['id'] = doc.id;
    return UserModel.fromMap(data);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final snap = await _db.collection('users')
        .where('email', isEqualTo: email).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final data = snap.docs.first.data();
    data['id'] = snap.docs.first.id;
    return UserModel.fromMap(data);
  }

  Future<List<UserModel>> getAllUsers() async {
    final snap = await _db.collection('users')
        .orderBy('created_at', descending: true).get();
    return snap.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return UserModel.fromMap(data);
    }).toList();
  }

  Future<void> updateUserStatus(String userId, String status) async {
    await _db.collection('users').doc(userId).update({'status': status});
  }

  Future<void> deleteUser(String userId) async {
    await _db.collection('users').doc(userId).delete();
  }

  // --- Joueurs ---

  Future<Joueur?> getJoueurByUserId(String userId) async {
    final snap = await _db.collection('joueurs')
        .where('user_id', isEqualTo: userId).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final data = snap.docs.first.data();
    data['id'] = snap.docs.first.id;
    return Joueur.fromMap(data);
  }

  Future<void> updateJoueur(Joueur joueur) async {
    await _db.collection('joueurs').doc(joueur.id).update(joueur.toMap());
  }

  Future<List<Map<String, dynamic>>> getJoueursWithUsers({
    String? position, String? wilaya, String? niveau,
    int? ageMin, int? ageMax, String? search,
  }) async {
    Query query = _db.collection('users')
        .where('user_type', isEqualTo: 'joueur')
        .where('status', isEqualTo: 'active');

    final usersSnap = await query.get();
    final results = <Map<String, dynamic>>[];

    for (final userDoc in usersSnap.docs) {
      final userId = userDoc.id;
      final joueurSnap = await _db.collection('joueurs').doc(userId).get();
      if (!joueurSnap.exists) continue;

      final joueurData = joueurSnap.data() as Map<String, dynamic>;
      final userData = userDoc.data() as Map<String, dynamic>;
      userData['id'] = userId;
      joueurData['id'] = userId;

      if (position != null && joueurData['position'] != position) continue;
      if (wilaya != null && joueurData['wilaya'] != wilaya) continue;
      if (niveau != null && joueurData['niveau'] != niveau) continue;
      if (ageMin != null && (joueurData['age'] ?? 0) < ageMin) continue;
      if (ageMax != null && (joueurData['age'] ?? 99) > ageMax) continue;
      if (search != null && search.isNotEmpty) {
        final name = (userData['nom'] as String).toLowerCase();
        final pos = (joueurData['position'] as String? ?? '').toLowerCase();
        final wil = (joueurData['wilaya'] as String? ?? '').toLowerCase();
        final q = search.toLowerCase();
        if (!name.contains(q) && !pos.contains(q) && !wil.contains(q)) continue;
      }

      results.add({...userData, ...joueurData});
    }

    results.sort((a, b) {
      final rA = (a['rating'] as num?)?.toDouble() ?? 0;
      final rB = (b['rating'] as num?)?.toDouble() ?? 0;
      return rB.compareTo(rA);
    });

    return results;
  }

  Future<Map<String, dynamic>?> getJoueurProfile(String userId) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    if (!userDoc.exists) return null;
    final joueurDoc = await _db.collection('joueurs').doc(userId).get();
    final data = userDoc.data()!;
    data['id'] = userId;
    if (joueurDoc.exists) {
      data.addAll(joueurDoc.data()!);
    }
    return data;
  }

  // --- Entraineurs ---

  Future<Entraineur?> getEntraineurByUserId(String userId) async {
    final snap = await _db.collection('entraineurs')
        .where('user_id', isEqualTo: userId).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final data = snap.docs.first.data();
    data['id'] = snap.docs.first.id;
    return Entraineur.fromMap(data);
  }

  Future<void> updateEntraineur(Entraineur entraineur) async {
    await _db.collection('entraineurs').doc(entraineur.id).update(entraineur.toMap());
  }

  Future<List<Map<String, dynamic>>> getEntraineursWithUsers({
    String? wilaya, String? specialite, String? search,
  }) async {
    final usersSnap = await _db.collection('users')
        .where('user_type', isEqualTo: 'entraineur')
        .where('status', isEqualTo: 'active').get();

    final results = <Map<String, dynamic>>[];
    for (final userDoc in usersSnap.docs) {
      final userId = userDoc.id;
      final entSnap = await _db.collection('entraineurs').doc(userId).get();
      if (!entSnap.exists) continue;

      final entData = entSnap.data() as Map<String, dynamic>;
      final userData = userDoc.data();
      userData['id'] = userId;
      entData['id'] = userId;

      if (specialite != null && entData['specialite'] != specialite) continue;
      if (search != null && search.isNotEmpty) {
        final name = (userData['nom'] as String).toLowerCase();
        final spec = (entData['specialite'] as String? ?? '').toLowerCase();
        if (!name.contains(search.toLowerCase()) && !spec.contains(search.toLowerCase())) continue;
      }

      results.add({...userData, ...entData});
    }

    results.sort((a, b) {
      final rA = (a['rating'] as num?)?.toDouble() ?? 0;
      final rB = (b['rating'] as num?)?.toDouble() ?? 0;
      return rB.compareTo(rA);
    });

    return results;
  }

  Future<Map<String, dynamic>?> getEntraineurProfile(String userId) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    if (!userDoc.exists) return null;
    final entDoc = await _db.collection('entraineurs').doc(userId).get();
    final data = userDoc.data()!;
    data['id'] = userId;
    if (entDoc.exists) data.addAll(entDoc.data()!);
    return data;
  }

  // --- Clubs ---

  Future<Club?> getClubByUserId(String userId) async {
    final snap = await _db.collection('clubs')
        .where('user_id', isEqualTo: userId).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final data = snap.docs.first.data();
    data['id'] = snap.docs.first.id;
    return Club.fromMap(data);
  }

  Future<void> updateClub(Club club) async {
    await _db.collection('clubs').doc(club.id).update(club.toMap());
  }

  Future<Map<String, dynamic>?> getClubProfile(String userId) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    if (!userDoc.exists) return null;
    final clubDoc = await _db.collection('clubs').doc(userId).get();
    final data = userDoc.data()!;
    data['id'] = userId;
    if (clubDoc.exists) data.addAll(clubDoc.data()!);
    return data;
  }

  // --- Messages ---

  Future<void> insertMessage(Message msg) async {
    final data = msg.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await _db.collection('messages').add(data);
  }

  Future<List<Message>> getMessagesForUser(String userId) async {
    final snap = await _db.collection('messages')
        .where('receiver_id', isEqualTo: userId)
        .orderBy('created_at', descending: true).get();

    return await _enrichMessages(snap);
  }

  Future<List<Message>> getSentMessages(String userId) async {
    final snap = await _db.collection('messages')
        .where('sender_id', isEqualTo: userId)
        .orderBy('created_at', descending: true).get();

    return await _enrichMessages(snap, isSent: true);
  }

  Future<List<Message>> _enrichMessages(QuerySnapshot snap, {bool isSent = false}) async {
    final messages = <Message>[];
    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;

      final lookupField = isSent ? 'receiver_id' : 'sender_id';
      final nameField = isSent ? 'receiver_nom' : 'sender_nom';
      final typeField = isSent ? 'receiver_type' : 'sender_type';
      final userId = data[lookupField] as String?;
      if (userId != null) {
        final userDoc = await _db.collection('users').doc(userId).get();
        if (userDoc.exists) {
          data[nameField] = userDoc.data()!['nom'];
          data[typeField] = userDoc.data()!['user_type'];
        }
      }

      messages.add(Message.fromMap(data));
    }
    return messages;
  }

  Future<void> markMessageAsRead(String messageId) async {
    await _db.collection('messages').doc(messageId).update({'is_read': true});
  }

  // --- Notifications ---

  Future<List<AppNotification>> getNotifications(String userId) async {
    final snap = await _db.collection('notifications')
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true).get();
    return snap.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return AppNotification.fromMap(data);
    }).toList();
  }

  Future<List<AppNotification>> getUnreadNotifications(String userId) async {
    final snap = await _db.collection('notifications')
        .where('user_id', isEqualTo: userId)
        .where('is_read', isEqualTo: false)
        .orderBy('created_at', descending: true).get();
    return snap.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return AppNotification.fromMap(data);
    }).toList();
  }

  Future<void> insertNotification(AppNotification notification) async {
    final data = notification.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await _db.collection('notifications').add(data);
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({'is_read': true});
  }

  // --- Videos ---

  Future<void> insertVideo(JoueurVideo video) async {
    final data = video.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await _db.collection('joueur_videos').add(data);
  }

  Future<List<JoueurVideo>> getVideosForJoueur(String joueurId) async {
    final snap = await _db.collection('joueur_videos')
        .where('joueur_id', isEqualTo: joueurId)
        .orderBy('created_at', descending: true).get();
    return snap.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return JoueurVideo.fromMap(data);
    }).toList();
  }

  Future<void> deleteVideo(String videoId) async {
    await _db.collection('joueur_videos').doc(videoId).delete();
  }

  Future<void> toggleVideoVisibility(String videoId) async {
    final doc = await _db.collection('joueur_videos').doc(videoId).get();
    if (!doc.exists) return;
    final current = doc.data()!['is_public'] as bool;
    await _db.collection('joueur_videos').doc(videoId).update({'is_public': !current});
  }

  // --- Evaluations ---

  Future<List<Evaluation>> getEvaluationsForUser(String userId) async {
    final snap = await _db.collection('evaluations')
        .where('evaluated_id', isEqualTo: userId)
        .orderBy('created_at', descending: true).get();

    final evals = <Evaluation>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      data['id'] = doc.id;
      final evaluatorDoc = await _db.collection('users').doc(data['evaluator_id']).get();
      if (evaluatorDoc.exists) {
        data['evaluator_nom'] = evaluatorDoc.data()!['nom'];
        data['evaluator_type'] = evaluatorDoc.data()!['user_type'];
      }
      evals.add(Evaluation.fromMap(data));
    }
    return evals;
  }

  Future<double> getAverageRating(String userId) async {
    final snap = await _db.collection('evaluations')
        .where('evaluated_id', isEqualTo: userId).get();
    if (snap.docs.isEmpty) return 0.0;
    final sum = snap.docs.fold<double>(0, (s, d) => s + (d.data()['rating'] as num).toDouble());
    return sum / snap.docs.length;
  }

  // --- Annonces ---

  Future<List<Annonce>> getAnnonces() async {
    final snap = await _db.collection('annonces')
        .where('status', isEqualTo: 'active')
        .orderBy('created_at', descending: true).get();

    final annonces = <Annonce>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      data['id'] = doc.id;
      final clubDoc = await _db.collection('clubs').doc(data['club_id']).get();
      if (clubDoc.exists) {
        data['club_nom'] = clubDoc.data()!['nom_club'];
        data['club_wilaya'] = clubDoc.data()!['wilaya'];
      }
      annonces.add(Annonce.fromMap(data));
    }
    return annonces;
  }

  // --- Candidatures ---

  Future<void> insertCandidature(Candidature candidature) async {
    final data = candidature.toMap();
    data['created_at'] = FieldValue.serverTimestamp();
    await _db.collection('candidatures').add(data);
  }

  Future<List<Candidature>> getCandidaturesForJoueur(String joueurId) async {
    final snap = await _db.collection('candidatures')
        .where('joueur_id', isEqualTo: joueurId)
        .orderBy('created_at', descending: true).get();

    final cands = <Candidature>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      data['id'] = doc.id;
      final annonceDoc = await _db.collection('annonces').doc(data['annonce_id']).get();
      if (annonceDoc.exists) {
        data['annonce_titre'] = annonceDoc.data()!['titre'];
        final clubDoc = await _db.collection('clubs').doc(annonceDoc.data()!['club_id']).get();
        if (clubDoc.exists) data['club_nom'] = clubDoc.data()!['nom_club'];
      }
      cands.add(Candidature.fromMap(data));
    }
    return cands;
  }

  Future<void> updateCandidatureStatus(String id, String status) async {
    await _db.collection('candidatures').doc(id).update({'status': status});
  }

  // --- Stats ---

  Future<Map<String, int>> getUserCounts() async {
    final all = await _db.collection('users').get();
    final joueurs = all.docs.where((d) => d.data()['user_type'] == 'joueur').length;
    final entraineurs = all.docs.where((d) => d.data()['user_type'] == 'entraineur').length;
    final clubs = all.docs.where((d) => d.data()['user_type'] == 'club').length;
    final pending = all.docs.where((d) => d.data()['status'] == 'pending').length;
    final messages = (await _db.collection('messages').get()).docs.length;
    final annonces = (await _db.collection('annonces').get()).docs.length;
    final candidatures = (await _db.collection('candidatures').get()).docs.length;

    return {
      'total': all.docs.length,
      'joueurs': joueurs,
      'entraineurs': entraineurs,
      'clubs': clubs,
      'pending': pending,
      'messages': messages,
      'annonces': annonces,
      'candidatures': candidatures,
    };
  }
}
