# Project Creation Guide

This file contains detailed step-by-step instructions for creating the Flutter project. Reference the templates in `templates/` folder when creating code files.

## Step 0: Mode Detection

Determine which mode to use based on user input:

### For `create_new` mode:
- Proceed to Step 1 (Create Flutter Project)

### For `integrate_existing` mode:
- Skip to Step 0B (Detect Existing Project)

## Step 0B: Detect Existing Project (Integration Mode)

```bash
# Navigate to the specified working directory
cd WORKING_DIR

# Verify this is a Flutter project
if [ ! -f "pubspec.yaml" ]; then
  echo "Error: No Flutter project found in this directory"
  echo "Expected to find pubspec.yaml"
  exit 1
fi

# Parse existing project configuration
PROJECT_NAME=$(grep -m1 "name:" pubspec.yaml | awk '{print $2}')

# Check existing dependencies
echo "Detecting existing dependencies..."
if grep -q "flutter_bloc" pubspec.yaml; then
  echo "  - flutter_bloc detected"
  EXISTING_STATE="flutter_bloc"
elif grep -q "flutter_riverpod" pubspec.yaml; then
  echo "  - riverpod detected"
  EXISTING_STATE="riverpod"
elif grep -q "provider" pubspec.yaml; then
  echo "  - provider detected"
  EXISTING_STATE="provider"
else
  echo "  - No state management detected"
  EXISTING_STATE="none"
fi

if grep -q "go_router" pubspec.yaml; then
  echo "  - go_router detected (routing)"
  HAS_ROUTING=true
fi

if grep -q "get_it" pubspec.yaml; then
  echo "  - get_it detected (DI)"
  HAS_DI=true
fi

if grep -q "dio" pubspec.yaml; then
  echo "  - dio detected (networking)"
  HAS_NETWORK=true
fi

# Check existing folder structure
echo "Checking existing folder structure..."
if [ -d "lib/core" ]; then
  echo "  - lib/core exists"
  HAS_CORE=true
fi

if [ -d "lib/features" ]; then
  echo "  - lib/features exists"
  FEATURE_COUNT=$(ls -1 lib/features 2>/dev/null | wc -l)
  echo "    ($FEATURE_COUNT features found)"
fi
```

## Step 1: Verify Working Directory and Check if Project Exists

```bash
# Navigate to the chosen working directory
cd WORKING_DIR

# Check if project already exists
if [ -d "PROJECT_NAME" ]; then
  echo "Error: A directory named PROJECT_NAME already exists"
  exit 1
fi
```

If directory exists, inform the user and ask if they want to:
- Choose a different name
- Delete the existing directory and recreate
- Cancel the operation

## Step 2: Create Flutter Project with Organization and Platforms

Create the base Flutter project with the user's organization identifier and platform selection:

```bash
cd WORKING_DIR
flutter create --org ORG_ID --platforms PLATFORMS PROJECT_NAME
cd PROJECT_NAME
```

Example:
```bash
# If user chose:
# ORG_ID = com.mycompany
# PLATFORMS = android,ios
# PROJECT_NAME = my_awesome_app

cd /home/claude
flutter create --org com.mycompany --platforms android,ios my_awesome_app
cd my_awesome_app
```

## Step 3: Set Up Flavors (Dev and Prod)

### 3.1 Create flavor-specific main files

```bash
# Create flavor entry points
mkdir -p lib/flavors
```

Create three main files:
- `lib/main_dev.dart` - Development entry point
- `lib/main_prod.dart` - Production entry point
- `lib/flavors/flavor_config.dart` - Flavor configuration

Use template: `templates/flavor_config.dart`

### 3.2 Android Flavor Setup

Edit `android/app/build.gradle`:

```gradle
android {
    // ... existing config
    
    flavorDimensions "environment"
    
    productFlavors {
        dev {
            dimension "environment"
            applicationIdSuffix ".dev"
            resValue "string", "app_name", "PROJECT_NAME Dev"
        }
        
        prod {
            dimension "environment"
            resValue "string", "app_name", "PROJECT_NAME"
        }
    }
}
```

### 3.3 iOS Flavor Setup

For iOS, create separate schemes in Xcode manually after project generation, or use the flutter_config approach.

## Step 4: Install Dependencies Using flutter pub add

Install packages based on backend choice and user selections using `flutter pub add`:

### Core Dependencies (Always Install):

