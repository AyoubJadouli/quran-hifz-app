et -euo pipefail

echo "Creating correct directory structure..."

# Docs
mkdir -p docs/api docs/development

# Memory bank
mkdir -p memory-bank/features

# Packages
mkdir -p packages/quran_data/lib/src/{models,data,services}
mkdir -p packages/audio_core/lib/src/{models,interfaces}

# Services (API)
mkdir -p services/api/src/api/v1
mkdir -p services/api/src/{core,models,schemas,services,utils}
mkdir -p services/api/tests/{unit,integration}
mkdir -p services/api/alembic/versions

# Apps/Mobile (Flutter)
# lib/core
mkdir -p apps/mobile/lib/core/audio
mkdir -p apps/mobile/lib/core/storage/database/{daos,migrations}
mkdir -p apps/mobile/lib/core/storage/repositories
mkdir -p apps/mobile/lib/core/{network,di,utils}

# lib/domain
mkdir -p apps/mobile/lib/domain/{entities,value_objects,repositories,failures}
mkdir -p apps/mobile/lib/domain/services/{chunking,srs,analytics,audio_processing}

# lib/application
mkdir -p apps/mobile/lib/application/audio/{providers,use_cases}
mkdir -p apps/mobile/lib/application/chunking/{providers,use_cases}
mkdir -p apps/mobile/lib/application/progress/{providers,use_cases}
mkdir -p apps/mobile/lib/application/sync/{providers,use_cases}

# lib/presentation
mkdir -p apps/mobile/lib/presentation/{theme,routes}
mkdir -p apps/mobile/lib/presentation/widgets/{audio,quran,common}
mkdir -p apps/mobile/lib/presentation/screens/home/widgets
mkdir -p apps/mobile/lib/presentation/screens/recording/widgets
mkdir -p apps/mobile/lib/presentation/screens/playback/widgets
mkdir -p apps/mobile/lib/presentation/screens/settings/widgets
mkdir -p apps/mobile/lib/presentation/screens/progress/widgets

# Android/iOS/Test
mkdir -p apps/mobile/android/app/src/main/kotlin/com/quranahifz/{playback,recording,effects}
mkdir -p apps/mobile/android/app/src/main/res
mkdir -p apps/mobile/ios/Runner/Swift/{Playback,Recording,Effects}
mkdir -p apps/mobile/ios/Runner/Resources
mkdir -p apps/mobile/test/{widget,integration}
mkdir -p apps/mobile/test/unit/{domain,application}

echo "Adding .gitkeep to ensure directories are tracked..."
# Add .gitkeep files to all newly created leaf dirs (skip if already exists)
find docs/api docs/development memory-bank/features \
     packages/quran_data/lib/src/models packages/quran_data/lib/src/data packages/quran_data/lib/src/services \
     packages/audio_core/lib/src/models packages/audio_core/lib/src/interfaces \
     services/api/src/api/v1 services/api/src/core services/api/src/models services/api/src/schemas services/api/src/services services/api/src/utils \
     services/api/tests/unit services/api/tests/integration services/api/alembic/versions \
     apps/mobile/lib/core/audio apps/mobile/lib/core/storage/database/daos apps/mobile/lib/core/storage/database/migrations \
     apps/mobile/lib/core/storage/repositories apps/mobile/lib/core/network apps/mobile/lib/core/di apps/mobile/lib/core/utils \
     apps/mobile/lib/domain/entities apps/mobile/lib/domain/value_objects apps/mobile/lib/domain/repositories apps/mobile/lib/domain/services/chunking \
     apps/mobile/lib/domain/services/srs apps/mobile/lib/domain/services/analytics apps/mobile/lib/domain/services/audio_processing apps/mobile/lib/domain/failures \
     apps/mobile/lib/application/audio/providers apps/mobile/lib/application/audio/use_cases \
     apps/mobile/lib/application/chunking/providers apps/mobile/lib/application/chunking/use_cases \
     apps/mobile/lib/application/progress/providers apps/mobile/lib/application/progress/use_cases \
     apps/mobile/lib/application/sync/providers apps/mobile/lib/application/sync/use_cases \
     apps/mobile/lib/presentation/theme apps/mobile/lib/presentation/routes \
     apps/mobile/lib/presentation/widgets/audio apps/mobile/lib/presentation/widgets/quran apps/mobile/lib/presentation/widgets/common \
     apps/mobile/lib/presentation/screens/home/widgets apps/mobile/lib/presentation/screens/recording/widgets \
     apps/mobile/lib/presentation/screens/playback/widgets apps/mobile/lib/presentation/screens/settings/widgets \
     apps/mobile/lib/presentation/screens/progress/widgets \
     apps/mobile/android/app/src/main/kotlin/com/quranahifz/playback apps/mobile/android/app/src/main/kotlin/com/quranahifz/recording apps/mobile/android/app/src/main/kotlin/com/quranahifz/effects \
     apps/mobile/android/app/src/main/res \
     apps/mobile/ios/Runner/Swift/Playback apps/mobile/ios/Runner/Swift/Recording apps/mobile/ios/Runner/Swift/Effects \
     apps/mobile/ios/Runner/Resources \
     apps/mobile/test/unit/domain apps/mobile/test/unit/application apps/mobile/test/widget apps/mobile/test/integration \
     -type d -print0 | while IFS= read -r -d '' d; do
       [ -f "$d/.gitkeep" ] || printf '' > "$d/.gitkeep"
     done

echo "Cleaning up malformed brace-named directories..."
# Remove any directories whose names contain '{' or '}' (these are the malformed ones)
find . -type d \( -name '*{*' -o -name '*}*' \) -print | sort -r | while read -r d; do
  # Safety: ensure we are not removing the repo root or any standard dirs
  if [ "$d" != "." ]; then
    rm -rf "$d"
  fi
done

echo "Done. Current directory tree:"
find . -type d -maxdepth 5 | sort
