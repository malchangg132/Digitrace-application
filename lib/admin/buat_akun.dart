
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuatAkunScreen extends StatefulWidget {
  const BuatAkunScreen({super.key});

  @override
  State<BuatAkunScreen> createState() => _BuatAkunScreenState();
}

class _BuatAkunScreenState extends State<BuatAkunScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();
  final _namaC = TextEditingController();
  final _nipC = TextEditingController();
  final _jabatanC = TextEditingController();

  String _jenisAkun = 'user';
  bool _isPasswordHidden = true;
  bool _isLoading = false;

  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    _emailC.dispose();
    _passwordC.dispose();
    _namaC.dispose();
    _nipC.dispose();
    _jabatanC.dispose();
    super.dispose();
  }

  Future<void> _buatAkun() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await supabase.functions.invoke(
        'tambah-akun',
        body: {
          'jenisAkun': _jenisAkun,
          'nama': _namaC.text.trim(),
          'email': _emailC.text.trim(),
          'password': _passwordC.text,
          if (_jenisAkun == 'guru') ...{
            'nip': _nipC.text.trim(),
            'jabatan': _jabatanC.text.trim(),
          },
        },
      );

      if (response.status != 200) {
        final data = response.data;
        final pesan = data is Map
            ? data['error']?.toString()
            : data.toString();

        throw Exception(pesan ?? 'Gagal membuat akun.');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun berhasil dibuat!'),
          backgroundColor: Colors.green,
        ),
      );

      _formKey.currentState!.reset();
      _emailC.clear();
      _passwordC.clear();
      _namaC.clear();
      _nipC.clear();
      _jabatanC.clear();

      setState(() {
        _jenisAkun = 'user';
      });
    } on FunctionException catch (e) {
      if (!mounted) return;

      final details = e.details;
      final pesan = details is Map
          ? details['error']?.toString()
          : details?.toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan ?? 'Gagal menghubungi server.'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat akun: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF28527A),
          width: 1.5,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String pesanError,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _inputDecoration(label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return pesanError;
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),

              const Text(
                'Buat Akun',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF28527A),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.10),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jenis Akun',
                      style: TextStyle(
                        color: Color(0xFF718096),
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      value: _jenisAkun,
                      decoration: _inputDecoration('Pilih Jenis Akun'),
                      items: const [
                        DropdownMenuItem(
                          value: 'user',
                          child: Text('User/Alumni'),
                        ),
                        DropdownMenuItem(
                          value: 'guru',
                          child: Text('Guru'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _jenisAkun = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: 'Email',
                      controller: _emailC,
                      pesanError: 'Email wajib diisi',
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _passwordC,
                      obscureText: _isPasswordHidden,
                      decoration: _inputDecoration('Password').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordHidden
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordHidden = !_isPasswordHidden;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password wajib diisi';
                        }
                        if (value.length < 6) {
                          return 'Password minimal 6 karakter';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: 'Nama Akun',
                      controller: _namaC,
                      pesanError: 'Nama wajib diisi',
                    ),

                    if (_jenisAkun == 'guru') ...[
                      const SizedBox(height: 20),

                      _buildField(
                        label: 'NIP',
                        controller: _nipC,
                        pesanError: 'NIP wajib diisi',
                      ),

                      const SizedBox(height: 20),

                      _buildField(
                        label: 'Jabatan',
                        controller: _jabatanC,
                        pesanError: 'Jabatan wajib diisi',
                      ),
                    ],

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _buatAkun,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF28527A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Buat Akun',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