```bash
# Routing
flutter pub add go_router

# Dependency Injection
flutter pub add get_it
flutter pub add injectable

# Utilities
flutter pub add equatable
flutter pub add freezed_annotation
flutter pub add json_annotation

# UI & Theming
flutter pub add google_fonts
flutter pub add flutter_svg

# Secure Storage
flutter pub add flutter_secure_storage

# Environment Variables
flutter pub add envied

# Local Storage
flutter pub add shared_preferences

# UI Utilities
flutter pub add fluttertoast
flutter pub add logger

# Date & Number Formatting
flutter pub add intl

# Dev Dependencies
flutter pub add --dev build_runner
flutter pub add --dev freezed
flutter pub add --dev json_serializable
flutter pub add --dev injectable_generator
flutter pub add --dev envied_generator
flutter pub add --dev flutter_lints

# Asset Generation
flutter pub add --dev flutter_gen

# Testing packages (if ENABLE_TESTING = true)
flutter pub add --dev mocktail
flutter pub add --dev bloc_test  # Only if using flutter_bloc
flutter pub add --dev golden_toolkit  # For golden tests

# App Icons & Splash Screen (if SETUP_ICONS_SPLASH = true)
flutter pub add --dev flutter_launcher_icons
flutter pub add --dev flutter_native_splash

# Code Quality Tools
flutter pub add --dev custom_lint
flutter pub add --dev riverpod_lint  # Only if using Riverpod
```

### State Management (Based on User Choice):

For **flutter_bloc**:
```bash
flutter pub add flutter_bloc
flutter pub add bloc
flutter pub add bloc_concurrency
```

For **riverpod**:
```bash
flutter pub add flutter_riverpod
flutter pub add riverpod_annotation
flutter pub add --dev riverpod_generator
flutter pub add --dev riverpod_lint
```

### Backend-Specific Dependencies:

For **Custom Backend** or **Custom + Firebase/Supabase**:
```bash
flutter pub add dio
flutter pub add pretty_dio_logger
```

For **Firebase** (Install based on FIREBASE_SERVICES selection):

```bash
# Always install Firebase Core
flutter pub add firebase_core

# Install selected services
# If "Authentication" selected:
flutter pub add firebase_auth

# If "Firestore" selected:
flutter pub add cloud_firestore

# If "Storage" selected:
flutter pub add firebase_storage

# If "Cloud Messaging" selected:
flutter pub add firebase_messaging

# If "Analytics" selected:
flutter pub add firebase_analytics

# If "Crashlytics" selected:
flutter pub add firebase_crashlytics
```

**Important for Firebase**: Also run FlutterFire CLI to configure Firebase:
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (interactive)
flutterfire configure
```

For **Supabase** (full or hybrid):
```bash
flutter pub add supabase_flutter
```

### Summary of Installation

After running all applicable `flutter pub add` commands, verify by checking:
```bash
flutter pub get
flutter pub outdated
```

## Step 5: Clean Up Default Files

Remove unnecessary default files:

```bash
rm -rf test/widget_test.dart
rm -rf lib/main.dart
```

## Step 6: Create Environment Files

Create environment files for dev and prod with the collected configuration:

```bash
touch .env.dev
touch .env.prod
```

**Populate .env.dev** (based on backend type):

For **Custom Backend** or **Hybrid**:
```
API_BASE_URL=DEV_API_URL
API_KEY=your_dev_api_key_here
```

For **Firebase** (add these if using Firebase):
```
FIREBASE_API_KEY=your_firebase_api_key
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_APP_ID=your_app_id
```

For **Supabase** (add these if using Supabase):
```
SUPABASE_URL=SUPABASE_URL
SUPABASE_ANON_KEY=SUPABASE_ANON_KEY
```

**Populate .env.prod** (similar to dev, but with production values):

For **Custom Backend** or **Hybrid**:
```
API_BASE_URL=PROD_API_URL
API_KEY=your_prod_api_key_here
```

**Add to .gitignore**:
```bash
echo "
# Environment files
.env.dev
.env.prod
*.env

# Sensitive files
google-services.json
GoogleService-Info.plist
" >> .gitignore
```

**Create example files for reference**:
```bash
# Create .env.dev.example
cat > .env.dev.example << EOF
API_BASE_URL=https://dev-api.example.com
API_KEY=your_dev_api_key_here
EOF

# Create .env.prod.example
cat > .env.prod.example << EOF
API_BASE_URL=https://api.example.com
API_KEY=your_prod_api_key_here
EOF
```

## Step 7: Create Folder Structure

Create a comprehensive, production-ready folder structure:

```bash
# Core
mkdir -p lib/core/constants
mkdir -p lib/core/theme
mkdir -p lib/core/di
mkdir -p lib/core/utils
mkdir -p lib/core/extensions
mkdir -p lib/core/router
mkdir -p lib/core/errors
mkdir -p lib/core/services

