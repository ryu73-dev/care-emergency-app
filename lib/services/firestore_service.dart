import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  Future<void> createAlert({
    required String facilityId,
    required String title,
    required String message,
    required String priority,
    required String createdBy,
    String? department,
  }) async {
    await _firestore.collection('alerts').add({
      'facilityId': facilityId,
      'title': title,
      'message': message,
      'priority': priority,
      'department': department,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'readBy': <String>[],
    });
  }

  Future<void> submitSafetyCheck({
    required String facilityId,
    required String userId,
    required String status,
    required String comment,
  }) async {
    await _firestore.collection('safety_checks').add({
      'facilityId': facilityId,
      'userId': userId,
      'status': status,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> submitDamageReport({
    required String facilityId,
    required String reporterId,
    required String description,
    File? image,
  }) async {
    String? imageUrl;
    if (image != null) {
      final fileName = 'damage_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref('damage_reports/$facilityId/$fileName');
      await ref.putFile(image);
      imageUrl = await ref.getDownloadURL();
    }

    await _firestore.collection('damage_reports').add({
      'facilityId': facilityId,
      'reporterId': reporterId,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLifeline({
    required String facilityId,
    required String type,
    required String status,
    required String updatedBy,
  }) async {
    await _firestore.collection('lifeline_status').doc('${facilityId}_$type').set({
      'facilityId': facilityId,
      'type': type,
      'status': status,
      'updatedBy': updatedBy,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchAlerts(String facilityId) {
    return _firestore
        .collection('alerts')
        .where('facilityId', isEqualTo: facilityId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchManuals(String facilityId) {
    return _firestore
        .collection('manuals')
        .where('facilityId', isEqualTo: facilityId)
        .snapshots();
  }

  Future<void> markAlertAsRead({
    required String alertId,
    required String userId,
  }) async {
    await _firestore.collection('alerts').doc(alertId).update({
      'readBy': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> sendDepartmentMessage({
    required String facilityId,
    required String department,
    required String senderId,
    required String message,
  }) async {
    await _firestore.collection('department_messages').add({
      'facilityId': facilityId,
      'department': department,
      'senderId': senderId,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
