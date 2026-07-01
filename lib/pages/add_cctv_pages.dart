import 'package:flutter/material.dart';

class AddCCTVPage extends StatefulWidget {
  const AddCCTVPage({super.key});

  @override
  State<AddCCTVPage> createState() => _AddCCTVPageState();
}

class _AddCCTVPageState extends State<AddCCTVPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _ipController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ambil tema untuk akses warna
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah CCTV Baru"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Informasi Perangkat", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              _buildTextFormField(
                label: "Nama CCTV", 
                hint: "Contoh: CCTV Gedung Elektro A", 
                controller: _nameController,
                validator: (value) => value!.isEmpty ? 'Nama CCTV tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              
              _buildTextFormField(
                label: "Lokasi Pasang", 
                hint: "Contoh: Lt 1, R.201", 
                controller: _locationController,
                validator: (value) => value!.isEmpty ? 'Lokasi wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              
              _buildTextFormField(
                label: "IP Address (RTSP)", 
                hint: "Contoh: 192.168.1.x", 
                controller: _ipController,
                isNumber: true,
                validator: (value) => value!.isEmpty ? 'IP Address wajib diisi' : null,
              ),
              const SizedBox(height: 30),

              // TOMBOL SIMPAN (Updated: Warna Hijau)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _saveData();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Mohon lengkapi semua data!"), backgroundColor: Colors.red),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    // UBAH DISINI: Ganti primary (oranye) jadi secondary (hijau)
                    backgroundColor: colorScheme.secondary, 
                    foregroundColor: Colors.black, // Teks hitam agar kontras dengan hijau neon
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text("Simpan Perangkat", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _saveData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data Berhasil Disimpan!"), backgroundColor: Colors.green),
    );
    Navigator.pop(context);
  }

  Widget _buildTextFormField({
    required String label, 
    required String hint, 
    required TextEditingController controller, 
    bool isNumber = false,
    String? Function(String?)? validator,
  }) {
    // Akses tema di dalam helper juga
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: Colors.white),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade700),
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            // UBAH DISINI: Fokus Outline jadi Hijau (Secondary)
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.secondary), 
            ),
          ),
        ),
      ],
    );
  }
}