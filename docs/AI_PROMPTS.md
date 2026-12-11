# AI prompt log

---

### Prompt 1

> Act as a senior Flutter developer and build a complete, production-quality **Notice 101** application following the attached `Assessment Brief.pdf`. Treat the document and its wireframes as the primary source of truth.

### Technical requirements
- Use the latest stable Flutter and Dart 3.
- Use Riverpod with annotation-based code generation, Freezed, Dio, GoRouter, and Easy Localization.
- Follow feature-first Clean Architecture with `data`, `domain`, and `presentation` layers.
- Use SharedPreferences for local persistence.
- Write clean, reusable, maintainable code following SOLID principles. Avoid overengineering.

### Functional requirements
- Display 12 bilingual notices from a local JSON mock API.
- Implement All/Unread filters, unread count, and pull-to-refresh.
- Expand notices inline without navigating to another screen.
- Implement optimistic mark-as-read and mark-all-read with rollback, Retry, and double-tap protection.
- Persist read status across app restarts.
- Implement skeleton loading with a 5-second delay, empty states, and error states.
- Support offline error handling and deterministic debug controls for failed requests.
- Support English and Bangla, light and dark themes.

### UI/UX
- Follow the attached wireframes closely.
- Use Material 3 and the specified colour palette: `#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`.
- Make unread notices distinguishable without relying solely on colour.
- Ensure responsive layouts, accessibility, smooth animations, and centralized design tokens.
- Avoid hard-coded user-facing text, colours, and spacing.

### Bonus features
- Category filters.
- Swipe to mark read/unread with Undo.
- Attachment chips.

### Deliverables
- Complete runnable Flutter project.
- Unit, widget, and integration tests.
- Clean `flutter analyze` and formatted code.
- At least three meaningful Git commits.
- README with setup instructions, architecture, technical decisions, limitations, and AI prompt logs.
- Screenshots of all required states and a 30-second screen recording.

Preserve the five supplied mock notices and add seven fictional bilingual notices. Use the mandatory 5-second fetch delay and approximately 500 milliseconds for save operations.

Prioritize mandatory requirements before bonus features. Verify the implementation against every requirement in the attached PDF.

Implement the complete application directly in the project directory. Run code generation, analysis, and tests. Resolve all issues and report any unverified deliverables.
