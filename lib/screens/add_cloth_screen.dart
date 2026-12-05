import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/cloth.dart';
import '../models/cloth_colors.dart';
import '../models/cloth_sizes.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class _Extra {
  final String color;
  final Uint8List bytes;
  final String mime;
  _Extra(this.color, this.bytes, this.mime);
}

class AddClothScreen extends StatefulWidget {
  const AddClothScreen({super.key});

  @override
  State<AddClothScreen> createState() => _AddClothScreenState();
}

class _AddClothScreenState extends State<AddClothScreen> {
  static const gold = Color(0xFFB8975A);
  static const maxExtras = 3;

  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _ai = AiService();
  final _service = FirestoreService();

  Uint8List? _imageBytes;
  String _mimeType = 'image/jpeg';
  String _mainColor = 'Noir';
  final List<_Extra> _extras = [];
  final Set<String> _selectedSizes = {};
  bool _shoeMode = false; // false : XXXS-XXXL, true : 24-47
  bool _noSizes = false; // sacs et accessoires
  bool _detecting = false;

  List<String> get _sizeOptions => _shoeMode ? shoeSizes : letterSizes;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _dataUri(String mime, Uint8List bytes) =>
      'data:$mime;base64,${base64Encode(bytes)}';

  Future<({Uint8List bytes, String mime})?> _pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 500, // limite Firestore : 1 Mo par document
      imageQuality: 70,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return (bytes: bytes, mime: file.mimeType ?? 'image/jpeg');
  }

  Future<void> _pickImage() async {
    final picked = await _pick();
    if (picked == null) return;
    setState(() {
      _imageBytes = picked.bytes;
      _mimeType = picked.mime;
      _detecting = true;
      _selectedSizes.clear();
      _categoryController.text = 'Analyse en cours...';
    });
    final category = await _ai.detectCategory(picked.bytes, picked.mime);
    if (!mounted) return;
    setState(() {
      _categoryController.text = category;
      _shoeMode = shoeCategories.contains(category);
      _noSizes = !hasSizes(category);
      _selectedSizes.clear();
      _detecting = false;
    });
    if (category == 'Autre' && _ai.lastError != null) {
      _showMessage('IA : ${_ai.lastError}');
    }
  }

  Future<void> _addColor() async {
    if (_imageBytes == null) {
      _showMessage('Choisissez d\'abord l\'image principale');
      return;
    }
    if (_extras.length >= maxExtras) {
      _showMessage('Maximum $maxExtras couleurs supplémentaires');
      return;
    }
    final used = {_mainColor, ..._extras.map((e) => e.color)};
    final color = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Choisir la couleur'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _colorSwatches(
              null,
              (c) => Navigator.pop(dialogContext, c),
              exclude: used,
            ),
          ),
        ],
      ),
    );
    if (color == null) return;
    final picked = await _pick();
    if (picked == null || !mounted) return;
    setState(() => _extras.add(_Extra(color, picked.bytes, picked.mime)));
  }

  Future<void> _save() async {
    if (_imageBytes == null ||
        _titleController.text.trim().isEmpty ||
        _brandController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty) {
      _showMessage('Veuillez remplir tous les champs');
      return;
    }
    if (!_noSizes && _selectedSizes.isEmpty) {
      _showMessage('Choisissez au moins une taille');
      return;
    }

    final price = double.tryParse(_priceController.text);
    if (price == null) {
      _showMessage('Prix invalide');
      return;
    }

    final orderedSizes = _noSizes
        ? <String>[]
        : _sizeOptions.where(_selectedSizes.contains).toList();

    final cloth = Cloth(
      id: '',
      title: _titleController.text.trim(),
      category: _categoryController.text,
      size: sizeLabel(orderedSizes),
      sizes: orderedSizes,
      brand: _brandController.text.trim(),
      price: price,
      imageUrl: _dataUri(_mimeType, _imageBytes!),
      color: _mainColor,
      variants: _extras
          .map((e) => ClothVariant(
                color: e.color,
                imageUrl: _dataUri(e.mime, e.bytes),
              ))
          .toList(),
    );

    try {
      await _service.addCloth(cloth);
      if (!mounted) return;
      _showMessage('Vêtement ajouté');
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur ajout vêtement : $e');
      if (mounted) {
        _showMessage('Erreur lors de l\'ajout (images trop lourdes ?)');
      }
    }
  }

  Widget _colorSwatches(
    String? selected,
    ValueChanged<String> onSelect, {
    Set<String> exclude = const {},
  }) {
    final names = clothColors.keys.where((n) => !exclude.contains(n));
    return Wrap(
      spacing: 14,
      runSpacing: 12,
      children: [
        for (final name in names)
          GestureDetector(
            onTap: () => onSelect(name),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: name == selected ? gold : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: colorFromName(name),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(name, style: const TextStyle(fontSize: 10)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sizeTypeToggle() {
    Widget option(String label, bool shoes) {
      final active = _shoeMode == shoes;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: active,
          selectedColor: Colors.black,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: Colors.black26),
          ),
          labelStyle: TextStyle(color: active ? Colors.white : Colors.black),
          onSelected: (_) => setState(() {
            _shoeMode = shoes;
            _selectedSizes.clear();
          }),
        ),
      );
    }

    return Wrap(
      children: [
        option('Vêtement (XXXS – XXXL)', false),
        option('Chaussures (24 – 47)', true),
      ],
    );
  }

  Widget _sizeSection() {
    if (_imageBytes == null || _detecting) {
      return const Text(
        'Choisissez d\'abord une image.',
        style: TextStyle(fontSize: 12, color: Colors.black45),
      );
    }
    if (_noSizes) {
      return Row(
        children: [
          const Expanded(
            child: Text(
              'Pas de taille pour cette catégorie (taille unique).',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _noSizes = false),
            child: const Text('Ajouter des tailles'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sizeTypeToggle(),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in _sizeOptions)
              FilterChip(
                label: Text(s),
                selected: _selectedSizes.contains(s),
                selectedColor: gold,
                checkmarkColor: Colors.black,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  side: BorderSide(color: Colors.black26),
                ),
                labelStyle: TextStyle(
                  color: _selectedSizes.contains(s)
                      ? Colors.black
                      : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                onSelected: (on) => setState(() {
                  if (on) {
                    _selectedSizes.add(s);
                  } else {
                    _selectedSizes.remove(s);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOUVEAU VÊTEMENT'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  if (_imageBytes != null)
                    SizedBox(height: 200, child: Image.memory(_imageBytes!)),
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text('Choisir une image'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Couleur de cette image',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 8),
            _colorSwatches(_mainColor, (c) => setState(() => _mainColor = c)),
            const SizedBox(height: 8),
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
              controller: _brandController,
              decoration: const InputDecoration(labelText: 'Marque'),
            ),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Prix'),
            ),
            const SizedBox(height: 20),
            const Text('Tailles disponibles',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 8),
            _sizeSection(),
            const SizedBox(height: 20),
            const Text('Autres couleurs',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < _extras.length; i++)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        children: [
                          SizedBox(
                            width: 70,
                            height: 80,
                            child: Image.memory(_extras[i].bytes,
                                fit: BoxFit.cover),
                          ),
                          Text(_extras[i].color,
                              style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      Positioned(
                        right: -8,
                        top: -8,
                        child: GestureDetector(
                          onTap: () => setState(() => _extras.removeAt(i)),
                          child: const CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.red,
                            child: Icon(Icons.close,
                                size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addColor,
              icon: const Icon(Icons.palette_outlined),
              label: const Text('Ajouter une couleur'),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _detecting ? null : _save,
                child: const Text('Valider'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}