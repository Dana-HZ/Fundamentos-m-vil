
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:journie/features/home/models/journal_entry.dart';
import 'package:journie/core/storage/local_storage_services.dart';

class EntryFormScreen extends StatefulWidget {
  final JournalEntry? entry;

  const EntryFormScreen({super.key, this.entry});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  late DateTime _date;
  String _mood = 'Feliz';

  String? _photoPath;
  bool _isTakingPhoto = false;

  final ImagePicker _picker = ImagePicker();

  final LocalStorageService _storageService = LocalStorageService();

  final List<Map<String, dynamic>> _moods = const [
    {'name': 'Feliz', 'icon': Icons.sentiment_very_satisfied},
    {'name': 'Tranquilo', 'icon': Icons.sentiment_satisfied},
    {'name': 'Motivado', 'icon': Icons.wb_sunny_outlined},
    {'name': 'Triste', 'icon': Icons.sentiment_dissatisfied},
    {'name': 'Ansioso', 'icon': Icons.sentiment_neutral},
    {'name': 'Enojado', 'icon': Icons.sentiment_very_dissatisfied},
    {'name': 'Cansado', 'icon': Icons.bedtime_outlined},
    {'name': 'Sorprendido', 'icon': Icons.sentiment_satisfied_alt},
    {'name': 'Agradecido', 'icon': Icons.favorite_border},
  ];

