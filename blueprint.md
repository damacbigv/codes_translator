# Project Blueprint

## Overview

This document outlines the architecture, design, and features of the Code Translator application. The application provides a seamless experience for translating code snippets between different programming languages on both Web and Android platforms.

## Core Features

-   **Dual Editor Layout:** A responsive UI that shows two code editors side-by-side on wide screens and stacked vertically on narrow screens.
-   **Multi-language Support:** Dropdown menus allow users to select from a list of source and target languages (Python, C++, Go, Basic).
-   **Real-time Translation:** The application automatically translates the code as the user types, with a short debounce timer to prevent excessive API calls.
-   **Language Swap:** A dedicated button allows users to quickly swap the source and target languages and code.
-   **Cross-Platform:** A single codebase supports both Web and Android, with a consistent user interface.
-   **Theming:** Includes a dark/light mode toggle for user preference.

## Architecture

-   **Frontend:** Built with Flutter.
-   **State Management:** `provider` is used for managing application state, including theme and translation data.
-   **Translation API:** A unified, third-party generative AI API (`https://api.llm7.io/v1/chat/completions`) is used for code translation on all platforms.
-   **UI Components:**
    -   `code_text_field` for syntax-highlighted code editors.
    -   `google_fonts` for custom typography.

## Milestones

### v1.0-stable (2025-11-12)

-   **Stable Release:** This version marks the first stable release of the Code Translator application.
-   **Cross-Platform Consistency:** The application is fully functional on both Web and Android platforms, with a consistent user interface and a unified translation logic that resolves all previous platform-specific issues (CORS on web, layout errors on Android).
-   **Git Tag:** This milestone is tagged in the Git repository as `v1.0-stable` to allow for easy reversion to this stable state.