# Only create network folders if using custom backend
if [[ "$BACKEND_TYPE" == "custom"* ]]; then
  mkdir -p lib/core/network/interceptors
  mkdir -p lib/core/network/api
fi

# Shared
mkdir -p lib/shared/widgets/buttons
mkdir -p lib/shared/widgets/text_fields
mkdir -p lib/shared/widgets/loading
mkdir -p lib/shared/widgets/errors
mkdir -p lib/shared/models

# Features (Using INITIAL_FEATURE name, e.g., "home")
mkdir -p lib/features/INITIAL_FEATURE/presentation/screens
mkdir -p lib/features/INITIAL_FEATURE/presentation/widgets
mkdir -p lib/features/INITIAL_FEATURE/data/repositories
mkdir -p lib/features/INITIAL_FEATURE/data/models
mkdir -p lib/features/INITIAL_FEATURE/domain/entities
mkdir -p lib/features/INITIAL_FEATURE/domain/repositories
mkdir -p lib/features/INITIAL_FEATURE/domain/usecases

# For Flutter Bloc
if [[ "$STATE_MANAGEMENT" == "flutter_bloc" ]]; then
  mkdir -p lib/features/INITIAL_FEATURE/presentation/bloc
fi

# For Riverpod
if [[ "$STATE_MANAGEMENT" == "riverpod" ]]; then
  mkdir -p lib/features/INITIAL_FEATURE/presentation/providers
fi

# Flavors
mkdir -p lib/flavors

# Assets
mkdir -p assets/images
mkdir -p assets/icons
mkdir -p assets/fonts
```

## Step 8: Create Core Files

Create all essential core files using templates from `templates/` folder:

### Core Configuration Files
- Use `templates/flavor_config.dart` for flavor configuration
- Use `templates/env_config.dart` for environment variables (customize based on backend type)
- Use `templates/app_constants.dart` for app constants

### Utility Files
- Use `templates/app_logger.dart` for logging
- Use `templates/session_manager.dart` for session/token management
- Use `templates/error_handler.dart` for error handling

### Error Files
- Use `templates/exceptions.dart` for custom exceptions
- Use `templates/failures.dart` for failure classes

### Theme Files
- Use `templates/app_colors.dart` for colors
- Use `templates/app_typography.dart` for typography
- Use `templates/app_theme.dart` for theme configuration

## Step 9: Create Network Layer (Only for Custom Backend)

If using custom backend, create network files:
- Use `templates/network_dio_client.dart` for Dio client setup
- Use `templates/api_service.dart` for API service

## Step 10: Create Router and Utilities

- Use `templates/go_router.dart` for router configuration

## Step 11: Create Shared Widgets

Create reusable widgets in `lib/shared/widgets/`:
- Custom buttons
- Text fields
- Loading indicators
- Error widgets

## Step 12: Create Dependency Injection Setup

- Use `templates/dependency_injection.dart` for DI setup with GetIt

## Step 13: Create Feature Example (INITIAL_FEATURE)

Create the example feature using templates:
- Use `templates/home_screen.dart` for the screen
- Use `templates/home_bloc.dart` for BLoC (or provider equivalent)
- Use `templates/home_event.dart` for events
- Use `templates/home_state.dart` for states
- Use `templates/home_repository.dart` for repository
- Use `templates/home_entity.dart` for entity

Replace "home" with the actual INITIAL_FEATURE name.

## Step 14: Create Main App Files

- Use `templates/app.dart` for root app widget
- Use `templates/main_dev.dart` for dev entry point
- Use `templates/main_prod.dart` for prod entry point

## Step 15: Configure pubspec.yaml

Use `templates/pubspec.yaml` as reference for dependencies. Ensure:
- `generate: true` is set for flutter_gen
- Assets are properly configured

Use `templates/pubspec_overrides.yaml` for flutter_gen configuration.

## Step 16: Run Code Generation

After creating all files, run code generation:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Step 17: Configure App Icons & Splash Screen (if enabled)

If SETUP_ICONS_SPLASH is true:

1. **Prepare Your Assets**
   - Place app icon (1024x1024 PNG) in project root as `app_icon.png`

2. **Generate Icons**
   ```bash
   flutter pub run flutter_launcher_icons
   ```

3. **Generate Splash Screens**
   ```bash
   flutter pub run flutter_native_splash:create
   ```

4. **Verify**
   - Test splash screen on both light and dark modes
   - Verify branding and colors match your design

## Step 18: Set Up Testing Infrastructure (if enabled)

If ENABLE_TESTING is true, see `references/testing-setup.md` for detailed instructions.

## Step 19: Configure Run/Launch Configurations

Create `.vscode/launch.json` for debugging:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter (dev)",
      "type": "dart",
      "request": "launch",
      "program": "lib/main_dev.dart",
      "args": ["--flavor", "dev"]
    },
    {
      "name": "Flutter (prod)",
      "type": "dart",
      "request": "launch",
      "program": "lib/main_prod.dart",
      "args": ["--flavor", "prod"]
    }
  ]
}
```

