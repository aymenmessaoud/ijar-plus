/// Configuration and tool definitions for integrating external LLM providers
/// (such as Gemini or OpenAI) without hardcoding secrets in source control.
/// Supply keys at build/run time via:
/// flutter build apk --dart-define=AI_API_KEY=your_key_here
class AiServiceConfig {
  static const String apiKey = String.fromEnvironment('AI_API_KEY', defaultValue: '');
  static const String providerEndpoint = String.fromEnvironment(
    'AI_ENDPOINT',
    defaultValue: 'https://generativelanguage.googleapis.com/v1beta',
  );

  static bool get isCloudAiConfigured => apiKey.isNotEmpty;

  /// Canonical tool schemas exposed to the future AI agent so it can inspect,
  /// compare, rank, and translate listings directly from the local SQLite database.
  static const List<Map<String, dynamic>> availableTools = [
    {
      'name': 'query_bechar_properties',
      'description': 'Filter Bechar listings by daira, neighborhood, type, F-rooms, max monthly price (DZD), and min area (m2).',
      'parameters': ['daira', 'neighborhood', 'type', 'bedrooms', 'maxPrice', 'minArea'],
    },
    {
      'name': 'compute_market_average',
      'description': 'Calculate average, min, and max monthly rent in DZD from comparable priced listings in SQLite.',
      'parameters': ['type', 'bedrooms', 'daira'],
    },
    {
      'name': 'compare_and_rank_listings',
      'description': 'Rank candidate listings by value-for-money (price per m2, room count, and utilities).',
      'parameters': ['propertyIds'],
    },
    {
      'name': 'translate_listing_post',
      'description': 'Translate an individual listing title and description into ar, fr, or en.',
      'parameters': ['propertyId', 'targetLanguage'],
    },
  ];
}
