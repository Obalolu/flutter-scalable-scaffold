# Flutter Scalable Scaffold Skill

A production-ready Flutter project scaffolding skill for creating scalable mobile applications with clean architecture, state management, and best practices.

## Overview

This skill creates a complete, production-ready Flutter mobile application with:
- Clean architecture (feature-based structure)
- State management (flutter_bloc or riverpod)
- Routing with go_router
- Theming system
- Networking layer (Dio)
- Secure storage
- Dependency injection (GetIt)
- Environment configuration (dev/prod flavors)
- Backend integration (custom API, Firebase, or Supabase)
- Testing infrastructure
- Code generation (Freezed, JSON Serializable, Envied)

## When to Use

Use this skill when you want to:
- Create a new Flutter mobile app project from scratch
- Add scalable architecture to an **existing** Flutter project
- Set up a production-ready Flutter project structure
- Configure state management (flutter_bloc or riverpod)
- Set up backend integration
- Configure app flavors (dev/prod)
- Add testing infrastructure

## Project Structure

```
flutter-scalable-scaffold/
├── SKILL.md                    # Main skill instructions
├── references/                 # Reference documentation
│   ├── user-input-questions.md # Questions to ask users
│   ├── project-creation.md     # Step-by-step creation guide
│   └── testing-setup.md       # Testing infrastructure
├── templates/                  # Code templates (28 files)
│   ├── Core configs           # flavor_config, env_config, app_constants
│   ├── Utils                 # app_logger, session_manager, error_handler
│   ├── Errors                # exceptions, failures
│   ├── Theme                 # app_colors, app_typography, app_theme
│   ├── Network               # network_dio_client, api_service
│   ├── Router                # go_router
│   ├── DI                    # dependency_injection
│   ├── Feature example       # home_bloc, home_event, home_state, home_screen
│   ├── Main                  # app.dart, main_dev.dart, main_prod.dart
│   └── Config                # pubspec.yaml, pubspec_overrides.yaml
└── assets/                    # Placeholder for images/icons
```

## Quick Start

1. Install the skill in your AI agent
2. Run the skill
3. Choose mode: create new project or integrate with existing
4. Answer the configuration questions
5. The skill will create or integrate the architecture

## Two Modes

### Create New Mode
Creates a fresh Flutter project with full scalable architecture from scratch.

### Integration Mode
Adds scalable architecture to an existing Flutter project without overwriting existing code:
- Detects existing dependencies and structure
- Installs only missing packages
- Creates missing folders and files
- Adds new feature modules with clean architecture
- Supports migration from Provider to flutter_bloc or riverpod

## Configuration Options

### Mode Selection
- **Project Mode**: create_new (default) or integrate_existing

### Required Inputs (Create New Mode)
- **Project Name**: Valid Flutter project name (lowercase, underscores)
- **Working Directory**: Where to create the project
- **Organization ID**: e.g., com.mycompany
- **Platforms**: android,ios (default), or all
- **Backend Type**: custom, firebase, supabase, custom+firebase, custom+supabase

### Integration Mode Inputs
- **Working Directory**: Location of existing Flutter project
- **Components to Add**: Core architecture, network layer, feature module, testing, widgets, validation
- **State Management**: Detect existing or add new (flutter_bloc/riverpod)

### Optional Inputs
- **State Management**: flutter_bloc (default) or riverpod
- **Initial Feature**: home (default)
- **Git Initialization**: yes (default)
- **Testing Setup**: yes (default)
- **App Icons & Splash**: yes (default)
- **Form Validation**: yes (default)

## Features

### Two Workflows

#### Create New
Full project scaffolding from scratch with all architecture components.

#### Integration Mode
- **Auto-detection**: Parses existing pubspec.yaml to detect dependencies
- **Selective addition**: Choose which components to add
- **Safe merge**: Never overwrites existing files
- **State management migration**: Move from Provider to flutter_bloc/riverpod
- **New features**: Add clean architecture feature modules to existing projects

### Clean Architecture
- **Presentation Layer**: Screens, Widgets, BLoC/Providers
- **Domain Layer**: Entities, Repositories (abstract), UseCases
- **Data Layer**: Models, Repositories (implementation), Data Sources

### State Management
- **flutter_bloc**: Structured, scalable with events/states (recommended)
- **riverpod**: Flexible, reactive, powerful

### Backend Options
- **Custom REST API**: With Dio client
- **Firebase**: Auth, Firestore, Storage, FCM
- **Supabase**: Full backend solution
- **Hybrid**: Custom API + Firebase/Supabase

### Security
- Secure token storage with flutter_secure_storage
- Environment variable protection with envied
- API key obfuscation

### Development Features
- **Flavors**: dev and prod environments
- **Code Generation**: Freezed, JSON Serializable, Envied
- **Testing**: Unit, Widget, Integration tests
- **Linting**: Flutter lints, custom lints

## Template Files

The `templates/` folder contains 28 individual Dart files. Each can be loaded independently by the AI agent:

| Category | Files |
|----------|-------|
| Core | flavor_config.dart, env_config.dart, app_constants.dart |
| Utils | app_logger.dart, session_manager.dart, error_handler.dart |
| Errors | exceptions.dart, failures.dart |
| Theme | app_colors.dart, app_typography.dart, app_theme.dart |
| Network | network_dio_client.dart, api_service.dart |
| Router | go_router.dart |
| DI | dependency_injection.dart |
| Feature | home_bloc.dart, home_event.dart, home_state.dart, home_screen.dart, home_repository.dart, home_entity.dart |
| Main | app.dart, main_dev.dart, main_prod.dart |
| Config | pubspec.yaml, pubspec_overrides.yaml |
| Testing | test_helper.dart |

## Running Code Generation

After project creation, run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Building the App

```bash
# Development
flutter build apk --flavor dev

# Production
flutter build apk --flavor prod
```

## Testing

```bash
# All tests
flutter test

# Specific test type
flutter test test/unit/
flutter test test/widget/
flutter test integration_test/
```

## License

This skill is provided as-is for creating Flutter projects.

## Project Status

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart&logoColor=white)
