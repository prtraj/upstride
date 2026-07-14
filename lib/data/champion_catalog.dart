class ChampionCatalog {
  static String medalAssetFor(String levelName) {
    switch (levelName.toLowerCase().trim()) {
      case 'bronze champion':
        return 'assets/images/bronze_medal.png';
      case 'silver champion':
        return 'assets/images/silver_medal.png';
      case 'gold champion':
        return 'assets/images/gold_medal.png';
      case 'tournament warrior':
        return 'assets/images/tournament_warrior_medal.png';
      default:
        return 'assets/images/bronze_medal.png';
    }
  }
}