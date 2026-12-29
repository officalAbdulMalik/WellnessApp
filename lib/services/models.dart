/// Everything the app remembers about one person.
class Profile {
  Profile({
    this.goal,
    this.length = 'any',
    Set<int>? saved,
    this.unlocked = false,
    this.sound = 'Waves',
    this.volume = 0.7,
    this.vibrate = true,
    this.captions = true,
    this.onboarded = false,
  }) : saved = saved ?? <int>{};

  String? goal;

  /// 'any', 's' (5 min or less), 'm' (6 to 15), 'l' (over 15).
  String length;
  Set<int> saved;
  bool unlocked;

  /// 'Waves', 'Rain', 'Hum' or 'Off'.
  String sound;
  double volume;
  bool vibrate;
  bool captions;

  /// True once the welcome and preferences screens are done.
  bool onboarded;

  Map<String, Object?> toMap() => {
    'goal': goal,
    'length': length,
    'saved': saved.toList()..sort(),
    'unlocked': unlocked,
    'sound': sound,
    'volume': volume,
    'vibrate': vibrate,
    'captions': captions,
    'onboarded': onboarded,
  };

  factory Profile.fromMap(Map<String, Object?> m) {
    final length = m['length'];
    final sound = m['sound'];
    final volume = m['volume'];
    return Profile(
      goal: m['goal'] as String?,
      length: length is String && const ['any', 's', 'm', 'l'].contains(length) ? length : 'any',
      saved: {
        for (final v in (m['saved'] as List? ?? const []))
          if (v is num) v.toInt(),
      },
      unlocked: m['unlocked'] == true,
      sound: sound is String && soundNames.contains(sound) ? sound : 'Waves',
      volume: volume is num ? volume.toDouble().clamp(0.0, 1.0) : 0.7,
      vibrate: m['vibrate'] != false,
      captions: m['captions'] != false,
      onboarded: m['onboarded'] == true,
    );
  }

  Profile copy() => Profile.fromMap(toMap());
}

const soundNames = ['Waves', 'Rain', 'Hum', 'Off'];

class CheckIn {
  const CheckIn({required this.sessionId, required this.feeling, required this.at});

  final int sessionId;
  final String feeling;
  final DateTime at;

  Map<String, Object?> toMap() => {'sessionId': sessionId, 'feeling': feeling, 'at': at.toUtc().toIso8601String()};
}

class Account {
  const Account({required this.uid, required this.email});

  final String uid;
  final String email;
}

/// A problem the person can read, such as a wrong password.
class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}