## Step 20: Run the App

Verify the project builds correctly:

```bash
# Build for Android
flutter build apk --flavor dev
flutter build apk --flavor prod

# Build for iOS
flutter build ios --simulator --flavor dev
flutter build ios --simulator --flavor prod

# Or run directly
flutter run --flavor dev
```

## Step 21: Git Initialization (if selected)

If INIT_GIT is true:

```bash
git init
git add .
git commit -m "Initial commit: Flutter project scaffold with clean architecture"
```

## Verification Checklist

After project creation, verify:
- [ ] Project builds successfully for Android/iOS
- [ ] Dev and prod flavors work correctly
- [ ] Environment variables are properly configured
- [ ] Code generation runs without errors
- [ ] Tests can be run (`flutter test`)
- [ ] App icons and splash screen are configured

---

# Integration Mode Workflow (Existing Project)

This section describes how to add scalable architecture to an existing Flutter project.

## Integration Step 1: Analyze Existing Project

Before adding components, analyze what already exists:

```bash
# Check existing structure
ls -la lib/
ls -la lib/core/ 2>/dev/null || echo "No core folder"
ls -la lib/features/ 2>/dev/null || echo "No features folder"
ls -la lib/shared/ 2>/dev/null || echo "No shared folder"

# Check main.dart
head -50 lib/main.dart
```

## Integration Step 2: Install Missing Dependencies

Based on `INTEGRATION_COMPONENTS` selection, install needed packages:

### Core Architecture (if selected):
```bash
flutter pub add go_router
flutter pub add get_it
flutter pub add injectable
flutter pub add equatable
flutter pub add freezed_annotation
flutter pub add json_annotation
flutter pub add google_fonts
flutter pub add flutter_svg
flutter pub add flutter_secure_storage
flutter pub add envied
flutter pub add shared_preferences
flutter pub add intl

flutter pub add --dev build_runner
flutter pub add --dev freezed
flutter pub add --dev json_serializable
flutter pub add --dev injectable_generator
flutter pub add --dev envied_generator
```

### Network Layer (if selected and using custom backend):
```bash
flutter pub add dio
flutter pub add pretty_dio_logger
```

### State Management (if adding flutter_bloc):
```bash
flutter pub add flutter_bloc
flutter pub add bloc
flutter pub add bloc_concurrency
flutter pub add --dev bloc_test
```

### Testing (if selected):
```bash
flutter pub add --dev mocktail
flutter pub add --dev golden_toolkit
```

## Integration Step 3: Create Missing Folder Structure

Create only the folders that don't exist:

```bash
# Core folders (if not present)
[ ! -d "lib/core/constants" ] && mkdir -p lib/core/constants
[ ! -d "lib/core/theme" ] && mkdir -p lib/core/theme
[ ! -d "lib/core/di" ] && mkdir -p lib/core/di
[ ! -d "lib/core/utils" ] && mkdir -p lib/core/utils
[ ! -d "lib/core/extensions" ] && mkdir -p lib/core/extensions
[ ! -d "lib/core/router" ] && mkdir -p lib/core/router
[ ! -d "lib/core/errors" ] && mkdir -p lib/core/errors
[ ! -d "lib/core/services" ] && mkdir -p lib/core/services

# Network (if selected)
if [[ "$INTEGRATION_COMPONENTS" == *"network"* ]]; then
  [ ! -d "lib/core/network/interceptors" ] && mkdir -p lib/core/network/interceptors
  [ ! -d "lib/core/network/api" ] && mkdir -p lib/core/network/api
fi

# Shared widgets (if selected)
[ ! -d "lib/shared/widgets" ] && mkdir -p lib/shared/widgets
[ ! -d "lib/shared/models" ] && mkdir -p lib/shared/models

# Features (always create for new feature)
FEATURE_PATH="lib/features/$INITIAL_FEATURE"
[ ! -d "$FEATURE_PATH/presentation/screens" ] && mkdir -p $FEATURE_PATH/presentation/screens
[ ! -d "$FEATURE_PATH/presentation/widgets" ] && mkdir -p $FEATURE_PATH/presentation/widgets
[ ! -d "$FEATURE_PATH/data/repositories" ] && mkdir -p $FEATURE_PATH/data/repositories
[ ! -d "$FEATURE_PATH/data/models" ] && mkdir -p $FEATURE_PATH/data/models
[ ! -d "$FEATURE_PATH/domain/entities" ] && mkdir -p $FEATURE_PATH/domain/entities
[ ! -d "$FEATURE_PATH/domain/repositories" ] && mkdir -p $FEATURE_PATH/domain/repositories
[ ! -d "$FEATURE_PATH/domain/usecases" ] && mkdir -p $FEATURE_PATH/domain/usecases

if [[ "$STATE_MANAGEMENT" == "flutter_bloc" ]]; then
  [ ! -d "$FEATURE_PATH/presentation/bloc" ] && mkdir -p $FEATURE_PATH/presentation/bloc
fi

if [[ "$STATE_MANAGEMENT" == "riverpod" ]]; then
  [ ! -d "$FEATURE_PATH/presentation/providers" ] && mkdir -p $FEATURE_PATH/presentation/providers
fi
```

