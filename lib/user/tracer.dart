import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'package:digitrace/services/sesi.dart';
import 'package:digitrace/services/tracer_service.dart';
import 'package:digitrace/models/tracer_study.dart';
import 'terima_kasih.dart';

class TracerResult {
  final String status;
  final String namaUniversitas;
  final String programStudi;
  final String perusahaan;
  final String posisi;

  const TracerResult({
    required this.status,
    required this.namaUniversitas,
    required this.programStudi,
    required this.perusahaan,
    required this.posisi,
  });
}

class TracerScreen extends StatefulWidget {
  final Function(TracerResult) onSelesai;

  const TracerScreen({
    super.key,
    required this.onSelesai,
  });

  @override
  State<TracerScreen> createState() => _TracerScreenState();
}

class _TracerScreenState extends State<TracerScreen> {
  bool _isSaving = false;
  bool _loadingAwal = true;  
  bool _sudahAdaBiodata = false; 

  static const List<String> _fieldNames = [
    'ttl',
    'lulus',
    'jurusan',
    'hp',
    'alamat',
    'status',
    'pendidikan',
    'universitas',
    'prodi',
    'masuk',
    'statusPendidikan',
    'statusKerja',
    'perusahaan',
    'posisi',
    'bidang',
    'lokasi',
  ];

