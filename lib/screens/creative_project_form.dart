import 'package:material_ui/material_ui.dart';
import 'package:myportfolio_mobile/models/creative_project.dart';
import 'package:myportfolio_mobile/models/portfolio_item.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:myportfolio_mobile/services/auth_state.dart';
import 'package:myportfolio_mobile/widgets/auth_guard.dart';
import 'package:myportfolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Menyimpan controller untuk setiap item media (PortfolioItem) dalam form.
class _PortfolioItemControllers {
  final TextEditingController title = TextEditingController();
  final TextEditingController imageUrl = TextEditingController();
  final TextEditingController videoEmbedUrl = TextEditingController();

  void dispose() {
    title.dispose();
    imageUrl.dispose();
    videoEmbedUrl.dispose();
  }
}

/// Halaman form utk menambahkan creative project beserta item medianya.
class CreativeProjectFormPage extends StatefulWidget {
  const CreativeProjectFormPage({super.key});

  @override
  State<CreativeProjectFormPage> createState() =>
      _CreativeProjectFormPageState();
}

class _CreativeProjectFormPageState extends State<CreativeProjectFormPage> {
  static const int _maxPortfolioItems = 3;

  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startedAtController = TextEditingController();
  final _endedAtController = TextEditingController();

  final List<_PortfolioItemControllers> _portfolioItems = [];

  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _startedAtController.dispose();
    _endedAtController.dispose();
    for (final item in _portfolioItems) {
      item.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool _isValidHttpUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  bool _isValidImagePathOrUrl(String value) {
    return value.startsWith('/static/') ||
        value.startsWith('/media/') ||
        _isValidHttpUrl(value);
  }

  Future<void> _pickDate({required bool isStartDate}) async {
    final now = DateTime.now();
    final initialDate = isStartDate
        ? (_startedAt ?? now)
        : (_endedAt ?? _startedAt ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      if (isStartDate) {
        _startedAt = picked;
        _startedAtController.text = _formatDate(picked);
      } else {
        _endedAt = picked;
        _endedAtController.text = _formatDate(picked);
      }
    });
  }

  void _clearEndDate() {
    setState(() {
      _endedAt = null;
      _endedAtController.clear();
    });
  }

  void _addPortfolioItem() {
    if (_portfolioItems.length >= _maxPortfolioItems) return;
    setState(() {
      _portfolioItems.add(_PortfolioItemControllers());
    });
  }