## Integration Step 4: Create Core Files

Create only the core files that don't already exist:

### File Existence Check Function:
```bash
# Check if file exists before creating
create_if_missing() {
  local file=$1
  local content=$2
  if [ -f "$file" ]; then
    echo "Skipping $file (already exists)"
  else
    echo "Creating $file"
    echo "$content" > "$file"
  fi
}
```

### Core Configuration Files:
- `lib/core/config/flavor_config.dart` - Only if flavors not already set up
- `lib/core/config/env_config.dart` - Environment variables
- `lib/core/constants/app_constants.dart` - App constants

### Theme Files (if not present):
- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_typography.dart`
- `lib/core/theme/app_theme.dart`

### Error Files (if not present):
- `lib/core/errors/exceptions.dart`
- `lib/core/errors/failures.dart`

### Utility Files (if not present):
- `lib/core/utils/app_logger.dart`
- `lib/core/utils/error_handler.dart`
- `lib/core/utils/session_manager.dart`

### Router (if not present):
- `lib/core/router/app_router.dart`

### Dependency Injection (merge or create):
- `lib/core/di/injection.dart` - Create new or append to existing

## Integration Step 5: Create Network Layer (if selected)

Only create network files if using custom backend and they don't exist:

```bash
if [[ "$INTEGRATION_COMPONENTS" == *"network"* ]]; then
  [ ! -f "lib/core/network/dio_client.dart" ] && create network files
  [ ! -f "lib/core/network/api/api_service.dart" ] && create api service
fi
```

## Integration Step 6: Create New Feature Module

Create a new feature with clean architecture structure:

```bash
# Use templates from templates/ folder
# Replace "home" with INITIAL_FEATURE name
# Create:
# - lib/features/INITIAL_FEATURE/domain/entities/...
# - lib/features/INITIAL_FEATURE/domain/repositories/...
# - lib/features/INITIAL_FEATURE/data/models/...
# - lib/features/INITIAL_FEATURE/data/repositories/...
# - lib/features/INITIAL_FEATURE/presentation/screens/...
# - lib/features/INITIAL_FEATURE/presentation/bloc/ (or providers/)
```

## Integration Step 7: Update Main App

### Option A: Keep existing main.dart (Recommended)
Add initialization code to existing main.dart instead of replacing it:

```dart
// Add these imports to existing main.dart
import 'package:flutter_scalable_scaffold/core/di/injection.dart';
import 'package:flutter_scalable_scaffold/core/router/app_router.dart';

// Add to main() before runApp()
await configureDependencies(); // Initialize DI
final appRouter = AppRouter(); // Initialize router
```

### Option B: Create alternative entry point
Create `lib/main_scaffold.dart` that can be swapped in later:

```bash
# Create new entry point
cp templates/main_dev.dart lib/main_scaffold.dart
```

## Integration Step 8: Run Code Generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Integration Step 9: Verify Build

```bash
flutter build apk
# or
flutter build ios --simulator
```

## Integration Verification Checklist

After integration, verify:
- [ ] Project builds successfully
- [ ] New dependencies don't conflict with existing
- [ ] New feature module follows clean architecture
- [ ] Router works with existing navigation (if any)
- [ ] DI container properly initialized
- [ ] Tests can be run (`flutter test`)

## Handling Conflicts

### Strategy: Skip Existing Files
The integration mode uses a "skip existing" strategy:
- Never overwrite existing files
- Create new files only if they don't exist
- Merge folders by creating missing subdirectories

### Manual Review Required
After integration, manually review:
1. Any duplicate class/function names
2. Conflicting routing configurations
3. Duplicate dependency registrations
