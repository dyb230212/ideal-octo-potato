# User Instruction Memory

This file records user instructions, preferences, and teachings for reference in future interactions.

## Format

### User Instruction Entry
User instruction entries should follow this format:

[User Instruction Summary]
- Date: [YYYY-MM-DD]
- Context: [Mentioned scenario or time]
- Instructions:
  - [Content of user teaching or instruction, described line by line]

### Project Knowledge Entry
Entries discovered by the Agent during task execution should follow this format:

[Project Knowledge Summary]
- Date: [YYYY-MM-DD]
- Context: Discovered by Agent while performing [specific task description]
- Category: [Operations & Deployment|Build Methods|Testing Methods|Troubleshooting & Debugging|Workflow & Collaboration|Environment Configuration]
- Instructions:
  - [Specific knowledge points, described line by line]

## Deduplication Strategy
- Before adding a new entry, check for similar or identical instructions.
- If a duplicate is found, skip the new entry or merge it with the existing one.
- When merging, update the context or date information.
- This helps avoid redundant entries and keeps the memory file tidy.

## Entries

[Project Knowledge Summary]
- Date: 2026-08-11
- Context: Discovered by Agent while fixing the light_reader Flutter APK build and book parsing bugs
- Category: Build Methods / Troubleshooting & Debugging
- Instructions:
  - Build environment: Flutter SDK 3.44.9 at /opt/flutter, JDK 17 at /usr/lib/jvm/java-17-openjdk-amd64, Android SDK at /opt/android-sdk (ANDROID_HOME). Java/SDK paths are also appended to ~/.zshrc.
  - Release APK build command: `flutter build apk --release` (runs from /workspace). First build auto-installs Android NDK 28.2 via sdkmanager, taking several minutes.
  - Parser unit tests: `flutter test test/parser_test.dart` — covers TXT (UTF-8/GBK), EPUB (with/without image, cover, cacheDir image rewrite), and MOBI via kindle_unpack. Test fixtures live in test/fixtures/ (sample.mobi copied from kindle_unpack package test fixtures).
  - Root bug fixed: BookFormat.fromExtension did not strip the leading dot from p.extension(), so every non-PDF format threw "Unsupported format". PDF bypassed the parser (uses PdfDocument.openFile directly), which is why PDF worked while txt/epub/mobi/azw3 failed.
  - TXT encoding: strict UTF-8 first, then GBK via fast_gbk's GbkDecoder(allowMalformed:true), then lenient UTF-8; also handles UTF-16 BOM.
  - epubx 4.0.0 EpubByteContentFile.Content is List<int>?; EpubBook.Title/Author are non-nullable strings; CoverImage is package:image Image?. kindle_unpack 0.1.1 exposes KindleBook.fromBytes(bytes).toEpub() -> Uint8List.
  - epubx EpubReader.readBook, flutter_widget_from_html HtmlWidget (with onErrorBuilder fallback to plain text) are the rendering chain for non-PDF books.
