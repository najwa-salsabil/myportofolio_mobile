import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/utils/date_formatter.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  Widget _buildSection(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(value.isEmpty ? '-' : value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final endDate = education.endDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Edukasi'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              education.institution,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Chip(
              avatar: Icon(
                education.isOngoing ? Icons.schedule : Icons.check_circle,
                size: 18,
              ),
              label: Text(education.isOngoing ? 'Sedang ditempuh' : 'Lulus'),
            ),
            const SizedBox(height: 16),
            _buildSection(context, 'Jenjang', education.degree),
            _buildSection(
              context,
              'Jurusan / Bidang Studi',
              education.fieldOfStudy,
            ),
            _buildSection(
              context,
              'Tanggal Mulai',
              formatDisplayDate(education.startDate),
            ),
            _buildSection(
              context,
              'Tanggal Selesai',
              endDate == null ? 'Sekarang' : formatDisplayDate(endDate),
            ),
            _buildSection(
              context,
              'IPK',
              education.gpa?.toStringAsFixed(2) ?? '',
            ),
            _buildSection(context, 'Deskripsi', education.description),
          ],
        ),
      ),
    );
  }
}