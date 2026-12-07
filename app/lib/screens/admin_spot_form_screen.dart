import 'package:flutter/material.dart';

import '../models/admin.dart';
import '../models/spot.dart';
import '../spot_form.dart';
import '../theme.dart';
import '../water.dart';
import '../widgets/location_picker.dart';

/// 명소 추가·수정 폼. 선택 칸은 서버의 선택지(/meta)에서만 고르게 해서, 서버 검사(422)에 걸릴 일을 줄입니다.
/// 저장은 [onSave](AdminController.save)가 하고, 여기서는 입력과 오류 표시만 합니다.
class AdminSpotFormScreen extends StatefulWidget {
  const AdminSpotFormScreen({super.key, required this.original, required this.meta, required this.onSave});

  final Spot? original; // null 이면 새로 추가
  final Meta meta;
  final Future<String?> Function(Spot? original, SpotForm form) onSave;

  static Future<void> open(BuildContext context,
          {required Spot? original, required Meta meta, required Future<String?> Function(Spot?, SpotForm) onSave}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminSpotFormScreen(original: original, meta: meta, onSave: onSave)));

  @override
  State<AdminSpotFormScreen> createState() => _AdminSpotFormScreenState();
}

class _AdminSpotFormScreenState extends State<AdminSpotFormScreen> {
  late final SpotForm _form = widget.original == null ? SpotForm() : SpotForm.fromSpot(widget.original!);
  bool _busy = false;
  String? _message;
  // 위도·경도 칸은 지도에서 고르면 글자가 바뀌어야 해서 컨트롤러로 잡습니다.
  late final _latText = TextEditingController(text: _form.lat);
  late final _lngText = TextEditingController(text: _form.lng);

  @override
  void dispose() {
    _latText.dispose();
    _lngText.dispose();
    super.dispose();
  }

  void _pick(double lat, double lng) {
    setState(() => _form.pick(lat, lng));
    _latText.text = _form.lat;
    _lngText.text = _form.lng;
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final problem = await widget.onSave(widget.original, _form);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _message = problem;
    });
  }

  Widget _text(String label, String initial, ValueChanged<String> onChanged, {int maxLength = 120, int maxLines = 1, String? hint, TextInputType? keyboard, TextEditingController? controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        initialValue: controller == null ? initial : null,
        maxLength: maxLength,
        maxLines: maxLines,
        keyboardType: keyboard,
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label, hintText: hint, counterText: '', border: const OutlineInputBorder()),
      ),
    );
  }

  Widget _choose(String label, String value, List<String> options, ValueChanged<String> onChanged, {Map<String, String> names = const {}, String? emptyLabel}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: [
          DropdownMenuItem(value: '', child: Text(emptyLabel ?? '고르기')),
          for (final o in options) DropdownMenuItem(value: o, child: Text(names[o] ?? o)),
        ],
        onChanged: (v) => setState(() => onChanged(v ?? '')),
      ),
    );
  }

  Widget _tags(String label, List<String> selected, List<String> options, ValueChanged<List<String>> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final o in options)
                ChoiceChip(label: Text(o), selected: selected.contains(o), onSelected: (_) => setState(() => onChanged(toggled(selected, o)))),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = _form;
    final m = widget.meta;
    final original = widget.original;
    return Scaffold(
      appBar: AppBar(title: Text(original == null ? '새 명소 추가' : '${original.id}번 고치기')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _text('이름 *', f.title, (v) => f.title = v, maxLength: 60),
            _choose('분류 *', f.category, m.categories, (v) => f.category = v),
            _choose('제주시 · 서귀포시 *', f.area, m.areas, (v) => f.area = v),
            _choose('서쪽 · 동쪽 *', f.side, m.sides, (v) => f.side = v),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                initialValue: f.level,
                decoration: const InputDecoration(labelText: '초보 적합(난이도)', border: OutlineInputBorder()),
                items: [for (final l in m.levels) DropdownMenuItem(value: l, child: Text(levelLabel[l] ?? l))],
                onChanged: (v) => setState(() => f.level = v ?? 'beginner'),
              ),
            ),
            _text('주소', f.address, (v) => f.address = v),
            Row(
              children: [
                Expanded(child: _text('위도', f.lat, (v) => setState(() => f.lat = v), controller: _latText, hint: '예) 33.39', keyboard: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 8),
                Expanded(child: _text('경도', f.lng, (v) => setState(() => f.lng = v), controller: _lngText, hint: '예) 126.24', keyboard: const TextInputType.numberWithOptions(decimal: true))),
              ],
            ),
            LocationPicker(point: f.point, onPick: _pick),
            _text('한 줄 소개', f.oneLiner, (v) => f.oneLiner = v),
            _text('설명', f.overview, (v) => f.overview = v, maxLength: 2000, maxLines: 4),
            _choose('해수 · 담수', f.waterType, m.waterTypes, (v) => f.waterType = v, emptyLabel: '물에 들어가지 않는 곳'),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('지정 해수욕장'),
              value: f.officialBeach,
              onChanged: (v) => setState(() => f.officialBeach = v ?? false),
            ),
            _tags('테마', f.themeTags, m.themes, (v) => f.themeTags = v),
            _tags('누구랑', f.companions, m.companions, (v) => f.companions = v),
            _tags('뭐할 때', f.purposes, m.purposes, (v) => f.purposes = v),
            const Text('편의시설 (체크 = 있음, 비우면 "확인 필요")', style: TextStyle(fontWeight: FontWeight.w700)),
            Wrap(
              spacing: 6,
              children: [
                for (final (key, name) in amenityFields)
                  ChoiceChip(
                    label: Text(name),
                    selected: f.amenities.contains(key),
                    onSelected: (on) => setState(() => on ? f.amenities.add(key) : f.amenities.remove(key)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _text('편의시설 덧붙임', f.amenityNote, (v) => f.amenityNote = v, maxLength: 200, hint: '예) 샤워실은 개장 기간에만'),
            _text('사진 주소', f.imageUrl, (v) => f.imageUrl = v, maxLength: 300, hint: 'https://… 또는 /photos/파일.jpg'),
            _text('사진 출처 (저작자 · 라이선스)', f.imageCredit, (v) => f.imageCredit = v, maxLength: 200),
            _text('사진 원본 주소', f.imageSourceUrl, (v) => f.imageSourceUrl = v, maxLength: 300, hint: 'https://…'),
            if (_message != null) ...[
              Text(_message!, style: const TextStyle(color: AppColors.alert)),
              const SizedBox(height: 8),
            ],
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? '저장 중…' : original == null ? '추가하기' : '고친 내용 저장'),
            ),
          ],
        ),
      ),
    );
  }
}
