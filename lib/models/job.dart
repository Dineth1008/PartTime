class Job {
  const Job({
    required this.id,
    required this.title,
    required this.category,
    required this.district,
    required this.payment,
    required this.paymentType,
    required this.mealsProvided,
    required this.transportProvided,
    required this.jobDate,
    required this.isUrgent,
    required this.contactNumber,
    required this.description,
    this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final String district;
  final int payment;
  final String paymentType;
  final bool mealsProvided;
  final bool transportProvided;
  final String jobDate;
  final bool isUrgent;
  final String contactNumber;
  final String description;
  final DateTime? createdAt;

  factory Job.fromMap(Map<String, dynamic> map) {
    return Job(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Untitled job',
      category: map['category']?.toString() ?? 'Other',
      district: map['district']?.toString() ?? 'Sri Lanka',
      payment: (map['payment'] is int)
          ? map['payment'] as int
          : int.tryParse(map['payment']?.toString() ?? '') ?? 0,
      paymentType: map['payment_type']?.toString() ?? 'Daily Cash',
      mealsProvided: map['meals_provided'] == true,
      transportProvided: map['transport_provided'] == true,
      jobDate: map['job_date']?.toString() ?? 'Today',
      isUrgent: map['is_urgent'] == true,
      contactNumber: map['contact_number']?.toString() ?? '',
      description: map['description']?.toString() ?? 'No description provided.',
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(map['created_at'].toString()),
    );
  }
}
