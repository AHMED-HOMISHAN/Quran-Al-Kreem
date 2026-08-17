import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/storage/prefs.dart';

/// A dhikr the counter can be set to.
class TasbihPreset {
  const TasbihPreset(this.text, this.defaultTarget, {this.virtue = ''});

  final String text;
  final int defaultTarget;
  final String virtue;

  static const List<TasbihPreset> all = [
    TasbihPreset(
      'سُبْحَانَ اللَّه',
      33,
      virtue: 'كلمتان خفيفتان على اللسان، ثقيلتان في الميزان',
    ),
    TasbihPreset('الْحَمْدُ لِلَّه', 33, virtue: 'الحمد لله تملأ الميزان'),
    TasbihPreset(
      'اللَّهُ أَكْبَر',
      34,
      virtue: 'تُختم بها التسبيحات دبر الصلاة',
    ),
    TasbihPreset(
      'لَا إِلَهَ إِلَّا اللَّه',
      100,
      virtue: 'أفضل الذكر لا إله إلا الله',
    ),
    TasbihPreset(
      'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْه',
      100,
      virtue: 'ومَن لزم الاستغفار جعل الله له من كل ضيق مخرجًا',
    ),
    TasbihPreset(
      'سُبْحَانَ اللَّهِ وَبِحَمْدِه',
      100,
      virtue: 'من قالها مئة مرة حُطّت خطاياه وإن كانت مثل زبد البحر',
    ),
    TasbihPreset(
      'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّه',
      100,
      virtue: 'كنز من كنوز الجنة',
    ),
    TasbihPreset(
      'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّد',
      100,
      virtue: 'من صلى عليّ صلاة صلى الله عليه بها عشرًا',
    ),
  ];
}

/// The digital tasbih: current count, target, lifetime total.
class TasbihController extends ChangeNotifier {
  TasbihController() {
    _count = Prefs.getInt(PrefKeys.tasbihCount) ?? 0;
    _presetIndex = (Prefs.getInt(PrefKeys.tasbihPreset) ?? 0).clamp(
      0,
      TasbihPreset.all.length - 1,
    );
    _target =
        Prefs.getInt(PrefKeys.tasbihTarget) ??
        TasbihPreset.all[_presetIndex].defaultTarget;
    _lifetime = Prefs.getInt(PrefKeys.tasbihLifetime) ?? 0;
    _haptics = Prefs.getBool(PrefKeys.tasbihHaptics) ?? true;
  }

  late int _count;
  late int _target;
  late int _presetIndex;
  late int _lifetime;
  late bool _haptics;

  /// Set for one frame when the target is reached, so the UI can celebrate.
  bool _justCompleted = false;

  int get count => _count;
  int get target => _target;
  int get lifetime => _lifetime;
  bool get haptics => _haptics;
  bool get justCompleted => _justCompleted;
  TasbihPreset get preset => TasbihPreset.all[_presetIndex];
  int get presetIndex => _presetIndex;

  /// 0..1 within the current round.
  double get progress => _target == 0 ? 0 : (_count % _target) / _target;

  /// How many full rounds have been completed in this session.
  int get rounds => _target == 0 ? 0 : _count ~/ _target;

  void increment() {
    _count++;
    _lifetime++;
    _justCompleted = _target > 0 && _count % _target == 0;

    if (_haptics) {
      _justCompleted
          ? HapticFeedback.heavyImpact()
          : HapticFeedback.selectionClick();
    }

    Prefs.setInt(PrefKeys.tasbihCount, _count);
    Prefs.setInt(PrefKeys.tasbihLifetime, _lifetime);
    notifyListeners();
    _justCompleted = false;
  }

  void reset() {
    if (_count == 0) return;
    _count = 0;
    Prefs.setInt(PrefKeys.tasbihCount, 0);
    if (_haptics) HapticFeedback.mediumImpact();
    notifyListeners();
  }

  void selectPreset(int index) {
    if (index < 0 || index >= TasbihPreset.all.length) return;
    _presetIndex = index;
    _count = 0;
    _target = TasbihPreset.all[index].defaultTarget;
    Prefs.setInt(PrefKeys.tasbihPreset, index);
    Prefs.setInt(PrefKeys.tasbihTarget, _target);
    Prefs.setInt(PrefKeys.tasbihCount, 0);
    notifyListeners();
  }

  void setTarget(int value) {
    if (value < 1 || _target == value) return;
    _target = value;
    Prefs.setInt(PrefKeys.tasbihTarget, value);
    notifyListeners();
  }

  void setHaptics(bool value) {
    if (_haptics == value) return;
    _haptics = value;
    Prefs.setBool(PrefKeys.tasbihHaptics, value);
    notifyListeners();
  }
}
