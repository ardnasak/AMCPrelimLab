class ResponseValidator {
  static const Map<String, List<String>> domainKeywords = {
    'chef': [
      'recipe', 'cook', 'bake', 'ingredient', 'flour', 'sugar', 'butter',
      'oven', 'pan', 'pot', 'stir', 'mix', 'heat', 'boil', 'fry',
      'teaspoon', 'tablespoon', 'cup', 'grams', 'temperature', 'prep time',
      'chicken', 'beef', 'vegetables', 'pasta', 'sauce', 'season',
      'delicious', 'tasty', 'crispy', 'tender', 'flavor', 'dish',
    ],
    'sports': [
      'basketball', 'soccer', 'football', 'tennis', 'volleyball',
      'training', 'exercise', 'workout', 'running', 'sprint',
      'dribble', 'shoot', 'pass', 'goal', 'score', 'match',
      'athlete', 'coach', 'field', 'court', 'gym', 'fitness',
    ],
    'games': [
      'game', 'player', 'level', 'quest', 'mission', 'character',
      'controller', 'strategy', 'tactic', 'win', 'lose', 'score',
      'chess', 'monopoly', 'cards', 'board', 'dice', 'turn',
      'rules', 'mechanics', 'gameplay', 'console', 'pc',
    ],
    'translator': [
      'translate', 'translation', 'language', 'grammar', 'vocabulary',
      'spanish', 'french', 'german', 'chinese', 'japanese',
      'sentence', 'phrase', 'word', 'meaning', 'pronunciation',
      'verb', 'noun', 'adjective', 'tense', 'conjugate',
    ],
    'musician': [
      'music', 'song', 'melody', 'rhythm', 'chord', 'harmony',
      'guitar', 'piano', 'drums', 'violin', 'instrument',
      'note', 'scale', 'beat', 'tempo', 'composition',
      'perform', 'practice', 'tune', 'play', 'sound',
    ],
  };

  // Check if response contains content from wrong domain
  static ValidationResult validateResponse(String personaId, String response) {
    response = response.toLowerCase();

    // If it's a refusal message, it's valid
    if (_isRefusalMessage(response)) {
      return ValidationResult(
        isValid: true,
        suggestedPersona: _extractSuggestedPersona(response),
      );
    }

    // Check for domain violations
    for (var entry in domainKeywords.entries) {
      String domain = entry.key;

      // Skip checking own domain
      if (domain == personaId) continue;

      // Count keyword matches from other domains
      int violations = 0;
      for (String keyword in entry.value) {
        if (response.contains(keyword)) {
          violations++;
        }
      }

      // If we find 3+ keywords from another domain, it's likely a violation
      if (violations >= 3) {
        return ValidationResult(
          isValid: false,
          violatingDomain: domain,
          suggestedPersona: _getDomainPersonaName(domain),
        );
      }
    }

    return ValidationResult(isValid: true);
  }

  static bool _isRefusalMessage(String response) {
    return response.contains('cannot help') ||
        response.contains('switch to') ||
        response.contains('i only handle');
  }

  static String? _extractSuggestedPersona(String response) {
    if (response.contains('chef persona')) return 'Chef';
    if (response.contains('sports persona')) return 'Sports';
    if (response.contains('games persona')) return 'Games';
    if (response.contains('translator persona')) return 'Translator';
    if (response.contains('musician persona')) return 'Musician';
    return null;
  }

  static String _getDomainPersonaName(String domain) {
    switch (domain) {
      case 'chef': return 'Chef';
      case 'sports': return 'Sports';
      case 'games': return 'Games';
      case 'translator': return 'Translator';
      case 'musician': return 'Musician';
      default: return 'Unknown';
    }
  }
}

class ValidationResult {
  final bool isValid;
  final String? violatingDomain;
  final String? suggestedPersona;

  ValidationResult({
    required this.isValid,
    this.violatingDomain,
    this.suggestedPersona,
  });
}
