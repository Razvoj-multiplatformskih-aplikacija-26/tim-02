import 'package:domain/domain.dart';
import 'package:intl/intl.dart';

const serbianLatin = 'sr_Latn';

final _date = DateFormat('d. MMMM y.', serbianLatin);
final _dayAndTime = DateFormat("d. M. 'u' HH:mm", serbianLatin);

String formatDate(DateTime instant) => _date.format(instant.toLocal());

String formatDayAndTime(DateTime instant) => _dayAndTime.format(instant.toLocal());

extension TierLabel on Tier {
  String get label => switch (this) {
    Tier.s => 'S',
    Tier.a => 'A',
    Tier.b => 'B',
    Tier.c => 'C',
    Tier.situational => 'Situaciona',
  };
}

String tierChangedMessage(Tier? tier) => switch (tier) {
  final tier? => 'Taktika je sada u tieru ${tier.label}.',
  null => 'Taktika je skinuta sa liste.',
};

String patchStartedMessage(PatchId patch) => 'Počeo je patch ${patch.value}.';

extension TacticStatusKindLabel on TacticStatusKind {
  String get label => switch (this) {
    TacticStatusKind.draft => 'Nacrti',
    TacticStatusKind.published => 'Objavljene',
    TacticStatusKind.hidden => 'Sakrivene',
    TacticStatusKind.archived => 'Arhivirane',
  };
}

extension PlaystyleLabel on Playstyle {
  String get label => switch (this) {
    Playstyle.fast9 => 'Brzi nivo 9',
    Playstyle.fast8 => 'Brzi nivo 8',
    Playstyle.reroll1 => 'Reroll na trošku 1',
    Playstyle.reroll2 => 'Reroll na trošku 2',
    Playstyle.reroll3 => 'Reroll na trošku 3',
    Playstyle.loseStreak => 'Niz poraza',
  };
}

extension DifficultyLabel on Difficulty {
  String get label => switch (this) {
    Difficulty.easy => 'Lako',
    Difficulty.medium => 'Srednje',
    Difficulty.hard => 'Teško',
  };
}

extension TacticActionText on TacticAction {
  String get label => switch (this) {
    TacticAction.archive => 'Arhiviraj',
    TacticAction.publish => 'Objavi',
    TacticAction.hide => 'Sakrij',
    TacticAction.restore => 'Vrati u javni prikaz',
  };

  String get doneMessage => switch (this) {
    TacticAction.archive => 'Taktika je arhivirana.',
    TacticAction.publish => 'Taktika je objavljena.',
    TacticAction.hide => 'Taktika je sakrivena.',
    TacticAction.restore => 'Taktika je vraćena u javni prikaz.',
  };
}

extension RoleLabel on Role {
  String get label => switch (this) {
    Role.user => 'Korisnik',
    Role.creator => 'Kreator',
    Role.admin => 'Administrator',
  };
}
