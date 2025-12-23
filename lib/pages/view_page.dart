import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../models/biodata_model.dart';

class ViewPage extends StatefulWidget {
  const ViewPage({super.key});

  @override
  State<ViewPage> createState() => _ViewPageState();
}

class _ViewPageState extends State<ViewPage> {
  Biodata? biodata;
  File? _fotoFile;
  
  @override
  void initState() {
    super.initState();
    _loadBiodata();
  }
  
  // Load data dari SharedPreferences
  Future<void> _loadBiodata() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (prefs.containsKey('nama')) {
      setState(() {
        biodata = Biodata.fromMap({
          'nama': prefs.getString('nama') ?? '',
          'nim': prefs.getString('nim') ?? '',
          'prodi': prefs.getString('prodi') ?? '',
          'universitas': prefs.getString('universitas') ?? '',
          'semester': prefs.getString('semester') ?? '',
          'alamat': prefs.getString('alamat') ?? '',
          'email': prefs.getString('email') ?? '',
          'noHp': prefs.getString('noHp') ?? '',
          'hobi': prefs.getString('hobi') ?? '',
          'motto': prefs.getString('motto') ?? '',
          'fotoPath': prefs.getString('fotoPath') ?? '',
        });
        
        // Load foto jika ada
        String? fotoPath = prefs.getString('fotoPath');
        if (fotoPath != null && fotoPath.isNotEmpty) {
          _fotoFile = File(fotoPath);
        }
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (biodata == null || biodata!.nama == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Biodata Saya'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person, size: 80, color: Colors.grey),
              SizedBox(height: 20),
              Text(
                'Belum ada data biodata',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              SizedBox(height: 10),
              Text(
                'Silakan input data terlebih dahulu',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biodata Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBiodata,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // === FOTO PROFIL ===
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue, width: 3),
                color: Colors.grey[200],
              ),
              child: _fotoFile != null && _fotoFile!.existsSync()
                  ? ClipOval(
                      child: Image.file(
                        _fotoFile!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(
                      Icons.person,
                      size: 80,
                      color: Colors.grey,
                    ),
            ),
            
            const SizedBox(height: 20),
            
            // === NAMA ===
            Text(
              biodata!.nama!,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            Text(
              'NIM: ${biodata!.nim}',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // === INFORMASI ===
            _buildInfoCard(
              icon: Icons.school,
              title: 'Pendidikan',
              content: '${biodata!.prodi}\n${biodata!.universitas}\n${biodata!.semester}',
            ),
            
            const SizedBox(height: 15),
            
            _buildInfoCard(
              icon: Icons.location_on,
              title: 'Alamat',
              content: biodata!.alamat ?? '-',
            ),
            
            const SizedBox(height: 15),
            
            _buildInfoCard(
              icon: Icons.contact_mail,
              title: 'Kontak',
              content: '${biodata!.email}\n${biodata!.noHp}',
            ),
            
            const SizedBox(height: 15),
            
            // === HOBI ===
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(77),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite, color: Colors.red),
                      const SizedBox(width: 10),
                      const Text(
                        'Hobi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  
                  biodata!.hobi.isNotEmpty
                      ? Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: biodata!.hobi.map((hobi) {
                            return Chip(
                              backgroundColor: Colors.blue[50],
                              label: Text(hobi),
                            );
                          }).toList(),
                        )
                      : const Text(
                          'Belum ada hobi',
                          style: TextStyle(color: Colors.grey),
                        ),
                ],
              ),
            ),
            
            const SizedBox(height: 15),
            
            // === MOTTO ===
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Column(
                children: [
                  const Icon(Icons.lightbulb, color: Colors.orange, size: 30),
                  const SizedBox(height: 10),
                  const Text(
                    'MOTTO HIDUP',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '"${biodata!.motto ?? 'Belum ada motto'}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // === INFO ===
            Card(
              color: Colors.grey[100],
              child: const Padding(
                padding: EdgeInsets.all(15),
                child: Column(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(height: 10),
                    Text(
                      'Untuk mengubah data, silakan ke halaman Input Data',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // Widget untuk kartu informasi
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(77),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}