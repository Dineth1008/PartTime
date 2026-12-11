import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/job.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({
    super.key,
    required this.job,
    required this.isSaved,
    required this.onToggleSaved,
  });

  final Job job;
  final bool isSaved;
  final VoidCallback onToggleSaved;

  Future<void> _launch(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _whatsappNumber(String number) {
    final digits = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('94')) return digits;
    if (digits.startsWith('0')) return '94${digits.substring(1)}';
    return digits;
  }

  @override
  Widget build(BuildContext context) {
    final message = 'Hi, I saw your ${job.title} post on PartTime.lk. Is this position still available?';
    final whatsappUrl = Uri.parse(
      'https://wa.me/${_whatsappNumber(job.contactNumber)}?text=${Uri.encodeComponent(message)}',
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Text('Job Details'),
        actions: [
          IconButton(
            onPressed: onToggleSaved,
            icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          if (job.isUrgent)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF97316),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'URGENT • TODAY',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
              ),
            ),
          Text(job.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Text('LKR ${_formatPayment(job.payment)}',
              style: const TextStyle(
                  color: Color(0xFF34D399),
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          _DetailCard(children: [
            _detailRow(Icons.location_on_rounded, 'District', job.district),
            _detailRow(Icons.category_rounded, 'Category', job.category),
            _detailRow(Icons.calendar_month_rounded, 'Date', job.jobDate),
            _detailRow(Icons.payments_rounded, 'Payment', job.paymentType),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (job.mealsProvided)
              _perk(Icons.restaurant_rounded, 'Meals provided'),
            if (job.transportProvided)
              _perk(Icons.directions_bus_rounded, 'Transport provided'),
          ]),
          const SizedBox(height: 20),
          const Text('Description',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 8),
          Text(job.description,
              style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.6, fontSize: 15)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: const Color(0xFF0F172A),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: job.contactNumber.isEmpty
                    ? null
                    : () => _launch(Uri(scheme: 'tel', path: job.contactNumber)),
                icon: const Icon(Icons.call_rounded),
                label: const Text('Call Now'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF475569)),
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: job.contactNumber.isEmpty
                    ? null
                    : () => _launch(whatsappUrl),
                icon: const Icon(Icons.chat_rounded),
                label: const Text('WhatsApp'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  String _formatPayment(int payment) {
    final value = payment.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) buffer.write(',');
      buffer.write(value[i]);
    }
    return buffer.toString();
  }

  Widget _DetailCard({required List<Widget> children}) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: children),
      );

  Widget _detailRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(icon, color: const Color(0xFF34D399), size: 20),
          const SizedBox(width: 10),
          Text('$label: ',
              style:
                  const TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          Expanded(child: Text(value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700))),
        ]),
      );

  Widget _perk(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF14532D),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: const Color(0xFF86EFAC)),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFFDCFCE7),
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ]),
      );
}
