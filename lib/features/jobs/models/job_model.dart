import 'package:cloud_firestore/cloud_firestore.dart';

enum JobStatus { pending, accepted, rejected, completed, cancelled }

class JobRequest {
  final String id;
  final String clientId;
  final String fundiId;
  final String description;
  final JobStatus status;
  final double? price;
  final DateTime scheduledTime;
  final DateTime createdAt;

  const JobRequest({
    required this.id,
    required this.clientId,
    required this.fundiId,
    required this.description,
    required this.status,
    this.price,
    required this.scheduledTime,
    required this.createdAt,
  });

  factory JobRequest.fromMap(Map<String, dynamic> map, String id) {
    return JobRequest(
      id: id,
      clientId: map['clientId'] as String,
      fundiId: map['fundiId'] as String,
      description: map['description'] as String,
      status: JobStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => JobStatus.pending,
      ),
      price: (map['price'] as num?)?.toDouble(),
      scheduledTime:
          (map['scheduledTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'fundiId': fundiId,
      'description': description,
      'status': status.name,
      'price': price,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