  void _removePortfolioItem(int index) {
    setState(() {
      final removed = _portfolioItems.removeAt(index);
      removed.dispose();
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _descriptionController.clear();
    _startedAtController.clear();
    _endedAtController.clear();
    setState(() {
      for (final item in _portfolioItems) {
        item.dispose();
      }
      _portfolioItems.clear();
      _startedAt = null;
      _endedAt = null;
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    final newProject = CreativeProject(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      startedAt: _formatDate(_startedAt!),
      endedAt: _endedAt != null ? _formatDate(_endedAt!) : null,
    );

    final pendingItems = _portfolioItems.map((item) {
      final imageUrl = item.imageUrl.text.trim();
      final videoUrl = item.videoEmbedUrl.text.trim();
      return PortfolioItem(
        title: item.title.text.trim(),
        imageUrl: imageUrl.isEmpty ? null : imageUrl,
        videoEmbedUrl: videoUrl.isEmpty ? null : videoUrl,
      );
    }).toList();

    setState(() {
      _isSubmitting = true;
    });

    try {
      final apiClient = context.read<ApiClient>();
      final createdProject = await apiClient.createCreativeProject(
        newProject,
        token: token,
      );

      final createdItems = <PortfolioItem>[];
      final createdProjectId = createdProject.id;
      if (createdProjectId != null) {
        for (final item in pendingItems) {
          final createdItem = await apiClient.createPortfolioItem(
            createdProjectId,
            item,
            token: token,
          );
          createdItems.add(createdItem);
        }
      }

      if (!mounted) return;

      final endedAtText =
          createdProject.endedAt ?? 'Masih berlangsung (Present)';

      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Creative project berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nama Karya/Acara: ${createdProject.title}'),
                  const SizedBox(height: 4),
                  Text('Deskripsi: ${createdProject.description}'),
                  const SizedBox(height: 4),
                  Text('Tanggal Mulai: ${createdProject.startedAt}'),
                  const SizedBox(height: 4),
                  Text('Tanggal Selesai: $endedAtText'),
                  const SizedBox(height: 8),
                  Text(
                    'Item Media (${createdItems.length}):',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (createdItems.isEmpty)
                    const Text('- Tidak ada item media')
                  else
                    ...createdItems.asMap().entries.map((entry) {
                      final idx = entry.key + 1;
                      final item = entry.value;
                      final imageText = (item.imageUrl ?? '').isEmpty
                          ? '-'
                          : item.imageUrl!;
                      final videoText = (item.videoEmbedUrl ?? '').isEmpty
                          ? '-'
                          : item.videoEmbedUrl!;
                      return Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$idx. ${item.title}'),
                            Text('   Gambar: $imageText'),
                            Text('   Video: $videoText'),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _resetForm();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Sesi berakhir. Silakan login kembali.'),
            ),
          );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menambahkan creative project (${e.statusCode})',
              ),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
      suffixIcon: suffixIcon,
    );
  }

  Widget _buildPortfolioItemCard(int index, _PortfolioItemControllers item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 1.0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item Media #${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  tooltip: 'Hapus item media',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _removePortfolioItem(index),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            TextFormField(
              controller: item.title,
              maxLength: 255,
              decoration: _inputDecoration(
                label: 'Judul Media (Alt Text)',
                hint: 'Contoh: Dokumentasi Hari ke-1',
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul item media tidak boleh kosong!';
                }
                if (value.trim().length > 255) {
                  return 'Judul item media maksimal 255 karakter!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12.0),
            TextFormField(
              controller: item.imageUrl,
              maxLength: 500,
              keyboardType: TextInputType.url,
              decoration: _inputDecoration(
                label: 'URL / Path Gambar (opsional)',
                hint: 'Link Imgur atau /static/img/...',
              ),
              validator: (String? value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.length > 500) {
                  return 'URL/path gambar maksimal 500 karakter!';
                }
                if (trimmed.isNotEmpty && !_isValidImagePathOrUrl(trimmed)) {
                  return 'Gunakan URL http(s):// atau path /static/...!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12.0),
            TextFormField(
              controller: item.videoEmbedUrl,
              keyboardType: TextInputType.url,
              decoration: _inputDecoration(
                label: 'URL Embed Video (opsional)',
                hint: 'Contoh: https://www.youtube.com/embed/...',
              ),
              validator: (String? value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isNotEmpty && !_isValidHttpUrl(trimmed)) {
                  return 'Masukkan URL valid (diawali http:// atau https://)!';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tambah Creative Project',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0C0E1A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                maxLength: 255,
                decoration: _inputDecoration(
                  label: 'Nama Karya / Acara',
                  hint: 'Contoh: Dokumentasi CF18',
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama karya/acara tidak boleh kosong!';
                  }
                  if (value.trim().length > 255) {
                    return 'Nama karya/acara maksimal 255 karakter!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12.0),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: _inputDecoration(
                  label: 'Deskripsi Acara',
                  hint: 'Ceritakan tentang karya/acara ini...',
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi acara tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),

              TextFormField(
                controller: _startedAtController,
                readOnly: true,
                decoration: _inputDecoration(
                  label: 'Tanggal Mulai',
                  hint: 'Pilih tanggal mulai (YYYY-MM-DD)',
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(isStartDate: true),
                validator: (String? value) {
                  if (_startedAt == null ||
                      value == null ||
                      value.trim().isEmpty) {
                    return 'Tanggal mulai harus dipilih!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),

              TextFormField(
                controller: _endedAtController,
                readOnly: true,
                decoration: _inputDecoration(
                  label: 'Tanggal Selesai (opsional)',
                  hint: 'Kosongkan jika masih berlangsung',
                  suffixIcon: _endedAt != null
                      ? IconButton(
                          tooltip: 'Hapus tanggal selesai',
                          icon: const Icon(Icons.clear),
                          onPressed: _clearEndDate,
                        )
                      : const Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(isStartDate: false),
                validator: (String? value) {
                  if (_endedAt != null &&
                      _startedAt != null &&
                      _endedAt!.isBefore(_startedAt!)) {
                    return 'Tanggal selesai tidak boleh lebih awal dari tanggal mulai!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20.0),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Item Media (${_portfolioItems.length}/$_maxPortfolioItems)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _portfolioItems.length < _maxPortfolioItems
                        ? _addPortfolioItem
                        : null,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Tambah Item'),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),

              ..._portfolioItems.asMap().entries.map(
                (entry) => _buildPortfolioItemCard(entry.key, entry.value),
              ),

              const SizedBox(height: 20.0),

              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32.0,
                      vertical: 14.0,
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submitForm,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
