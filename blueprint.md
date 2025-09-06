# Project Blueprint

## Overview

This document outlines the architecture, features, and design of the Daily To-Do application. It serves as a single source of truth for the project's structure and implementation details.

## Style, Design, and Features

### Architecture

*   **Clean Architecture:** The project follows a clean architecture pattern, separating the codebase into three distinct layers:
    *   **Domain:** Contains the core business logic and data models (e.g., `Task`, `User`, `Settings`).
    *   **Data:** Responsible for data retrieval and storage, including repositories and data sources (e.g., Firebase Firestore).
    *   **Presentation:** The UI layer, which includes widgets, screens, and state management (using Riverpod).
*   **Feature-First Structure:** The project is organized by features (e.g., `tasks`, `auth`, `settings`), with each feature having its own domain, data, and presentation layers.
*   **State Management:** Riverpod is used for state management, providing a robust and scalable solution for managing application state.
*   **Routing:** GoRouter is used for navigation, enabling a declarative and type-safe routing solution.

### Features

*   **Task Management:** Users can create, read, update, and delete tasks.
*   **User Authentication:** Users can sign in and sign up using email and password.
*   **Settings:** Users can customize the application's theme (dark/light mode) and language.

### Design

*   **UI:** The application will have a clean and minimal user interface, with a bottom navigation bar for easy access to the main features.
*   **Screens:**
    *   **Tasks Screen:** Displays a list of tasks.
    *   **Settings Screen:** Allows users to configure application settings.
    *   **Profile Screen:** Displays user information and provides a sign-out option.

## Current Plan

The current plan is to finalize the project setup by:

1.  Configuring Firebase for the project.
2.  Creating Riverpod providers for the repositories.
3.  Adding a linter to enforce code quality.
4.  Setting up build flavors for different environments (dev, staging, prod).
5.  Creating a testing framework for unit and widget tests.
