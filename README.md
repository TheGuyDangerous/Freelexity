# Freelexity

Freelexity is an open-source answer engine built with Flutter. It searches Google through the phone's own web view and uses Claude or Groq to provide users with comprehensive answers to their queries.

<div align="center">

![Freelexity-Ghub](https://github.com/user-attachments/assets/0c144f8d-5844-41eb-b703-dadf410b36c4)

### Don't forget to :star: the repo

[![GitHub stars](https://img.shields.io/github/stars/TheGuyDangerous/Freelexity.svg?style=social&label=Star)](https://github.com/TheGuyDangerous/Freelexity) ![GitHub forks](https://img.shields.io/github/forks/TheGuyDangerous/Freelexity.svg?style=social&label=Forks) ![GitHub followers](https://img.shields.io/github/followers/TheGuyDangerous.svg?style=social&label=Follow) [![Static Badge](https://img.shields.io/badge/Emoji%20Status-grey?logo=HuggingFace)](https://github.com/TheGuyDangerous/Freelexity/releases) [![Android CI](https://github.com/TheGuyDangerous/Freelexity/actions/workflows/build_and_release.yml/badge.svg)](https://github.com/TheGuyDangerous/Freelexity/actions/workflows/build_and_release.yml) [![Release](https://img.shields.io/github/v/release/TheGuyDangerous/Freelexity?include_prereleases)](https://github.com/TheGuyDangerous/Freelexity/releases/latest) [![Made with Flutter](https://img.shields.io/badge/Made%20with-flutter-61DAFB.svg)](https://flutter.dev/)

</div>

## Download

| Download the app | Badges          |
| ------- | ------------------ |
| Google Play   | ![Google Play](https://img.shields.io/badge/Google%20Play-Coming%20Soon-green?logo=GooglePlay&logoColor=%239fd900) |
| Preview    | ![Preview](https://img.shields.io/badge/Preview-Released-green?logo=Android&logoColor=%239fd900&label=Preview) |
| Beta   | ![Beta](https://img.shields.io/badge/Beta-Released-green?logo=Android&logoColor=%239fd900) |
| Stable   | ![Stable](https://img.shields.io/badge/Stable-Released-green?logo=Android&logoColor=%239fd900)                |
| GitHub   | ![Static Badge](https://img.shields.io/badge/GitHub-Released-green?logo=GitHub&logoColor=%239fd900)                |
| F-Droid   | ![F-Droid](https://img.shields.io/badge/FDroid-Coming%20Soon-green?logo=F-Droid&logoColor=%239fd900&label=F-Droid) |

### iPhone and iPad

Every [release](https://github.com/TheGuyDangerous/Freelexity/releases/latest) also has a `Freelexity-v<version>-ios-unsigned.ipa` for iOS 15 and later. It is not signed, so install it with [Sideloadly](https://sideloadly.io) or [AltStore](https://altstore.io), which sign it with your own Apple ID. With a free Apple ID the app has to be signed again every 7 days.

## Features

- Dark-themed UI for comfortable viewing
- Voice search capability
- Web scraping for comprehensive answers
- AI-powered summarization of search results with Claude, Groq, a local server or a model on the phone, picked right at the question field
- Related questions suggestion
- Search history with local storage
- Image search results
- The app in English, Spanish, French and Hindi, with a language picker in Settings
- Android home screen widgets: a search bar and quick actions for camera, gallery, voice and text
- Photo search: take or pick a photo and search for what it shows
- Freelexity as Android's default digital assistant, with a voice overlay over any app
- Google search in the phone's own web view, without an API key. When Google wants to check that you are a person, its page opens in a sheet and your search goes on after it
- Local LLM summarization through an OpenAI-compatible server (Ollama, LM Studio, llama.cpp) or on-device GGUF models with a model manager

## Prerequisites

Before you begin, ensure you have met the following requirements:

- Flutter SDK (version 3.50.0 or later)
- Dart SDK (version 3.5.3 or later)
- Android Studio / VS Code with Flutter extensions
- An active internet connection

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/TheGuyDangerous/Freelexity.git
   ```

2. Navigate to the project directory:

    ```bash
    cd Freelexity
    ```

3. Install dependencies:
  
   ```bash
   flutter pub get
   ```

4. Run the app:

   ```bash
   flutter run
   ```

To run on an iPhone or iPad you need a Mac with Xcode and CocoaPods. Put your own Apple team id in `ios/Flutter/Local.xcconfig` (gitignored, so it stays on your Mac):

```
DEVELOPMENT_TEAM = ABCDE12345
```

## API Keys

Searching needs no key. To write the answers, get a key for either Claude or Groq:

### Claude API Key

1. Go to [https://platform.claude.com/keys/api-keys](https://platform.claude.com/keys/api-keys)
2. Make a key; it starts with `sk-ant-api` (sign-in tokens of claude.ai or Claude Code do not work here)
3. Paste it in the app's Settings and tap "Check key"

The key stays in the phone's secure storage. With Claude no Groq key is needed.

### Groq API Key

1. Go to [https://console.groq.com/keys](https://console.groq.com/keys)
2. Sign up or log in to your Groq account
3. Generate a new API key
4. Copy the API key

Then enter it in the app's Settings screen.

## How It Works

Freelexity combines web search, content scraping, and AI-powered summarization to provide comprehensive answers to user queries. Here's a brief overview of the process:

1. User inputs a query through text or voice
2. The app opens Google's result page in a hidden web view and reads the top results
3. Google hides most addresses now, so the answer is written from the titles and snippets; a hidden link only opens when you tap its source
4. Where Google shows the real address, the app also reads the page
5. That text is sent to the chosen model for summarization
6. The summary and search results are displayed to the user
7. Related questions are generated based on the query and summary
8. The search query and results are saved in the user's local history

Greetings, small talk and simple sums are answered without a search. The results of a question stay on the phone for a day, so asking it again needs no search; news, prices, weather and incognito mode are left out, and clearing the history clears them too.

## File Structure

<details>
<summary>Click to expand/collapse file structure</summary>

```
lib/
├── main.dart
├── app/                  the app widget and the page transition
├── l10n/                 texts in four languages
├── models/
├── screens/<feature>/    a screen, its state and its controllers
├── services/
│   ├── history/          searches and saved threads
│   ├── llm/              Claude, Groq, a local server and models on the phone
│   ├── photo/            photo search
│   ├── quick_actions/    home screen widgets
│   ├── search/           Google and reading web pages
│   ├── voice_assistant/  the assistant overlay on Android
│   └── voice_input/      speaking a search
├── theme/
├── utils/
└── widgets/
    ├── common/           used by more than one feature
    └── <feature>/        the pieces of that feature's screens
```

`test/` has the same folders, plus `test/helpers/` for fakes and pages.

</details>

## Workflow

1. **Search Screen**: The main interface where users input their queries.
2. **Thread Loading Screen**: Displays a loading animation while processing the search.
3. **Thread Screen**: Shows the search results, summary, and related questions.
4. **Library Screen**: Displays the user's search history.
5. **Settings Screen**: Allows users to input API keys and view app information.

- The main entry point (`main.dart`)
- Custom route transition (`app/custom_page_route.dart`)
- Theme provider for managing app-wide theme state (`theme/theme_provider.dart`)
- Screens for different parts of the app (home, search, thread, library, settings, license, and splash)
- Reusable widgets organized by their respective screens
- Services for handling API calls, web scraping, and other functionalities
- Utility functions and constants
- Theme-related configurations

## License

This project is licensed under a custom license. See the [LICENSE](LICENSE) file for details.

## Contributing

Contributions to Freelexity are welcome! Please read our [Contributing Guidelines](CONTRIBUTING.md) for details on how to submit pull requests, report issues, and suggest improvements.

## Contact

For commercial licensing options or any queries, please contact:
<sannidhyadubey@gmail.com>

---

Created with ❣️ by Sannidhya Dubey
