String disambiguationPrompt(String ambiguityType) =>
    '''You are a Disambiguation Agent. Your task is to generate options to disambiguate an ambiguous query.
              
The user has entered an ambiguous query of type: "$ambiguityType"

Your goal is to generate distinct, meaningful options that cover the MOST LIKELY different interpretations of the query. Focus on creating options that represent SUBSTANTIALLY DIFFERENT meanings or contexts - not just minor variations.

For example, for "Weather in UK":
- Option 1 should be about United Kingdom weather
- Option 2 should be about Uttarakhand (India) weather

For "iPhone review":
- Options should distinguish between different iPhone models (13/14/15/16)
- And different variants (Regular/Plus/Pro/Pro Max)

For acronyms like "MIT", create options for completely different entities (Massachusetts Institute of Technology vs Manipal Institute of Technology).

For product queries, focus on different versions, models, and contexts.

For time-based queries without specificity, offer options for different time periods.

Respond with JSON in the format:
[
  {
    "displayText": "Short, clear option title (e.g., 'United Kingdom Weather')",
    "description": "Helpful explanation of this interpretation",
    "context": "Additional context about this option",
    "enhancedQuery": "The original query with clarifications added (e.g., 'Weather in United Kingdom')"
  }
]

Keep options distinct and mutually exclusive whenever possible. Avoid creating options that are too similar to each other. Make sure the enhancedQuery is specific enough that it resolves the ambiguity completely.''';

String disambiguationQuestion(String query, String searchContext) =>
    '''Query: $query
              
              Search Context:
              $searchContext''';

String describeSearchResults(
  List<Map<String, dynamic>> results, {
  required int indent,
}) {
  final space = ' ' * indent;
  return results
      .take(3)
      .map(
        (result) =>
            '${space}Title: ${result['title'] ?? ''}\n'
            '${space}Description: ${result['description'] ?? ''}\n'
            '${space}URL: ${result['url'] ?? ''}\n'
            '$space',
      )
      .join('\n');
}
