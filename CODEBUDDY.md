# CODEBUDDY.md

This file provides essential information for CodeBuddy Code instances working with this HarmonyOS/OpenHarmony family item management application.

## Development Commands

### Build Commands
```bash
# Clean build
hvigorw clean

# Build debug version
hvigorw assembleHap --mode debug

# Build release version  
hvigorw assembleHap --mode release

# View available build tasks
hvigorw tasks
```

### Testing Commands
```bash
# Run unit tests
hvigorw test

# Run specific test file
hvigorw test --testFile entry/src/test/List.test.ets

# Run integration tests (Hypium framework)
hvigorw ohosTest

# Run Node.js E2E tests
node run-e2e-tests.js

# Run API connection tests
node harmonyos_api_test.js
```

### Device Deployment
```bash
# List connected devices
hdc devices

# Install HAP to device
hdc install entry/build/default/outputs/default/entry-default-signed.hap

# Launch application
hdc shell aa start -a com.example.tunba.EntryAbility -b com.example.tunba
```

## Code Architecture

### Project Structure
- **Main source**: `entry/src/main/ets/` (ArkTS/ETS files)
- **Tests**: `entry/src/test/` (unit) and `entry/src/ohosTest/` (integration)
- **Node E2E tests**: Root directory (`*test.js` files)
- **Build outputs**: `entry/build/default/outputs/default/` (HAP files)

### Core Modules

#### State Management (`store/`)
- `AuthStore.ets` - Authentication state and user session management
- `ItemStore.ets` - Item data management and CRUD operations

#### Services (`services/`)
- `ApiService.ets` - Core HTTP client for backend API calls
- `AuthAPIService.ets` - Authentication-specific API endpoints
- `AIRecognitionService.ets` - AI-powered item recognition
- `StorageService.ets` - Local data persistence
- `StatisticsService.ets` - Usage analytics and reporting

#### Data Models (`models/`)
- `ItemModel.ets` - Core data structures (Item, ItemStatus, User, UsageRecord)
- `ApiModels.ets` - API request/response types

#### Pages (`pages/`)
- `Index.ets` - Main dashboard with statistics and item overview
- `ItemList.ets` - Item browsing and filtering
- `AddItem.ets`/`EditItem.ets` - Item management forms
- `Login.ets`/`Register.ets` - Authentication flows

### Key Configuration
- **API Configuration**: `services/APIConfig.ets` - Switch between production/development endpoints
- **Build Configuration**: `build-profile.json5` - SDK versions and build modes
- **Dependencies**: `oh-package.json5` - HarmonyOS package management

### Authentication Flow
Authentication state is managed through `AuthStore` with tokens persisted via `StorageService` using keys: `auth_token`, `refresh_token`, `user_info`.

### API Integration
Base API URL: `https://t.3i0.cn` - Handles item CRUD, user authentication, usage tracking, and data synchronization.

## Development Environment
- **IDE**: DevEco Studio 4.0+
- **SDK**: OpenHarmony SDK 5.0.0(12)
- **Runtime**: Node.js (for hvigor build tools and E2E tests)
- **Language**: ArkTS/ETS
- **Test Framework**: Hypium (HarmonyOS), Node.js (E2E)

## Important Notes
- Never modify `local.properties` (local configuration)
- Follow security rules in `code-linter.json5` (no unsafe crypto algorithms)
- Use 2-space indentation, PascalCase for components, camelCase for methods
- Test files use `.test.ets` extension for Hypium tests
- E2E test reports are saved to `test-results/` directory