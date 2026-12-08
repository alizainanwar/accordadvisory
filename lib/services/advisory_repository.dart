import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/consultant.dart';
import '../models/consultant_post.dart';
import '../models/customer_inquiry.dart';

class AdvisoryRepository extends ChangeNotifier {
  AdvisoryRepository({this.firebaseEnabled = true}) {
    _consultants = List<Consultant>.from(SeedData.consultants);
    _posts = List<ConsultantPost>.from(SeedData.posts);
  }

  final bool firebaseEnabled;
  FirebaseFirestore? get _db =>
      firebaseEnabled ? FirebaseFirestore.instance : null;
  FirebaseAuth? get _auth => firebaseEnabled ? FirebaseAuth.instance : null;

  List<Consultant> _consultants = [];
  List<ConsultantPost> _posts = [];
  final List<CustomerInquiry> _inquiries = [];
  final Set<String> _likedPostIds = {};

  Consultant? _activeConsultant;
  bool _isLoading = false;
  bool _firestoreSynced = false;
  String? _statusMessage;

  List<Consultant> get consultants {
    final sorted = List<Consultant>.from(_consultants);
    sorted.sort((a, b) {
      if (a.isCeo != b.isCeo) return a.isCeo ? -1 : 1;
      return b.totalClients.compareTo(a.totalClients);
    });
    return sorted;
  }

  Consultant? get ceo {
    for (final c in _consultants) {
      if (c.isCeo) return c;
    }
    return _consultants.isNotEmpty ? _consultants.first : null;
  }

  List<Consultant> get teamMembers =>
      consultants.where((c) => !c.isCeo).toList();