  @override
  void initState() {
    super.initState();

    final entry = widget.entry;

    _titleController = TextEditingController(
      text: entry?.title ?? '',
    );

    _contentController = TextEditingController(
      text: entry?.content ?? '',
    );

    _date = entry?.date ?? DateTime.now();
    _mood = entry?.mood ?? 'Feliz';

    // Recuperamos la fotografía si estamos editando.
    // El marcador antiguo "placeholder" ya no se utiliza.
    _photoPath = entry?.photoPath == 'placeholder'
        ? null
        : entry?.photoPath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    if (_isTakingPhoto) return;

    try {
      setState(() => _isTakingPhoto = true);

      // Abrimos la cámara del celular.
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) {
        if (mounted) {
          setState(() => _isTakingPhoto = false);
        }
        return;
      }

      // Obtenemos la carpeta permanente de la aplicación.
      final directory = await getApplicationDocumentsDirectory();

      // Creamos una carpeta para las fotografías de Journie.
      final photosDirectory = Directory(
        '${directory.path}/journie_photos',
      );

      if (!await photosDirectory.exists()) {
        await photosDirectory.create(recursive: true);
      }

      // Creamos un nombre único para la fotografía.
      final extension = image.path.contains('.')
          ? image.path.split('.').last
          : 'jpg';

      final fileName =
          'photo_${DateTime.now().microsecondsSinceEpoch}.$extension';

      final savedImage = await File(image.path).copy(
        '${photosDirectory.path}/$fileName',
      );

      if (!mounted) return;

      // Guardamos la ubicación de la fotografía.
      setState(() {
        _photoPath = savedImage.path;
        _isTakingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fotografía agregada correctamente'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isTakingPhoto = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo tomar la fotografía: $e'),
        ),
      );
    }
  }

  void _removePhoto() {
    setState(() {
      _photoPath = null;
    });
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _save() async {
    final existing = widget.entry;

    // Si estamos editando, conservamos el usuario original.
    // Si es una entrada nueva, obtenemos el usuario de la sesión.
    final userId = existing?.userId ??
        await _storageService.getCurrentUserId();

    if (userId == null || userId.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No hay una sesión activa. Inicia sesión nuevamente.',
          ),
        ),
      );

      return;
    }

    final entry = JournalEntry(
      id: existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      userId: userId,
      title: _titleController.text.trim().isEmpty
          ? 'Nueva entrada'
          : _titleController.text.trim(),
      date: _date,
      mood: _mood,
      content: _contentController.text.trim(),
      photoPath: _photoPath,
    );

    if (!mounted) return;

    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoPath != null &&
        File(_photoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          widget.entry == null
              ? 'Nueva entrada'
              : 'Editar entrada',
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Guardar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escribe sobre lo que estás viviendo hoy.',
              style: TextStyle(color: Color(0xFF8994AA)),
            ),

            const SizedBox(height: 22),

            const _FieldLabel('Título'),

            TextField(
              controller: _titleController,
              maxLength: 80,
              decoration: const InputDecoration(
                hintText: '¿Qué quieres recordar hoy?',
              ),
            ),

            const SizedBox(height: 12),

            const _FieldLabel('Fecha'),

            OutlinedButton(
              onPressed: _chooseDate,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                alignment: Alignment.centerLeft,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_date.day.toString().padLeft(2, '0')}/'
                    '${_date.month.toString().padLeft(2, '0')}/'
                    '${_date.year}',
                  ),
                  const Spacer(),
                  const Icon(Icons.keyboard_arrow_down),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const _FieldLabel('Estado de ánimo'),

            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: _moods.map((mood) {
                final selected = _mood == mood['name'];

                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _mood = mood['name'] as String;
                    });
                  },
                  avatar: Icon(
                    mood['icon'] as IconData,
                    size: 19,
                    color: selected
                        ? Colors.white
                        : const Color(0xFF8BA9EF),
                  ),
                  label: Text(mood['name'] as String),
                  selectedColor: const Color(0xFF8BA9EF),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : const Color(0xFF56627A),
                    fontSize: 12,
                  ),
                  backgroundColor: const Color(0xFFF2F4FB),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF7563B5)
                        : const Color(0xFFDCD5F0),
                    width: selected ? 1.5 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),

            const _FieldLabel('Contenido'),

            TextField(
              controller: _contentController,
              minLines: 3,
              maxLines: 5,
              maxLength: 5000,
              decoration: const InputDecoration(
                hintText: '¿Qué pasó? ¿Cómo te sentiste?',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 8),

            const _FieldLabel('Agregar fotografía (opcional)'),

            // Vista previa de la fotografía.
            if (hasPhoto) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(_photoPath!),
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: const Color(0xFFE9EEFB),
                      child: const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 45,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: _removePhoto,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Quitar fotografía'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB66F79),
                ),
              ),
            ] else ...[
              // Botón para abrir la cámara.
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _isTakingPhoto ? null : _takePhoto,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFDDE3F1),
                    ),
                    borderRadius: BorderRadius.circular(16),
                    color: const Color(0xFFF9FAFE),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 38,
                        color: const Color(0xFF8BA9EF),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        _isTakingPhoto
                            ? 'Abriendo cámara...'
                            : 'Tomar una fotografía',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Toca aquí para abrir la cámara de tu celular.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8994AA),
                        ),
                      ),

                      if (_isTakingPhoto) ...[
                        const SizedBox(height: 12),
                        const CircularProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF657087),
          fontSize: 13,
        ),
      ),
    );
  }
}


