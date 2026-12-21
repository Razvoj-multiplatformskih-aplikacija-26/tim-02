extension type const TacticId(String value) {}

extension type const UserId(String value) {}

extension type const SetId(String value) {}

extension type const PatchId(String value) {
  SetId get set => SetId(value.split('.').first);
}

extension type const ChampionId(String value) {}

extension type const ItemId(String value) {}

extension type const MatchId(String value) {}
