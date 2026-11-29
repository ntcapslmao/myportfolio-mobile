import 'package:material_ui/material_ui.dart';
import 'package:myportfolio_mobile/models/education.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:myportfolio_mobile/services/auth_state.dart';
import 'package:myportfolio_mobile/widgets/auth_guard.dart';
import 'package:myportfolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Halaman formulir untuk menambahkan riwayat edukasi portofolio.
class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _institutionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startedAtController = TextEditingController();
  final _endedAtController = TextEditingController();

  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _descriptionController.dispose();
    _startedAtController.dispose();
    _endedAtController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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

  void _resetForm() {
    _formKey.currentState?.reset();
    _institutionController.clear();
    _degreeController.clear();
    _descriptionController.clear();
    _startedAtController.clear();
    _endedAtController.clear();
    setState(() {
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

    final newEducation = Education(
      institution: _institutionController.text.trim(),
      degree: _degreeController.text.trim(),
      description: _descriptionController.text.trim(),
      startedAt: _formatDate(_startedAt!),
      endedAt: _endedAt != null ? _formatDate(_endedAt!) : null,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final created = await context.read<ApiClient>().createEducation(
        newEducation,
        token: token,
      );
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Edukasi berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Institusi: ${created.institution}'),
                  const SizedBox(height: 4),
                  Text('Gelar/Jurusan: ${created.degree}'),
                  const SizedBox(height: 4),
                  Text(
                    'Deskripsi: ${created.description.isEmpty ? '-' : created.description}',
                  ),
                  const SizedBox(height: 4),
                  Text('Tanggal Mulai: ${created.startedAt}'),
                  const SizedBox(height: 4),
                  Text(
                    'Tanggal Selesai: ${created.endedAt ?? 'Masih berlangsung (Present)'}',
                  ),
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
              content: Text('Gagal menambahkan edukasi (${e.statusCode})'),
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
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tambah Edukasi',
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
                controller: _institutionController,
                maxLength: 255,
                decoration: _inputDecoration(
                  label: 'Nama Institusi',
                  hint: 'Contoh: Universitas Indonesia',
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama institusi tidak boleh kosong!';
                  }
                  if (value.trim().length > 255) {
                    return 'Nama institusi maksimal 255 karakter!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12.0),

              TextFormField(
                controller: _degreeController,
                maxLength: 255,
                decoration: _inputDecoration(
                  label: 'Gelar / Jurusan',
                  hint: 'Contoh: S1 Ilmu Komputer',
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Gelar/jurusan tidak boleh kosong!';
                  }
                  if (value.trim().length > 255) {
                    return 'Gelar/jurusan maksimal 255 karakter!';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12.0),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: _inputDecoration(
                  label: 'Deskripsi (opsional)',
                  hint: 'Jelaskan pencapaian, organisasi, atau aktivitas...',
                ),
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
              const SizedBox(height: 24.0),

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