  List<ConsultantPost> get posts {
    final sorted = List<ConsultantPost>.from(_posts);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  List<CustomerInquiry> get inquiries => List.unmodifiable(_inquiries);
  Consultant? get activeConsultant => _activeConsultant;
  bool get isLoading => _isLoading;
  bool get firestoreSynced => _firestoreSynced;
  String? get statusMessage => _statusMessage;

  int get totalClientsServed =>
      _consultants.fold(0, (total, c) => total + c.totalClients);

  int get activeCitiesCount =>
      _consultants.map((c) => c.city.trim().toLowerCase()).toSet().length;

  bool isPostLiked(String postId) => _likedPostIds.contains(postId);

  Future<void> initialize() async {
    if (!firebaseEnabled) return;
    _isLoading = true;
    notifyListeners();

    try {
      await _syncFromFirestore().timeout(const Duration(seconds: 6));
      await _restoreAuthConsultant();
    } catch (e) {
      _firestoreSynced = false;
      _statusMessage = 'Running with built-in demo data (Firebase offline/rules pending)';
      debugPrint('AdvisoryRepository init fallback: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncFromFirestore() async {
    final db = _db;
    if (db == null) return;

    final consultantSnap = await db.collection('consultants').get();
    if (consultantSnap.docs.isEmpty) {
      // Try seeding initial consultants & posts so a fresh Firestore project gets populated.
      try {
        final batch = db.batch();
        for (final c in SeedData.consultants) {
          batch.set(db.collection('consultants').doc(c.id), c.toMap());
        }
        for (final p in SeedData.posts) {
          batch.set(db.collection('posts').doc(p.id), p.toMap());
        }
        await batch.commit();
        _firestoreSynced = true;
        return;
      } catch (e) {
        // Read-only / restricted rules: keep built-in seed data cleanly.
        debugPrint('Firestore seed skipped: $e');
        return;
      }
    }

    _consultants = consultantSnap.docs
        .map((doc) => Consultant.fromMap(doc.data(), docId: doc.id))
        .toList();

    final postSnap = await db
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();
    if (postSnap.docs.isNotEmpty) {
      _posts = postSnap.docs
          .map((doc) => ConsultantPost.fromMap(doc.data(), docId: doc.id))
          .toList();
    }
    _firestoreSynced = true;
  }

  Future<void> _restoreAuthConsultant() async {
    final user = _auth?.currentUser;
    if (user == null) return;
    final match = _consultants.where((c) => c.id == user.uid || c.email == user.email);
    if (match.isNotEmpty) {
      _activeConsultant = match.first;
    }
  }

  Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!firebaseEnabled || _auth == null) {
      return 'Firebase is not active; use Quick Demo Consultant login.';
    }
    try {
      final cred = await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user?.uid;
      final match = _consultants.where(
        (c) => c.id == uid || c.email.toLowerCase() == email.trim().toLowerCase(),
      );
      if (match.isNotEmpty) {
        _activeConsultant = match.first;
      } else if (uid != null) {
        final doc = await _db?.collection('consultants').doc(uid).get();
        if (doc != null && doc.exists && doc.data() != null) {
          final loaded = Consultant.fromMap(doc.data()!, docId: doc.id);
          _consultants.add(loaded);
          _activeConsultant = loaded;
        }
      }
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login failed (${e.code}).';
    } catch (e) {
      return 'Could not sign in: $e';
    }
  }

  Future<String?> registerConsultant({
    required String name,
    required String email,
    required String password,
    required String city,
    required String role,
    required String phone,
    required String bio,
    required List<String> specialties,
    int initialClients = 0,
  }) async {
    final cleanPhone = phone.trim();
    final waDigits = cleanPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final whatsapp = waDigits.startsWith('0')
        ? '92${waDigits.substring(1)}'
        : waDigits;

    String uid = 'c_${DateTime.now().millisecondsSinceEpoch}';
    if (firebaseEnabled && _auth != null) {
      try {
        final cred = await _auth!.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        if (cred.user != null) {
          uid = cred.user!.uid;
        }
      } on FirebaseAuthException catch (e) {
        return e.message ?? 'Registration failed (${e.code}).';
      } catch (e) {
        return 'Registration error: $e';
      }
    }

    final newConsultant = Consultant(
      id: uid,
      name: name.trim(),
      role: role.trim(),
      isCeo: false,
      city: city,
      phone: cleanPhone,
      whatsapp: whatsapp,
      email: email.trim(),
      bio: bio.trim(),
      specialties: specialties,
      totalClients: initialClients,
      experienceYears: 2,
    );

    _consultants.add(newConsultant);
    _activeConsultant = newConsultant;
    notifyListeners();

    if (_db != null) {
      try {
        await _db!.collection('consultants').doc(uid).set(newConsultant.toMap());
      } catch (e) {
        debugPrint('Firestore consultant save fallback: $e');
      }
    }
    return null;
  }

  void signInAsDemoConsultant(Consultant consultant) {
    _activeConsultant = consultant;
    notifyListeners();
  }

  Future<void> signOut() async {
    _activeConsultant = null;
    try {
      await _auth?.signOut();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> createPost({
    required PostCategory category,
    required String title,
    required String content,
    required int newClientsCount,
  }) async {
    final author = _activeConsultant;
    if (author == null) return;

    final postId = 'post_${DateTime.now().millisecondsSinceEpoch}';
    final post = ConsultantPost(
      id: postId,
      consultantId: author.id,
      consultantName: author.name,
      consultantRole: author.role,
      city: author.city,
      isCeo: author.isCeo,
      category: category,
      title: title.trim(),
      content: content.trim(),
      newClientsCount: newClientsCount,
      likesCount: 0,
      createdAt: DateTime.now(),
    );

    _posts.insert(0, post);

    // Increment consultant's totalClients counter if newClientsCount > 0.
    if (newClientsCount > 0) {
      final index = _consultants.indexWhere((c) => c.id == author.id);
      if (index != -1) {
        final updated = _consultants[index].copyWith(
          totalClients: _consultants[index].totalClients + newClientsCount,
        );
        _consultants[index] = updated;
        _activeConsultant = updated;
      }
    }
    notifyListeners();

    if (_db != null) {
      try {
        await _db!.collection('posts').doc(postId).set(post.toMap());
        if (newClientsCount > 0) {
          await _db!.collection('consultants').doc(author.id).update({
            'totalClients': FieldValue.increment(newClientsCount),
          });
        }
      } catch (e) {
        debugPrint('Firestore post save fallback: $e');
      }
    }
  }

  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final alreadyLiked = _likedPostIds.contains(postId);
    final delta = alreadyLiked ? -1 : 1;
    if (alreadyLiked) {
      _likedPostIds.remove(postId);
    } else {
      _likedPostIds.add(postId);
    }

    final current = _posts[index];
    _posts[index] = current.copyWith(
      likesCount: (current.likesCount + delta).clamp(0, 999999),
    );
    notifyListeners();

    if (_db != null) {
      try {
        await _db!.collection('posts').doc(postId).update({
          'likesCount': FieldValue.increment(delta),
        });
      } catch (e) {
        debugPrint('Firestore like fallback: $e');
      }
    }
  }

  Future<void> submitInquiry({
    required String customerName,
    required String customerPhone,
    required String customerCity,
    required Consultant targetConsultant,
    required String topic,
    required String message,
  }) async {
    final id = 'inq_${DateTime.now().millisecondsSinceEpoch}';
    final inquiry = CustomerInquiry(
      id: id,
      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      customerCity: customerCity.trim(),
      targetConsultantId: targetConsultant.id,
      targetConsultantName: targetConsultant.name,
      topic: topic.trim(),
      message: message.trim(),
      createdAt: DateTime.now(),
    );

    _inquiries.insert(0, inquiry);
    notifyListeners();

    if (_db != null) {
      try {
        await _db!.collection('inquiries').doc(id).set(inquiry.toMap());
      } catch (e) {
        debugPrint('Firestore inquiry save fallback: $e');
      }
    }
  }
}
