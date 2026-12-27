const String _shortForm =
    r'\b(?:Dr|Mr|Mrs|St|Rs|vs|e\.g|i\.e|U\.S)|(?:^|[\s(])(?:ई|पू|डॉ)';

const String sentenceEnd = '(?:(?<!$_shortForm)\\.|[!?।])[.!?।]*(?=\\s|\$)';
