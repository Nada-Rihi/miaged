import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/cloth.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class AddClothScreen extends StatefulWidget {
  const AddClothScreen({super.key});

  @override
  State<AddClothScreen> createState() => _AddClothScreenState();
}

class _AddClothScreenState extends State<AddClothScreen> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _sizeController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _ai = AiService();
  final _service = FirestoreService();

  Uint8List? _imageBytes;
  String _mimeType = 'image/jpeg';
  bool _detecting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _sizeController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600, // réduit la taille (limite Firestore : 1 Mo par document)
      imageQuality: 70,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _mimeType = file.mimeType ?? 'image/jpeg';
      _detecting = true;
      _categoryController.text = 'Analyse en cours...';
    });
    final category = await _ai.detectCategory(bytes, _mimeType);
    if (!mounted) return;
    setState(() {
      _categoryController.text = category;
      _detecting = false;
    });
  }

  Future<void> _save() async {
    if (_imageBytes == null ||
        _titleController.text.trim().isEmpty ||
        _sizeController.text.trim().isEmpty ||
        _brandController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty) {
      _showMessage('Veuillez remplir tous les champs');
      return;
    }

    final price = double.tryParse(_priceController.text);
    if (price == null) {
      _showMessage('Prix invalide');
      return;
    }

    final cloth = Cloth(
      id: '',
      title: _titleController.text.trim(),
      category: _categoryController.text,
      size: _sizeController.text.trim(),
      brand: _brandController.text.trim(),
      price: price,
      imageUrl: 'data:$_mimeType;base64,${base64Encode(_imageBytes!)}',
    );

    try {
      await _service.addCloth(cloth);
      if (!mounted) return;
      _showMessage('Vêtement ajouté');
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur ajout vêtement : $e');
      if (mounted) _showMessage('Erreur lors de l\'ajout');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau vêtement'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_imageBytes != null)
              SizedBox(height: 200, child: Image.memory(_imageBytes!)),
            OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.image),
              label: const Text('Choisir une image'),
            ),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            TextField(
              controller: _categoryController,
              readOnly: true, // défini automatiquement par l'IA
              decoration: const InputDecoration(labelText: 'Catégorie'),
            ),
            TextField(
              controller: _sizeController,
              decoration: const InputDecoration(labelText: 'Taille'),
            ),
            TextField(
              controller: _brandController,
              decoration: const InputDecoration(labelText: 'Marque'),
            ),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Prix'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _detecting ? null : _save,
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}