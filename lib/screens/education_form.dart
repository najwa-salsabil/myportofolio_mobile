import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/date_formatter.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key, this.openedFromList = false});

  final bool openedFromList;

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  String _institution = "";
  String _degree = "S1";
  String _fieldOfStudy = "";
  String _gpa = "";
  String _description = "";
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isOngoing = false;
  bool _isSubmitting = false;

  final List<String> _degrees = const ['SMA/SMK', 'D3', 'D4', 'S1', 'S2', 'S3'];

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime(2040),
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = formatDisplayDate(picked);
      } else {
        _endDate = picked;
        _endDateController.text = formatDisplayDate(picked);
      }
    });
  }

  InputDecoration _inputDecoration(
    String label, {
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _startDateController.clear();
    _endDateController.clear();
    setState(() {
      _institution = "";
      _degree = "S1";
      _fieldOfStudy = "";
      _gpa = "";
      _description = "";
      _startDate = null;
      _endDate = null;
      _isOngoing = false;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _goToList() {
    if (widget.openedFromList) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const EducationListScreen()),
      );
    }
  }

  void _showSuccessDialog(Education education) {
    final gpaText = education.gpa?.toStringAsFixed(2) ?? '-';
    final descriptionText = education.description.isEmpty
        ? '-'
        : education.description;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edukasi berhasil disimpan!'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institusi: ${education.institution}'),
                Text('Jenjang: ${education.degree}'),
                Text('Jurusan: ${education.fieldOfStudy}'),
                Text(
                  'Periode: ${formatPeriod(education.startDate, education.endDate)}',
                ),
                Text('IPK: $gpaText'),
                Text('Deskripsi: $descriptionText'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Tambah Lagi'),
              onPressed: () {
                Navigator.pop(dialogContext);
                _resetForm();
              },
            ),
            TextButton(
              child: const Text('Lihat Daftar'),
              onPressed: () {
                Navigator.pop(dialogContext);
                _goToList();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final apiClient = context.read<ApiClient>();
    final authState = context.read<AuthState>();

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    setState(() {
      _isSubmitting = true;
    });

    final gpaText = _gpa.trim().replaceAll(',', '.');
    final newEducation = Education(
      institution: _institution.trim(),
      degree: _degree,
      fieldOfStudy: _fieldOfStudy.trim(),
      startDate: _startDate!,
      endDate: _isOngoing ? null : _endDate,
      gpa: gpaText.isEmpty ? null : double.parse(gpaText),
      description: _description.trim(),
    );

    try {
      final created = await apiClient.createEducation(
        newEducation,
        token: authState.token!,
      );
      if (!mounted) return;
      _showSuccessDialog(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await authState.logout();
        if (!mounted) return;
        _showSnackBar('Sesi kamu sudah berakhir. Silakan login ulang.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 400) {
        _showSnackBar('Data ditolak server (400). Periksa kembali isian kamu.');
      } else if (e.statusCode == 403) {
        _showSnackBar('Akun kamu tidak punya izin menambah data (403).');
      } else {
        _showSnackBar('Gagal menyimpan edukasi (${e.statusCode}).');
      }
    } on Exception {
      if (!mounted) return;
      _showSnackBar('Tidak dapat terhubung ke server.');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Education Form'),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Institution ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _inputDecoration(
                    "Nama Institusi",
                    hint: "Contoh: Universitas Indonesia",
                  ),
                  onChanged: (String value) => _institution = value,
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama institusi tidak boleh kosong!";
                    }
                    if (value.trim().length > 100) {
                      return "Nama institusi maksimal 100 karakter!";
                    }
                    return null;
                  },
                ),
              ),

              // === Degree ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: _inputDecoration("Jenjang"),
                  initialValue: _degree,
                  items: _degrees
                      .map(
                        (degree) => DropdownMenuItem(
                          value: degree,
                          child: Text(degree),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _degree = newValue!;
                    });
                  },
                ),
              ),

              // === Field of Study ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _inputDecoration(
                    "Jurusan / Bidang Studi",
                    hint: "Contoh: Sistem Informasi",
                  ),
                  onChanged: (String value) => _fieldOfStudy = value,
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Jurusan tidak boleh kosong!";
                    }
                    if (value.trim().length > 100) {
                      return "Jurusan maksimal 100 karakter!";
                    }
                    return null;
                  },
                ),
              ),

              // === Start & End Date ===
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        controller: _startDateController,
                        readOnly: true,
                        decoration: _inputDecoration(
                          "Tanggal Mulai",
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                        onTap: () => _pickDate(isStart: true),
                        validator: (String? value) {
                          if (_startDate == null) {
                            return "Tanggal mulai wajib diisi!";
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        controller: _endDateController,
                        readOnly: true,
                        enabled: !_isOngoing,
                        decoration: _inputDecoration(
                          "Tanggal Selesai",
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                        onTap: () => _pickDate(isStart: false),
                        validator: (String? value) {
                          if (_isOngoing) return null;
                          if (_endDate == null) {
                            return "Tanggal selesai wajib diisi!";
                          }
                          if (_startDate != null &&
                              _endDate!.isBefore(_startDate!)) {
                            return "Tidak boleh sebelum tanggal mulai!";
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ],
              ),

              // === Ongoing Checkbox ===
              CheckboxListTile(
                title: const Text("Masih menempuh pendidikan ini"),
                value: _isOngoing,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _isOngoing = value ?? false;
                    if (_isOngoing) {
                      _endDate = null;
                      _endDateController.clear();
                    }
                  });
                },
              ),

              // === GPA ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _inputDecoration(
                    "IPK (opsional)",
                    hint: "Contoh: 3.75",
                  ),
                  onChanged: (String value) => _gpa = value,
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    final gpa = double.tryParse(
                      value.trim().replaceAll(',', '.'),
                    );
                    if (gpa == null) {
                      return "IPK harus berupa angka!";
                    }
                    if (gpa < 0 || gpa > 4) {
                      return "IPK harus di antara 0.00 dan 4.00!";
                    }
                    final pattern = RegExp(r'^\d+([.,]\d{1,2})?$');
                    if (!pattern.hasMatch(value.trim())) {
                      return "IPK maksimal 2 angka di belakang koma!";
                    }
                    return null;
                  },
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 4,
                  decoration: _inputDecoration(
                    "Deskripsi (opsional)",
                    hint: "Organisasi, prestasi, atau mata kuliah unggulan",
                  ),
                  onChanged: (String value) => _description = value,
                  validator: (String? value) {
                    if (value != null && value.trim().length > 300) {
                      return "Deskripsi maksimal 300 karakter!";
                    }
                    return null;
                  },
                ),
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(primaryColor),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "Simpan",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
