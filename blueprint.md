# Project Blueprint

## Overview

This document outlines the architecture, design, and features of the Code Translator application.

## Current State

- **UI:** A Flutter application with a main screen containing text fields for input and output, language selection dropdowns, and a "Translate" button.
- **Functionality:** The application translates code from one programming language to another.
- **Platform:** The application is intended to run on both Android and Web platforms.
- **Issue:** The web version of the application is currently non-functional due to a CORS (Cross-Origin Resource Sharing) policy error. The translation API does not send the required headers to allow requests from the web browser.

## Plan

1.  **Create a Backend Proxy:** To resolve the CORS issue for the web app, I will create a simple backend proxy server. This server will run on the same origin as the web application, receive translation requests, and forward them to the external translation API. This approach bypasses the browser's CORS restrictions.
2.  **Conditional Logic in Flutter:** I will modify the Flutter application to use this new proxy when running on the web. The Android application will continue to communicate directly with the translation API to avoid any unnecessary changes or performance overhead.
3.  **Server Configuration:** I will use the Firebase MCP (Modular Cloud Platform) to configure and run the backend proxy.
4.  **Update Documentation:** I will update this blueprint to reflect the new architecture.

## Update (2025-11-12)

- **Correction:** A backend proxy is not needed. The web app can use a different, client-side friendly API endpoint for translation.
- **Implementation:** The `translation_logic.dart` file has been updated to use a conditional approach. The app now checks if it's running on the web (`kIsWeb`).
    - If `kIsWeb` is true, it calls a new private function `_performClientSideTranslation` which uses the `https://api.llm7.io/v1/chat/completions` endpoint.
    - Otherwise, it calls the original `_performServerSideTranslation` function for the Android build.
- **Result:** This change resolves the CORS error on the web without impacting the native Android functionality.
