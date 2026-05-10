import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/models/place_draft.dart';
import 'package:travel_tracker/models/place_form_prefill.dart';
import 'package:travel_tracker/providers/place_list_provider.dart';
import 'package:travel_tracker/repositories/place_repository.dart';
import 'package:travel_tracker/widgets/map_location_sheet.dart';

class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.placeId, this.prefill});

  /// Если задан — режим редактирования.
  final String? placeId;

  /// Предзаполнение с экрана путеводителя СНГ.
  final PlaceFormPrefill? prefill;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();

  bool _visited = true;
  DateTime _visitedDate = DateTime.now();
  DateTime _plannedDate = DateTime.now().add(const Duration(days: 14));

  Uint8List? _pickedBytes;
  String? _pickedExt;
  String? _existingPhotoUrl;

  bool _loadingPlace = false;
  bool _saving = false;
  String? _loadError;

  bool get _isEdit => widget.placeId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadPlace());
    } else {
      final p = widget.prefill;
      if (p != null) {
        if (p.title != null) _titleCtrl.text = p.title!;
        if (p.notes != null) _notesCtrl.text = p.notes!;
        if (p.latitude != null) _latCtrl.text = p.latitude!.toStringAsFixed(6);
        if (p.longitude != null) _lngCtrl.text = p.longitude!.toStringAsFixed(6);
        _visited = !p.asPlanned;
        if (p.suggestedPlannedDate != null) _plannedDate = p.suggestedPlannedDate!;
      } else {
        _latCtrl.text = '55.755800';
        _lngCtrl.text = '37.617300';
      }
    }
  }

  Future<void> _loadPlace() async {
    setState(() {
      _loadingPlace = true;
      _loadError = null;
    });
    try {
      final repo = context.read<PlaceRepository>();
      final place = await repo.getById(widget.placeId!);
      if (!mounted) return;
      if (place == null) {
        setState(() {
          _loadError = 'Место не найдено';
          _loadingPlace = false;
        });
        return;
      }
      _titleCtrl.text = place.title;
      _notesCtrl.text = place.notes ?? '';
      _latCtrl.text = place.latitude.toStringAsFixed(6);
      _lngCtrl.text = place.longitude.toStringAsFixed(6);
      _visited = place.isVisited;
      if (place.visitedAt != null) {
        _visitedDate = place.visitedAt!.toLocal();
      }
      if (place.plannedFor != null) {
        _plannedDate = place.plannedFor!.toLocal();
      }
      _existingPhotoUrl = place.photoUrl;
      setState(() => _loadingPlace = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _loadingPlace = false;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  String? _titleValidator(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Введите название места';
    if (t.length < 2) return 'Минимум 2 символа';
    if (t.length > 80) return 'Максимум 80 символов';
    return null;
  }

  String? _notesValidator(String? v) {
    final t = (v ?? '').trim();
    if (t.length > 4000) return 'Не более 4000 символов';
    return null;
  }

  String? _latValidator(String? v) {
    final x = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
    if (x == null) return 'Укажите широту числом';
    if (x < -90 || x > 90) return 'Широта от −90 до 90';
    return null;
  }

  String? _lngValidator(String? v) {
    final x = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
    if (x == null) return 'Укажите долготу числом';
    if (x < -180 || x > 180) return 'Долгота от −180 до 180';
    return null;
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    var ext = 'jpg';
    final pathLower = file.path.toLowerCase();
    if (pathLower.endsWith('.png')) ext = 'png';
    if (pathLower.endsWith('.webp')) ext = 'webp';
    setState(() {
      _pickedBytes = bytes;
      _pickedExt = ext;
    });
  }

  Future<void> _useGps() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Включите геолокацию в настройках устройства')),
      );
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нет доступа к геолокации')),
      );
      return;
    }
    final pos = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      _latCtrl.text = pos.latitude.toStringAsFixed(6);
      _lngCtrl.text = pos.longitude.toStringAsFixed(6);
    });
  }

  Future<void> _pickOnMap() async {
    final lat = double.tryParse(_latCtrl.text.trim().replaceAll(',', '.')) ?? 55.7558;
    final lng = double.tryParse(_lngCtrl.text.trim().replaceAll(',', '.')) ?? 37.6173;
    final initial = LatLng(lat, lng);

    final picked = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.78,
        child: MapLocationSheet(initial: initial),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _latCtrl.text = picked.latitude.toStringAsFixed(6);
      _lngCtrl.text = picked.longitude.toStringAsFixed(6);
    });
  }

  Future<void> _pickDate() async {
    final initial = _visited ? _visitedDate : _plannedDate;
    final next = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (next == null) return;
    setState(() {
      if (_visited) {
        _visitedDate = next;
      } else {
        _plannedDate = next;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final repo = context.read<PlaceRepository>();
      final lat = double.parse(_latCtrl.text.trim().replaceAll(',', '.'));
      final lng = double.parse(_lngCtrl.text.trim().replaceAll(',', '.'));

      final draft = PlaceDraft(
        title: _titleCtrl.text,
        notes: _notesCtrl.text,
        isVisited: _visited,
        visitedAt: _visited ? _visitedDate : null,
        plannedFor: !_visited ? _plannedDate : null,
        latitude: lat,
        longitude: lng,
        imageBytes: _pickedBytes,
        imageExtension: _pickedExt,
      );

      if (_isEdit) {
        await repo.update(widget.placeId!, draft);
      } else {
        await repo.create(draft);
      }

      if (!mounted) return;
      await context.read<PlaceListProvider>().load();
      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка сохранения: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Редактирование' : 'Новое место')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(onPressed: () => context.pop(), child: const Text('Назад')),
              ],
            ),
          ),
        ),
      );
    }

    if (_loadingPlace) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Редактировать' : 'Новое место'),
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Stack(
          children: [
            Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                children: [
                  Text(
                    'Основное',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Город или место',
                      hintText: 'Например: Лиссабон, Алфама',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: _titleValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Описание и впечатления',
                      hintText: 'Атмосфера города, что посмотреть, где поужинать…',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 5,
                    validator: _notesValidator,
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Уже посетил(а)'),
                    subtitle: Text(_visited ? 'Дата визита' : 'Планируемая дата поездки'),
                    value: _visited,
                    onChanged: (v) => setState(() => _visited = v),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        _visited
                            ? 'Визит: ${_visitedDate.toLocal().toString().split(' ').first}'
                            : 'План: ${_plannedDate.toLocal().toString().split(' ').first}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Где на карте',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Точка на карте для отображения маршрута',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latCtrl,
                          decoration: const InputDecoration(labelText: 'Широта'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          validator: _latValidator,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _lngCtrl,
                          decoration: const InputDecoration(labelText: 'Долгота'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          validator: _lngValidator,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _useGps,
                        icon: const Icon(Icons.my_location_outlined),
                        label: const Text('Где я сейчас'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _pickOnMap,
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('На карте'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_outlined),
                        label: const Text('Фото'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Фото места',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Снимок улицы, достопримечательности или вашего маршрута',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: _pickedBytes != null
                          ? Image.memory(_pickedBytes!, fit: BoxFit.cover)
                          : (_existingPhotoUrl != null && _existingPhotoUrl!.isNotEmpty)
                              ? Image.network(
                                  _existingPhotoUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: scheme.surfaceContainerHighest,
                                    alignment: Alignment.center,
                                    child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
                                  ),
                                )
                              : Container(
                                  color: scheme.surfaceContainerHighest,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Фото не выбрано',
                                    style: TextStyle(color: scheme.onSurfaceVariant),
                                  ),
                                ),
                    ),
                  ),
                ],
              ),
            ),
            if (_saving)
              Container(
                color: Colors.black26,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(_isEdit ? 'Сохранить' : 'Добавить'),
          ),
        ),
      ),
    );
  }
}
