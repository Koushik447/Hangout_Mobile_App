lib/features/auth/
├── domain/
│   ├── entities/           # Pure Dart objects (Owner)
│   ├── repositories/       # Interfaces (Contracts)
│   └── usecases/           # Individual Business Actions
├── data/
│   ├── models/             # JSON Mappers (DTOs)
│   ├── repositories/       # Implementation of Domain Repos
│   └── datasources/        # Remote (Dio) & Local (Sqflite)
└── presentation/
├── providers/          # Riverpod State/ViewModels
└── screens/            # UI Flutter Widgets


############################################################################

Layer,File Path,Purpose
Domain,lib/features/auth/domain/entities/owner.dart,The blueprint of an Owner.
Domain,lib/features/auth/domain/repositories/auth_repository.dart,The interface/contract.
Data,lib/features/auth/data/models/owner_model.dart,JSON logic for the API.
Data,lib/features/auth/data/repositories/auth_repository_impl.dart,The actual logic using Dio.
Presentation,**lib/features/auth/presentation/providers/auth_controller.dart**,State management (Riverpod).
Presentation,lib/features/auth/presentation/screens/register_screen.dart,The UI widgets.