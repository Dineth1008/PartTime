import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/job.dart';

class JobService {
  bool get _isConfigured {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Job>> fetchJobs() async {
    if (!_isConfigured) return _demoJobs;

    final rows = await Supabase.instance.client
        .from('jobs')
        .select()
        .order('is_urgent', ascending: false)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => Job.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  static const List<Job> _demoJobs = [
    Job(
      id: 'demo-1',
      title: 'Wedding Event Crew',
      category: 'Event Crew',
      district: 'Colombo',
      payment: 4000,
      paymentType: 'Daily Cash',
      mealsProvided: true,
      transportProvided: true,
      jobDate: 'Today',
      isUrgent: true,
      contactNumber: '0771234567',
      description:
          'Help with guest seating, table setup and evening event operations.',
      createdAt: null,
    ),
    Job(
      id: 'demo-2',
      title: 'Weekend Delivery Rider',
      category: 'Delivery',
      district: 'Gampaha',
      payment: 3000,
      paymentType: 'Bank Transfer',
      mealsProvided: false,
      transportProvided: false,
      jobDate: '2026-12-12',
      isUrgent: false,
      contactNumber: '0712345678',
      description:
          'Own a motorbike and valid licence. Deliver parcels for a one-day shift.',
      createdAt: null,
    ),
  ];
}
