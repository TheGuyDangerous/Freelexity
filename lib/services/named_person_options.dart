import 'package:uuid/uuid.dart';

import '../models/disambiguation_option_model.dart';

const String namedPersonPrompt = '''You are a Disambiguation Agent. Your task is to generate options to disambiguate an ambiguous query.
              
The user has entered an ambiguous query about a person named "Trapti Sharma". Generate options for different people with this name or different contexts they might be associated with.

Generate options that represent substantially different people, roles, or contexts - not minor variations.

In your response, DO NOT include options about:
1. "Dr. Trapti Sharma - VIT Bhopal (PHD)" - this is already covered elsewhere
2. "Trapti Sharma - LinkedIn Profile" - this is already covered elsewhere

Instead, find or create at least 3 other distinct possibilities based on the search context or potential fields/industries where someone named Trapti Sharma might work.

Examples might include (but are not limited to):
- Trapti Sharma in a specific tech company (e.g., "Trapti Sharma - Software Engineer at Google")
- Trapti Sharma in academia but at a different institution than VIT Bhopal
- Trapti Sharma in healthcare (e.g., "Dr. Trapti Sharma - Cardiologist at Apollo Hospital")
- Trapti Sharma in media/entertainment (e.g., "Trapti Sharma - Journalist at Times of India")

Respond with JSON in the format:
[
  {
    "displayText": "Specific role and context for this Trapti Sharma",
    "description": "Detailed explanation about this specific person and their work",
    "context": "Industry or field this person works in",
    "enhancedQuery": "Specific search query to find more information about this person"
  }
]

Create options that are specific, plausible, and distinct from each other.''';

bool isNamedPersonQuery(String query) =>
    query.toLowerCase().contains('trapti sharma');

bool isNewPersonOption(DisambiguationOption option) {
  final text = option.displayText.toLowerCase();
  return !text.contains('vit') && !text.contains('linkedin');
}

List<DisambiguationOption> knownPersonOptions() => [
  DisambiguationOption(
    id: const Uuid().v4(),
    displayText: 'Dr. Trapti Sharma - VIT Bhopal (PHD)',
    description: 'Information about Dr. Trapti Sharma who has a PhD and is affiliated with VIT Bhopal',
    context: 'Academic context, VIT Bhopal University',
    enhancedQuery: 'Dr. Trapti Sharma VIT Bhopal professor PhD',
  ),
  DisambiguationOption(
    id: const Uuid().v4(),
    displayText: 'Trapti Sharma - Senior System Engineer',
    description: 'Information about Trapti Sharma who is a Senior System Engineer at Infosys',
    context: 'Professional context, work history and education',
    enhancedQuery: 'Trapti Sharma Infosys Senior System Engineer',
  ),
];
