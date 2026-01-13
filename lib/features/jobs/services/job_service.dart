import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_fundi/features/jobs/models/job_model.dart';
import 'package:flutter/foundation.dart';

class JobService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createJobRequest(JobRequest job) async {
    try {
      await _firestore.collection('jobs').doc(job.id).set(job.toMap());
    } catch (e) {
      debugPrint('Error creating job request: $e');
      rethrow;
    }
  }

  Stream<List<JobRequest>> getJobsForClient(String clientId) {
    return _firestore
        .collection('jobs')
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => JobRequest.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<JobRequest>> getJobsForFundi(String fundiId) {
    return _firestore
        .collection('jobs')
        .where('fundiId', isEqualTo: fundiId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => JobRequest.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> updateJobStatus(String jobId, JobStatus status) async {
    await _firestore.collection('jobs').doc(jobId).update({
      'status': status.name,
    });
  }
}