/*import 'package:flutter/material.dart';
import 'package:journie/features/home/models/journal_entry.dart';
import 'package:journie/core/storage/local_storage_services.dart';

class EntryFormScreen extends StatefulWidget {
  final JournalEntry? entry;

  const EntryFormScreen({super.key, this.entry});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  late DateTime _date;
  String _mood = 'Feliz';
  bool _hasPhoto = false;

  final LocalStorageService _storageService = LocalStorageService();

  final List<Map<String, dynamic>> _moods = const [
    {'name': 'Feliz', 'icon': Icons.sentiment_very_satisfied},
    {'name': 'Tranquilo', 'icon': Icons.sentiment_satisfied},
    {'name': 'Motivado', 'icon': Icons.wb_sunny_outlined},
    {'name': 'Triste', 'icon': Icons.sentiment_dissatisfied},
    {'name': 'Ansioso', 'icon': Icons.sentiment_neutral},
    {'name': 'Enojado', 'icon': Icons.sentiment_very_dissatisfied},
    {'name': 'Cansado', 'icon': Icons.bedtime_outlined},
    {'name': 'Sorprendido', 'icon': Icons.sentiment_satisfied_alt},
    {'name': 'Agradecido', 'icon': Icons.favorite_border},
  ];

  @override
  void initState() {
    super.initState();

    final entry = widget.entry;

    _titleController = TextEditingController(
      text: entry?.title ?? '',
    );

    _contentController = TextEditingController(
      text: entry?.content ?? '',
    );

    _date = entry?.date ?? DateTime.now();
    _mood = entry?.mood ?? 'Feliz';
    _hasPhoto = entry?.photoPath != null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _save() async {
    final existing = widget.entry;

    // Si estamos editando, conservamos el usuario original.
    // Si es una entrada nueva, obtenemos el usuario de la sesión.
    final userId = existing?.userId ??
        await _storageService.getCurrentUserId();

    if (userId == null || userId.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No hay una sesión activa. Inicia sesión nuevamente.',
          ),
        ),
      );

      return;
    }

    final entry = JournalEntry(
      id: existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      userId: userId,
      title: _titleController.text.trim().isEmpty
          ? 'Nueva entrada'
          : _titleController.text.trim(),
      date: _date,
      mood: _mood,
      content: _contentController.text.trim(),
      photoPath: _hasPhoto
          ? (existing?.photoPath ?? 'placeholder')
          : null,
    );

    if (!mounted) return;

    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          widget.entry == null
              ? 'Nueva entrada'
              : 'Editar entrada',
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Guardar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escribe sobre lo que estás viviendo hoy.',
              style: TextStyle(color: Color(0xFF8994AA)),
            ),

            const SizedBox(height: 22),

            const _FieldLabel('Título'),

            TextField(
              controller: _titleController,
              maxLength: 80,
              decoration: const InputDecoration(
                hintText: '¿Qué quieres recordar hoy?',
              ),
            ),

            const SizedBox(height: 12),

            const _FieldLabel('Fecha'),

            OutlinedButton(
              onPressed: _chooseDate,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                alignment: Alignment.centerLeft,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_date.day.toString().padLeft(2, '0')}/'
                    '${_date.month.toString().padLeft(2, '0')}/'
                    '${_date.year}',
                  ),
                  const Spacer(),
                  const Icon(Icons.keyboard_arrow_down),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const _FieldLabel('Estado de ánimo'),

            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: _moods.map((mood) {
                final selected = _mood == mood['name'];

                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _mood = mood['name'] as String;
                    });
                  },
                  avatar: Icon(
                    mood['icon'] as IconData,
                    size: 19,
                    color: selected
                        ? Colors.white
                        : const Color(0xFF8BA9EF),
                  ),
                  label: Text(mood['name'] as String),
                  selectedColor: const Color(0xFF8BA9EF),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : const Color(0xFF56627A),
                    fontSize: 12,
                  ),
                  backgroundColor: const Color(0xFFF2F4FB),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF7563B5)
                        : const Color(0xFFDCD5F0),
                    width: selected ? 1.5 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),

            const _FieldLabel('Contenido'),

            TextField(
              controller: _contentController,
              minLines: 3,
              maxLines: 5,
              maxLength: 5000,
              decoration: const InputDecoration(
                hintText: '¿Qué pasó? ¿Cómo te sentiste?',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 8),

            const _FieldLabel('Agregar fotografía (opcional)'),

            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  _hasPhoto = !_hasPhoto;
                });
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFDDE3F1),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  color: const Color(0xFFF9FAFE),
                ),
                child: Column(
                  children: [
                    Icon(
                      _hasPhoto
                          ? Icons.check_circle_outline
                          : Icons.add_photo_alternate_outlined,
                      size: 34,
                      color: const Color(0xFF8BA9EF),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _hasPhoto
                          ? 'Imagen seleccionada (marcador visual)'
                          : 'Toca para agregar una imagen',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'La cámara y la galería se implementarán después.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8994AA),
                      ),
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
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF657087),
          fontSize: 13,
        ),
      ),
    );
  }
}
*/