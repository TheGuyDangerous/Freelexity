import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/models/disambiguation_option_model.dart';

const ambiguousJaguarSpeed = AmbiguityDetectionResult(
  isAmbiguous: true,
  confidenceScore: 0.9,
  ambiguityType: 'homonym',
  originalQuery: 'jaguar speed',
);

const animal = DisambiguationOption(
  id: 'animal',
  displayText: 'Jaguar (animal)',
  description: 'The big cat of the Americas',
  context: 'wildlife',
  enhancedQuery: 'jaguar animal top speed',
);

const car = DisambiguationOption(
  id: 'car',
  displayText: 'Jaguar Cars',
  description: '',
  context: 'automotive',
  enhancedQuery: 'Jaguar car top speed',
);
