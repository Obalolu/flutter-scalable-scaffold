# User Input Questions

This file contains all the questions to ask users when gathering project requirements. Ask questions one at a time or in logical groups.

## Phase 1: Mode Selection

### 1. Project Mode (required)
- Ask: "Would you like to create a new project or add to an existing one?"
- Options:
  - `create_new` - Create a fresh Flutter project from scratch
  - `integrate_existing` - Add scalable architecture to an existing Flutter project
- If `integrate_existing`: Skip to Phase 1b (Integration Mode)
- If `create_new`: Continue with Phase 1A

## Phase 1A: Basic Project Setup (Create New Mode)

### 1. Project Name (required)
- Ask: "What would you like to name your project?"
- Validate: lowercase letters, numbers, and underscores only
- No spaces, hyphens, or special characters
- Must start with a letter
- Example: `my_awesome_app`
- If invalid, explain rules and ask again

### 2. Working Directory (required)
- First check if any Flutter project exists in the default location by looking for `pubspec.yaml`
- If exists: Ask "A Flutter project already exists in [directory]. Where would you like to create your new project?"
- If not exists: Ask "Where would you like to create the project? (default: [current directory])"
- Validate the path exists or can be created
- Store as: `WORKING_DIR`

### 3. Organization Identifier (required)
- Ask: "What's your organization identifier? (e.g., com.yourcompany, io.github.username)"
- Explain: "This is used for your app's bundle ID (iOS) and application ID (Android)"
- Default suggestion: `com.example` (but encourage them to use their own)
- Validate: reverse domain notation (e.g., com.company, io.domain)
- Store as: `ORG_ID`

### 4. Platform Support (optional, default: android,ios)
- Ask: "Which platforms would you like to support?"
- Options:
  - `android,ios` - Mobile only (recommended for most apps)
  - `android,ios,web` - Mobile + Web
  - `all` - All platforms (android, ios, web, macos, windows, linux)
- Default if not specified: `android,ios`
- Store as: `PLATFORMS`

## Phase 2: Backend Configuration

### 5. Backend Choice (required)
- Ask: "What backend will you be using?"
- Present options clearly:
  ```
  1. custom - Custom REST API backend
  2. firebase - Firebase backend only
  3. supabase - Supabase backend only
  4. custom+firebase - Custom API + Firebase services
  5. custom+supabase - Custom API + Supabase services
  ```
- Store as: `BACKEND_TYPE`

### 6. Backend-Specific Configuration

**If `custom` or `custom+firebase` or `custom+supabase`:**
- Ask: "What's your development API base URL? (e.g., https://dev-api.yourapp.com)"
  - Store as: `DEV_API_URL`
- Ask: "What's your production API base URL? (e.g., https://api.yourapp.com)"
  - Store as: `PROD_API_URL`
- Ask: "Does your API require an API key? (yes/no)"
  - If yes, inform: "You'll need to add this to your .env files after generation"
  - Store as: `REQUIRES_API_KEY`

**If `firebase` or `custom+firebase`:**
- Ask: "Which Firebase services do you need? (Select multiple)"
  - Show options with recommendations:
    ```
    [x] Authentication (recommended)
    [x] Firestore (recommended)
    [x] Storage
    [x] Cloud Messaging (FCM)
    [ ] Analytics
    [ ] Crashlytics
    ```
  - Default selection: Authentication, Firestore
  - Store as: `FIREBASE_SERVICES` (array)
  - Inform: "You'll need to set up Firebase in the Firebase Console and download google-services.json (Android) and GoogleService-Info.plist (iOS) after project creation"

**If `supabase` or `custom+supabase`:**
- Ask: "What's your Supabase project URL?"
  - Store as: `SUPABASE_URL`
- Ask: "What's your Supabase anon key?"
  - Store as: `SUPABASE_ANON_KEY`
  - Inform: "These will be added to your environment files. You can find them in your Supabase project settings"

## Phase 1B: Integration Mode (Existing Project)

### Integration Components Selection
- Ask: "Which components would you like to add to your existing project?"
- Present options with current status:
  ```
  [ ] Core Architecture - DI, routing, theme, errors, utils (recommended if not present)
  [ ] Network Layer - Dio client, API service (if using custom backend)
  [ ] New Feature Module - Add a new feature with clean architecture
  [ ] Testing Infrastructure - Unit/widget tests and mocking utilities
  [ ] Shared Widgets - Reusable UI components
  [ ] Form Validation - Email, password, phone validators
  ```
- Default selection: Core Architecture + New Feature Module
- Store as: `INTEGRATION_COMPONENTS` (array)

### Working Directory (Integration Mode)
- Ask: "Where is your existing Flutter project located?"
- If not provided, default to current directory
- Validate: `pubspec.yaml` must exist in the specified directory

### State Management (Integration Mode)
- Ask: "Which state management does your project currently use?"
- Options:
  - `flutter_bloc` - Project uses BLoC pattern
  - `riverpod` - Project uses Riverpod
  - `provider` - Project uses Provider (will add migration option)
  - `none` - No state management yet
- This determines how to set up new features

