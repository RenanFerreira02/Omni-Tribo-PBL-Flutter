class UserProfile {
  final int id;
  final String name;
  final String handle;
  final String tribe;
  final int xp;
  final int level;
  final int xpThreshold;
  final int streak;
  final double brl;
  final int tokens;
  final int missionsCompleted;
  final double rating;
  final int tribeMembers;

  const UserProfile({
    this.id = 1,
    this.name = 'Renata Moraes',
    this.handle = '@renatamo',
    this.tribe = 'Tribo Pinheiros',
    this.xp = 4820,
    this.level = 8,
    this.xpThreshold = 6000,
    this.streak = 7,
    this.brl = 142.50,
    this.tokens = 14,
    this.missionsCompleted = 52,
    this.rating = 4.8,
    this.tribeMembers = 128,
  });

  UserProfile copyWith({int? xp, int? level, int? xpThreshold, double? brl, int? missionsCompleted}) => UserProfile(
        id: id,
        name: name,
        handle: handle,
        tribe: tribe,
        xp: xp ?? this.xp,
        level: level ?? this.level,
        xpThreshold: xpThreshold ?? this.xpThreshold,
        streak: streak,
        brl: brl ?? this.brl,
        tokens: tokens,
        missionsCompleted: missionsCompleted ?? this.missionsCompleted,
        rating: rating,
        tribeMembers: tribeMembers,
      );
}
