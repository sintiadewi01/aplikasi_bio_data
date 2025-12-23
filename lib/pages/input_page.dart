import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:typed_data';
import '../utils/platform_utils.dart';  // TAMBAHKAN INI

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  
  // Text Controllers
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _prodiController = TextEditingController();
  final TextEditingController _univController = TextEditingController();
  final TextEditingController _semesterController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _hobiController = TextEditingController();
  final TextEditingController _mottoController = TextEditingController();
  
  // Variabel untuk hobi
  List<String> hobiList = [];
  String hobiInput = '';
  
  // Variabel untuk foto
  File? _selectedImage;
  String? _imagePath;
  Uint8List? _imageBytes;  // Untuk web
  String? _imageUrl;       // Untuk web
  
  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }
  
  // Load data yang sudah disimpan
  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (prefs.containsKey('nama')) {
      setState(() {
        _namaController.text = prefs.getString('nama') ?? '';
        _nimController.text = prefs.getString('nim') ?? '';
        _prodiController.text = prefs.getString('prodi') ?? '';
        _univController.text = prefs.getString('universitas') ?? '';
        _semesterController.text = prefs.getString('semester') ?? '';
        _alamatController.text = prefs.getString('alamat') ?? '';
        _emailController.text = prefs.getString('email') ?? '';
        _noHpController.text = prefs.getString('noHp') ?? '';
        _mottoController.text = prefs.getString('motto') ?? '';
        
        // Load hobi
        String hobiString = prefs.getString('hobi') ?? '';
        if (hobiString.isNotEmpty) {
          hobiList = hobiString.split('|');
        }
        
        // Load foto berdasarkan platform
        if (PlatformUtils.isWeb) {
          // Untuk web, gunakan URL atau base64
          _imageUrl = prefs.getString('fotoUrl');
        } else {
          // Untuk mobile/desktop, gunakan file path
          _imagePath = prefs.getString('fotoPath');
            if (_imagePath != null && _imagePath!.isNotEmpty) {
            try {
              _selectedImage = File(_imagePath!);
            } catch (e) {
              debugPrint('Error loading image: $e');
            }
          }
        }
      });
    }
  }
  
  // Pilih foto dari GALLERY (HP)
  Future<void> _pickImageFromGallery() async {
    try {
      if (PlatformUtils.isWeb) {
        // Untuk web
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
        );
        
        if (result != null) {
          setState(() {
            _imageBytes = result.files.first.bytes;
            _imageUrl = null;
            _selectedImage = null;
          });
        }
      } else {
        // Untuk mobile
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 80,
        );
        
        if (image != null) {
          setState(() {
            _selectedImage = File(image.path);
            _imagePath = image.path;
            _imageBytes = null;
            _imageUrl = null;
          });
        }
      }
    } catch (e) {
      _showError('Gagal memilih foto: $e');
    }
  }
  
  // Pilih foto dari CAMERA (HP)
  Future<void> _pickImageFromCamera() async {
    try {
      if (PlatformUtils.isWeb) {
        _showError('Kamera tidak tersedia di web');
        return;
      }
      
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _imagePath = image.path;
          _imageBytes = null;
          _imageUrl = null;
        });
      }
    } catch (e) {
      _showError('Gagal mengambil foto: $e');
    }
  }
  
  // Pilih foto dari FILE PICKER (Laptop/Desktop/Web)
  Future<void> _pickImageFromFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      
      if (result != null) {
        if (PlatformUtils.isWeb) {
          // Untuk web
          setState(() {
            _imageBytes = result.files.first.bytes;
            _imageUrl = null;
            _selectedImage = null;
          });
        } else {
          // Untuk desktop
          PlatformFile file = result.files.first;
          setState(() {
            _selectedImage = File(file.path!);
            _imagePath = file.path;
            _imageBytes = null;
            _imageUrl = null;
          });
        }
      }
    } catch (e) {
      _showError('Gagal memilih file: $e');
    }
  }
  
  // Input URL gambar (untuk web)
  Future<void> _inputImageUrl() async {
    final TextEditingController urlController = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Masukkan URL Gambar'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            hintText: 'https://example.com/foto.jpg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (urlController.text.isNotEmpty) {
                setState(() {
                  _imageUrl = urlController.text;
                  _imageBytes = null;
                  _selectedImage = null;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  // Tambah hobi
  void _addHobi() {
    if (hobiInput.trim().isNotEmpty) {
      setState(() {
        hobiList.add(hobiInput.trim());
        hobiInput = '';
      });
      _hobiController.clear();
    }
  }
  
  // Hapus hobi
  void _removeHobi(int index) {
    setState(() {
      hobiList.removeAt(index);
    });
  }
  
  // Simpan data
  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      try {
        final prefs = await SharedPreferences.getInstance();
        
        // Simpan semua data
        await prefs.setString('nama', _namaController.text);
        await prefs.setString('nim', _nimController.text);
        await prefs.setString('prodi', _prodiController.text);
        await prefs.setString('universitas', _univController.text);
        await prefs.setString('semester', _semesterController.text);
        await prefs.setString('alamat', _alamatController.text);
        await prefs.setString('email', _emailController.text);
        await prefs.setString('noHp', _noHpController.text);
        await prefs.setString('motto', _mottoController.text);
        
        // Simpan hobi
        await prefs.setString('hobi', hobiList.join('|'));
        
        // Simpan foto berdasarkan platform
        if (PlatformUtils.isWeb) {
          if (_imageUrl != null) {
            await prefs.setString('fotoUrl', _imageUrl!);
          } else if (_imageBytes != null) {
            // Untuk web, simpan sebagai base64 string
            String base64Image = String.fromCharCodes(_imageBytes!);
            await prefs.setString('fotoBase64', base64Image);
          }
        } else {
          if (_imagePath != null) {
            await prefs.setString('fotoPath', _imagePath!);
          }
        }
        
        // Tampilkan pesan sukses
        _showSuccess('Data berhasil disimpan!');
        
      } catch (e) {
        _showError('Gagal menyimpan: $e');
      }
    }
  }
  
  // Tampilkan dialog sukses
  void _showSuccess(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Berhasil'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  // Tampilkan dialog error
  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  // Widget untuk menampilkan gambar berdasarkan platform
  Widget _buildImageWidget() {
    if (PlatformUtils.isWeb) {
      if (_imageBytes != null) {
        return Image.memory(_imageBytes!);
      } else if (_imageUrl != null && _imageUrl!.isNotEmpty) {
        return Image.network(_imageUrl!);
      }
    } else {
      if (_selectedImage != null) {
        return Image.file(_selectedImage!);
      }
    }
    
    return const Icon(
      Icons.add_a_photo,
      size: 50,
      color: Colors.grey,
    );
  }
  
  // Widget untuk pilihan sumber foto berdasarkan platform
  List<Widget> _buildImageSourceOptions() {
    if (PlatformUtils.isWeb) {
      return [
        ListTile(
          leading: const Icon(Icons.link),
          title: const Text('Masukkan URL'),
          onTap: () {
            Navigator.pop(context);
            _inputImageUrl();
          },
        ),
        ListTile(
          leading: const Icon(Icons.upload_file),
          title: const Text('Upload File'),
          onTap: () {
            Navigator.pop(context);
            _pickImageFromFile();
          },
        ),
      ];
    } else {
      return [
        ListTile(
          leading: const Icon(Icons.photo_library),
          title: const Text('Dari Galeri'),
          onTap: () {
            Navigator.pop(context);
            _pickImageFromGallery();
          },
        ),
        ListTile(
          leading: const Icon(Icons.camera_alt),
          title: const Text('Ambil Foto'),
          onTap: () {
            Navigator.pop(context);
            _pickImageFromCamera();
          },
        ),
        ListTile(
          leading: const Icon(Icons.folder),
          title: const Text('Pilih dari File'),
          onTap: () {
            Navigator.pop(context);
            _pickImageFromFile();
          },
        ),
      ];
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Biodata'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveData,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === FOTO PROFIL ===
              Center(
                child: Column(
                  children: [
                    // Tampilkan foto
                    GestureDetector(
                      onTap: () {
                        // Tampilkan pilihan sumber foto
                        showModalBottomSheet(
                          context: context,
                          builder: (context) => SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: _buildImageSourceOptions(),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blue, width: 2),
                          color: Colors.grey[200],
                        ),
                        child: ClipOval(
                          child: _buildImageWidget(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      PlatformUtils.isWeb 
                          ? 'Tap untuk upload foto/URL' 
                          : 'Tap untuk pilih foto',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              
              // === FORM INPUT ===
              _buildTextField('Nama Lengkap', _namaController, true),
              _buildTextField('NIM', _nimController, true),
              _buildTextField('Program Studi', _prodiController, true),
              _buildTextField('Universitas', _univController, true),
              _buildTextField('Semester', _semesterController, false),
              _buildTextField('Alamat', _alamatController, false),
              _buildTextField('Email', _emailController, false),
              _buildTextField('No. HP', _noHpController, false),
              
              // === HOBI ===
              const Text(
                'Hobi:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              
              // Input hobi baru
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hobiController,
                      decoration: const InputDecoration(
                        hintText: 'Masukkan hobi',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => hobiInput = value,
                      onFieldSubmitted: (_) => _addHobi(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addHobi,
                    child: const Text('Tambah'),
                  ),
                ],
              ),
              
              const SizedBox(height: 10),
              
              // Daftar hobi
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: hobiList.asMap().entries.map((entry) {
                  int index = entry.key;
                  String hobi = entry.value;
                  
                  return Chip(
                    label: Text(hobi),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => _removeHobi(index),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 20),
              
              // === MOTTO ===
              _buildTextField('Motto Hidup', _mottoController, false,
                maxLines: 3,
                hint: 'Masukkan motto hidup Anda...',
              ),
              
              // === TOMBOL SIMPAN ===
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton.icon(
                  onPressed: _saveData,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan Biodata', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),
              ),
              
              // === INFO PLATFORM ===
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      const Icon(Icons.info, color: Colors.blue),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          PlatformUtils.isWeb
                              ? 'Mode Web: Gunakan URL atau upload file'
                              : 'Mode ${PlatformUtils.isMobile ? 'Mobile' : 'Desktop'}: Pilih dari galeri/kamera/file',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Widget untuk text field
  Widget _buildTextField(String label, TextEditingController controller, bool required,
      {int maxLines = 1, String hint = ''}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint.isNotEmpty ? hint : 'Masukkan $label',
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        maxLines: maxLines,
        validator: required
            ? (value) {
                if (value == null || value.isEmpty) {
                  return '$label wajib diisi';
                }
                return null;
              }
            : null,
      ),
    );
  }
}