### State Management Migration (optional)
- If user selects `provider` or `none`, ask: "Would you like to add flutter_bloc or riverpod for state management?"
- Options: `flutter_bloc`, `riverpod`, or keep existing/none
- Store as: `STATE_MANAGEMENT` (may be new or existing)

### New Feature Name (if Feature Module selected)
- Ask: "What should we name the new feature module?"
- Examples: auth, dashboard, profile, settings
- Validate: lowercase, underscores only
- Store as: `INITIAL_FEATURE`

### Backend Configuration (if Network Layer selected)
- Follow same questions as Phase 2 (Backend Configuration) for API setup

## Phase 3: Development Preferences

### 7. State Management (optional, default: flutter_bloc)
- Ask: "Which state management would you prefer?"
- Options:
  - `flutter_bloc` - Structured, scalable, with events/states (recommended for most apps)
  - `riverpod` - Flexible, reactive, powerful (recommended for advanced users)
- Explain briefly when asking
- Default if not specified: `flutter_bloc`
- Store as: `STATE_MANAGEMENT`

### 8. Initial Feature Name (optional, default: home)
- Ask: "What should we name your first feature module? (default: home)"
- Examples: home, dashboard, onboarding, auth
- Validate: lowercase, underscores only
- Default: `home`
- Store as: `INITIAL_FEATURE`

### 9. Git Initialization (optional, default: yes)
- Ask: "Would you like to initialize a git repository? (yes/no)"
- Default: `yes`
- Store as: `INIT_GIT`

### 10. Testing Setup (optional, default: yes)
- Ask: "Set up testing infrastructure? (yes/no)"
- If yes, ask: "Which test types? (Select multiple: unit, widget, integration, all)"
- Default: `all`
- Store as: `ENABLE_TESTING` and `TEST_TYPES`
- Explain: "This will set up test folders, example tests, and mocking utilities"

### 11. App Icons & Splash Screen (optional, default: yes)
- Ask: "Configure app icons and splash screen? (yes/no)"
- Default: `yes`
- Store as: `SETUP_ICONS_SPLASH`
- Inform: "You'll need to provide your app icon (1024x1024 PNG) after project creation"

### 12. Form Validation (optional, default: yes)
- Ask: "Include form validation helpers? (yes/no)"
- Default: `yes`
- Store as: `ADD_FORM_VALIDATION`
- Explain: "Adds validators for email, password, phone, URLs, etc."

## Confirmation Summary

Before proceeding, display a comprehensive summary based on mode and ask for confirmation:

### For Create New Mode:

```
📋 New Project Configuration Summary
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Project Details:
  Name: PROJECT_NAME
  Location: WORKING_DIR/PROJECT_NAME
  Organization: ORG_ID
  Platforms: PLATFORMS

Backend:
  Type: BACKEND_TYPE
  Dev API: DEV_API_URL
  Prod API: PROD_API_URL
  Firebase Services: FIREBASE_SERVICES

Development:
  State Management: STATE_MANAGEMENT
  Initial Feature: INITIAL_FEATURE
  Testing: ENABLE_TESTING (TEST_TYPES)
  Form Validation: ADD_FORM_VALIDATION
  App Icons & Splash: SETUP_ICONS_SPLASH
  Git Repository: INIT_GIT

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

This will create a production-ready Flutter project with:
✓ Clean architecture with feature-based structure
✓ Secure session management with encrypted storage
✓ Environment configuration (dev/prod flavors)
✓ Complete error handling system
✓ Custom theme and reusable widgets
✓ Testing infrastructure with examples
✓ Form validation utilities
✓ App icon and splash screen configuration
✓ Code quality tools and linting
```

### For Integration Mode:

```
📋 Integration Configuration Summary
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Existing Project: PROJECT_NAME
Location: WORKING_DIR

Components to Add:
  - INTEGRATION_COMPONENTS (list)

Backend:
  Type: BACKEND_TYPE (if network selected)
  Dev API: DEV_API_URL
  Prod API: PROD_API_URL

New Feature: INITIAL_FEATURE
State Management: STATE_MANAGEMENT

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

This will add to your existing project:
✓ Core architecture files (DI, routing, theme, errors)
✓ Network layer (if selected)
✓ New feature module with clean architecture
✓ Testing infrastructure (if selected)
✓ Shared widgets (if selected)

Existing files will NOT be overwritten.
```

Ask: "Does this look correct? (yes/no)"
  Form Validation: Enabled
  App Icons & Splash: Enabled
  Git Repository: yes

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

This will create a production-ready Flutter project with:
✓ Clean architecture with feature-based structure
✓ Secure session management with encrypted storage
✓ Environment configuration (dev/prod flavors)
✓ Complete error handling system
✓ Custom theme and reusable widgets
✓ Testing infrastructure with examples
✓ Form validation utilities
✓ App icon and splash screen configuration
✓ Code quality tools and linting
✓ [Custom API network layer]
✓ [Firebase Authentication, Firestore, FCM]

Does this look correct? (yes/no)
```

If user says no, ask which parts they'd like to change and re-collect that information.

If user says yes, proceed with project creation.
