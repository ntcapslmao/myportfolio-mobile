import 'package:material_ui/material_ui.dart';
import 'package:myportfolio_mobile/models/creative_project.dart';
import 'package:myportfolio_mobile/models/portfolio_item.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

class CreativeProjectDetailScreen extends StatelessWidget {
  const CreativeProjectDetailScreen({required this.project, super.key});

  final CreativeProject project;

  String _resolveImageUrl(String rawUrl, String baseUrl) {
    if (rawUrl.startsWith('/')) {
      return '$baseUrl$rawUrl';
    }
    return rawUrl;
  }

  Widget _buildMediaCard(PortfolioItem item, String baseUrl) {
    final imageUrl = item.imageUrl ?? '';
    final videoUrl = item.videoEmbedUrl ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            if (imageUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _resolveImageUrl(imageUrl, baseUrl),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 140,
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const Text('Failed to load media image'),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                'Image: $imageUrl',
                style: const TextStyle(fontSize: 12),
              ),
            ],
            if (videoUrl.isNotEmpty) ...[
              const SizedBox(height: 6),
              SelectableText(
                'Video Embed: $videoUrl',
                style: const TextStyle(fontSize: 12),
              ),
            ],
            if (imageUrl.isEmpty && videoUrl.isEmpty) ...[
              const SizedBox(height: 4),
              const Text('No media URLs attached.'),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseUrl = context.read<ApiClient>().baseUrl;
    final period = '${project.startedAt} – ${project.endedAt ?? 'Present'}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          project.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF0C0E1A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 6),
                Text(period),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(project.description),
            const SizedBox(height: 20),
            Text(
              'Media Items (${project.items.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            if (project.items.isEmpty)
              const Text('No media items attached to this creative project.')
            else
              ...project.items.map((item) => _buildMediaCard(item, baseUrl)),
          ],
        ),
      ),
    );
  }
}