  List<String> get _requiredNames => [
        // biodata cuma wajib kalau riwayat masih kosong
        if (!_sudahAdaBiodata) ...[
          'ttl',
          'lulus',
          'jurusan',
          'hp',
          'alamat',
        ],
        if (_statusDipilih == 'Kuliah') ...[
          'pendidikan',
          'universitas',
          'prodi',
          'masuk',
        ],
      ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  String? _statusDipilih;
  String? _statusPendidikanDipilih;
  String? _jurusanDipilih; 
  String? _jenjangDipilih; 

  final Map<String, TextEditingController> _c = {
    for (final n in _fieldNames) n: TextEditingController(),
  };

  final Map<String, GlobalKey<FormFieldState<String>>> _k = {
    for (final n in _fieldNames) n: GlobalKey<FormFieldState<String>>(),
  };

  bool get _isComplete =>
      _requiredNames.every((n) => _c[n]!.text.trim().isNotEmpty);

  @override
  void initState() {
    super.initState();
    _cekDataLama(); // : cek data lama pas form dibuka
  }

  // : Fungsi cek data lama dan otomatis isi form
  Future<void> _cekDataLama() async {
    final sesi = Sesi.akun;
    if (sesi == null) return;

    try {
      final data = await Supabase.instance.client
          .from('alumni')
          .select()
          .eq('id_user', sesi.id)
          .maybeSingle();

      if (data != null) {
        final ttl = data['tempattanggal_lahir']?.toString() ?? '';
        final lulus = data['tahun_lulus']?.toString() ?? '';
        final jurusan = data['jurusan']?.toString() ?? '';
        final hp = data['no_hp']?.toString() ?? '';
        final alamat = data['alamat_lengkap']?.toString() ?? '';

        // kalau salah satu dari biodata sudah ada isinya, kita anggap sudah pernah isi
        if (ttl.isNotEmpty || lulus.isNotEmpty || jurusan.isNotEmpty || hp.isNotEmpty || alamat.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _sudahAdaBiodata = true;
            // otomatis isi form dengan data lama
            _c['ttl']!.text = ttl;
            _c['lulus']!.text = lulus;
            _c['jurusan']!.text = jurusan;
            _jurusanDipilih = jurusan.isNotEmpty ? jurusan : null;
            _c['hp']!.text = hp;
            _c['alamat']!.text = alamat;
          });
        }
      }
    } catch (e) {
      debugPrint('Gagal cek biodata lama: $e');
    } finally {
      if (mounted) {
        setState(() {
          _loadingAwal = false;
        });
      }
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v, String label) {
    if (v == null || v.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  String? _year(String? v, String label) {
    final r = _req(v, label);
    if (r != null) return r;

    final t = v!.trim();
    final y = int.tryParse(t);

    if (y == null || t.length != 4 || y < 1980 || y > 2100) {
      return 'Tahun tidak valid';
    }

    return null;
  }

  String? _hp(String? v) {
    // kalau sudah ada biodata, tidak wajib diisi lagi
    if (_sudahAdaBiodata && (v == null || v.trim().isEmpty)) return null; // <-- UBAH

    final r = _req(v, 'Nomor HP');
    if (r != null) return r;

    if (v!.trim().length < 9 || v.trim().length > 15) {
      return 'Nomor HP harus 9-15 digit';
    }

    return null;
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String? _teks(String name) {
    final t = _c[name]!.text.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    final valid = _formKey.currentState?.validate() ?? false;

    if (!valid) {
      setState(() {
        _autovalidate = AutovalidateMode.onUserInteraction;
      });

      _showSnack('Lengkapi data yang masih kosong atau salah');

      for (final n in _fieldNames) {
        final state = _k[n]!.currentState;
        final ctx = _k[n]!.currentContext;

        if (state != null && state.hasError && ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.25,
            duration: const Duration(milliseconds: 300),
          );
          break;
        }
      }

      return;
    }

    final sesi = Sesi.akun;

    if (sesi == null) {
      _showSnack('Sesi habis, silakan login ulang');
      return;
    }

    // Data yang disimpan ke tabel tracer_study.
    final tracer = TracerStudy(
      idUser: sesi.id,
      statusAktif: _teks('status'),
      jenjangPendidikan:
          _statusDipilih == 'Kuliah' ? _teks('pendidikan') : null,
      statusPendidikan:
          _statusDipilih == 'Kuliah' ? _teks('statusPendidikan') : null,
      namaUniversitas:
          _statusDipilih == 'Kuliah' ? _teks('universitas') : null,
      programStudy:
          _statusDipilih == 'Kuliah' ? _teks('prodi') : null,
      tahunMasuk: _statusDipilih == 'Kuliah'
          ? int.tryParse(_c['masuk']!.text.trim())
          : null,
      statusPekerjaan:
          _statusDipilih == 'Bekerja' ||
                  _statusDipilih == 'Wirausaha' ||
                  _statusDipilih == 'Lainnya'
              ? _teks('statusKerja')
              : null,
      namaPerusahaan:
          _statusDipilih == 'Bekerja' || _statusDipilih == 'Wirausaha'
              ? _teks('perusahaan')
              : null,
      posisiJabatan:
          _statusDipilih == 'Bekerja' || _statusDipilih == 'Wirausaha'
              ? _teks('posisi')
              : null,
      bidangPekerjaan:
          _statusDipilih == 'Bekerja' || _statusDipilih == 'Wirausaha'
              ? _teks('bidang')
              : null,
      lokasiPekerjaan:
          _statusDipilih == 'Bekerja' || _statusDipilih == 'Wirausaha'
              ? _teks('lokasi')
              : null,
    );

    // Data biodata yang disimpan ke tabel alumni.
    final biodata = {
      'tempattanggal_lahir': _teks('ttl'),
      'tahun_lulus': int.tryParse(_c['lulus']!.text.trim()),
      'jurusan': _teks('jurusan'),
      'no_hp': _teks('hp'),
      'alamat_lengkap': _teks('alamat'),
    };

    setState(() {
      _isSaving = true;
    });

    try {
      await TracerService().simpan(
        tracer,
        biodata: biodata,
      );
    } catch (e) {
      debugPrint('Gagal menyimpan tracer: $e');

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showSnack('Gagal menyimpan data tracer: $e');
      return;
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    final hasil = TracerResult(
      status: _c['status']!.text.trim(),
      namaUniversitas: _c['universitas']!.text.trim(),
      programStudi: _c['prodi']!.text.trim(),
      perusahaan: _c['perusahaan']!.text.trim(),
      posisi: _c['posisi']!.text.trim(),
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TerimaKasihScreen(),
      ),
    );

    if (!mounted) return;

    widget.onSelesai(hasil);
  }

  Widget _f(
    String name,
    String label,
    String hint, {
    bool required = true,
    String? Function(String?)? validator,
    TextInputType keyboard = TextInputType.text,
    TextCapitalization cap = TextCapitalization.sentences,
    List<TextInputFormatter>? formatters,
  }) {
    // kalau biodata sudah ada, jangan wajibin isi
    bool isWajib = required && !(_sudahAdaBiodata && ['ttl', 'lulus', 'jurusan', 'hp', 'alamat'].contains(name)); // <-- UBAH

    return _Field(
      label: label,
      hint: hint,
      controller: _c[name]!,
      fieldKey: _k[name]!,
      autovalidate: _autovalidate,
      keyboardType: keyboard,
      capitalization: cap,
      inputFormatters: formatters,
      validator: validator ?? (isWajib ? (v) => _req(v, label) : null),
    );
  }

  Widget _gap() => const SizedBox(height: 18);

  @override
  Widget build(BuildContext context) {
    // : kasih indikator loading pas ngecek data lama
    if (_loadingAwal) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                child: Form(
                  key: _formKey,
                  onChanged: () => setState(() {}),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Tracer Study',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF244B73),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Yuk isi data diri kamu!',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF3F5E86),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 26),

                      const _Heading('Data Diri Alumni'),

                      _SectionCard(
                        children: [
                          _f(
                            'ttl',
                            'Tempat, Tanggal lahir',
                            'Contoh: Malang, 18 April 2009',
                            required: !_sudahAdaBiodata, // <-- UBAH
                          ),
                          _gap(),
                          _f(
                            'lulus',
                            'Tahun Lulus',
                            '2023',
                            required: !_sudahAdaBiodata, // <-- UBAH
                            keyboard: TextInputType.number,
                            validator: (v) => _sudahAdaBiodata && (v == null || v.trim().isEmpty)
                                ? null
                                : _year(v, 'Tahun Lulus'), // <-- UBAH
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                          ),
                          _gap(),

                          // jurusan jadi dropdown 
                          const Text(
                            'Jurusan',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF2F5A8A),
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: _k['jurusan'],
                            initialValue: _jurusanDipilih,
                            isExpanded: true,
                            autovalidateMode: _autovalidate,
                            decoration: InputDecoration(
                              hintText: 'Pilih Jurusan',
                              hintStyle: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFFB4BAC5),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            // validasi dropdown
                            validator: (value) {
                              if (!_sudahAdaBiodata && value == null) {
                                return 'Jurusan wajib dipilih';
                              }
                              return null;
                            },
                            items: const [
                              DropdownMenuItem(
                                value: 'Mekatronika',
                                child: Text('Mekatronika'),
                              ),
                              DropdownMenuItem(
                                value: 'Rekayasa Perangkat Lunak',
                                child: Text('Rekayasa Perangkat Lunak'),
                              ),
                              DropdownMenuItem(
                                value: 'Teknik Komputer dan Jaringan',
                                child: Text('Teknik Komputer dan Jaringan'),
                              ),
                              DropdownMenuItem(
                                value: 'Elektronika Industri',
                                child: Text('Elektronika Industri'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _jurusanDipilih = value;
                                _c['jurusan']!.text = value ?? '';
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      const _Heading('Kontak & Alamat'),

                      _SectionCard(
                        children: [
                          _f(
                            'hp',
                            'Nomor HP',
                            'Contoh: 08238237257',
                            required: !_sudahAdaBiodata, // <-- UBAH
                            keyboard: TextInputType.phone,
                            validator: _hp,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(15),
                            ],
                          ),
                          _gap(),
                          _f(
                            'alamat',
                            'Alamat Lengkap',
                            'Contoh: Jl Melati gang V',
                            required: !_sudahAdaBiodata, // <-- UBAH
                            cap: TextCapitalization.words,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      const _Heading('Status Setelah Lulus'),

                      DropdownButtonFormField<String>(
                        key: _k['status'],
                        initialValue: _statusDipilih,
                        decoration: InputDecoration(
                          hintText: 'Pilih Status',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        // validator "Status wajib dipilih" dihapus
                        items: const [
                          DropdownMenuItem(
                            value: 'Bekerja',
                            child: Text('Bekerja'),
                          ),
                          DropdownMenuItem(
                            value: 'Kuliah',
                            child: Text('Kuliah'),
                          ),
                          DropdownMenuItem(
                            value: 'Wirausaha',
                            child: Text('Wirausaha'),
                          ),
                          DropdownMenuItem(
                            value: 'Lainnya',
                            child: Text('Lainnya'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _statusDipilih = value;
                            _c['status']!.text = value ?? '';
                          });
                        },
                      ),

                      const SizedBox(height: 24),

                      if (_statusDipilih == 'Kuliah') ...[
                        const _Heading('Data Pendidikan'),

                        _SectionCard(
                          children: [
                            // jenjang pendidikan jadi dropdown 
                            const Text(
                              'Jenjang Pendidikan',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF2F5A8A),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              key: _k['pendidikan'],
                              initialValue: _jenjangDipilih,
                              isExpanded: true,
                              autovalidateMode: _autovalidate,
                              decoration: InputDecoration(
                                hintText: 'Pilih Jenjang Pendidikan',
                                hintStyle: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFB4BAC5),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              validator: (value) => value == null
                                  ? 'Jenjang pendidikan wajib dipilih'
                                  : null,
                              items: const [
                                DropdownMenuItem(
                                  value: 'D1',
                                  child: Text('D1'),
                                ),
                                DropdownMenuItem(
                                  value: 'D2',
                                  child: Text('D2'),
                                ),
                                DropdownMenuItem(
                                  value: 'D3',
                                  child: Text('D3'),
                                ),
                                DropdownMenuItem(
                                  value: 'S1',
                                  child: Text('S1'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _jenjangDipilih = value;
                                  _c['pendidikan']!.text = value ?? '';
                                });
                              },
                            ),
                            _gap(),
                            _f(
                              'universitas',
                              'Nama Universitas',
                              'Contoh: Universitas Negeri Malang',
                              cap: TextCapitalization.words,
                            ),
                            _gap(),
                            _f(
                              'prodi',
                              'Program Studi',
                              'Contoh: Teknik Informatika',
                              cap: TextCapitalization.words,
                            ),
                            _gap(),
                            _f(
                              'masuk',
                              'Tahun Masuk',
                              '2023',
                              keyboard: TextInputType.number,
                              validator: (v) => _year(v, 'Tahun Masuk'),
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                            ),
                            _gap(),

                            // status pendidikan jadi dropdown
                            const Text(
                              'Status Pendidikan',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF2F5A8A),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              key: _k['statusPendidikan'],
                              initialValue: _statusPendidikanDipilih,
                              decoration: InputDecoration(
                                hintText: 'Pilih Status Pendidikan',
                                hintStyle: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFB4BAC5),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Aktif',
                                  child: Text('Aktif'),
                                ),
                                DropdownMenuItem(
                                  value: 'Cuti',
                                  child: Text('Cuti'),
                                ),
                                DropdownMenuItem(
                                  value: 'Sudah Lulus',
                                  child: Text('Sudah Lulus'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _statusPendidikanDipilih = value;
                                  _c['statusPendidikan']!.text = value ?? '';
                                });
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                      ],

                      if (_statusDipilih == 'Bekerja' ||
                          _statusDipilih == 'Wirausaha') ...[
                        const _Heading('Data Pekerjaan'),

                        _SectionCard(
                          children: [
                            // field "Status saat ini" dihapus 
                            _f(
                              'perusahaan',
                              'Nama Perusahaan',
                              'Contoh: PT Malang',
                              required: false,
                              cap: TextCapitalization.words,
                            ),
                            _gap(),
                            _f(
                              'posisi',
                              'Posisi/Jabatan',
                              'Contoh: Web Developer',
                              required: false,
                              cap: TextCapitalization.words,
                            ),
                            _gap(),
                            _f(
                              'bidang',
                              'Bidang Pekerjaan',
                              'Contoh: IT',
                              required: false,
                            ),
                            _gap(),
                            _f(
                              'lokasi',
                              'Lokasi Perusahaan',
                              'Contoh: Malang',
                              required: false,
                              cap: TextCapitalization.words,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                      ],

                      if (_statusDipilih == 'Lainnya') ...[
                        const _Heading('Keterangan'),

                        _SectionCard(
                          children: [
                            _f(
                              'statusKerja',
                              'Keterangan Status',
                              'Contoh: Sedang mencari pekerjaan',
                              required: false,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                      ],

                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isComplete
                                ? const Color(0xFF244B73)
                                : const Color(0xFF8DA0BD),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Selesai',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 14),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF244B73),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final List<Widget> children;

  const _SectionCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDDE2EA),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final GlobalKey<FormFieldState<String>> fieldKey;
  final AutovalidateMode autovalidate;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? inputFormatters;

  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
    required this.fieldKey,
    required this.autovalidate,
    required this.validator,
    required this.keyboardType,
    required this.capitalization,
    required this.inputFormatters,
  });

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: color,
          width: 1,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF2F5A8A),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: fieldKey,
          controller: controller,
          validator: validator,
          autovalidateMode: autovalidate,
          keyboardType: keyboardType,
          textCapitalization: capitalization,
          inputFormatters: inputFormatters,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 10,
              color: Color(0xFFB4BAC5),
            ),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: _border(const Color(0xFFE4E8EF)),
            enabledBorder: _border(const Color(0xFFE4E8EF)),
            focusedBorder: _border(const Color(0xFF244B73)),
            errorBorder: _border(const Color(0xFFD9534F)),
            focusedErrorBorder: _border(const Color(0xFFD9534F)),
            errorStyle: const TextStyle(fontSize: 10),
          ),
        ),
      ],
    );
  }
}