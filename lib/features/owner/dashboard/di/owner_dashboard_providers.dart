import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/api/api_client.dart';
import '../../../../../features/owner/dashboard/data/datasources/remote_datasource.dart';
import '../../../../../features/owner/dashboard/data/repos/owner_dashboard_repo_impl.dart';
import '../../../../../features/owner/dashboard/domain/i_repos/i_owner_dashboard_repo.dart';

final ownerDashboardRemoteDatasourceProvider = Provider<IOwnerDashboardRemoteDatasource>((ref) {
  return OwnerDashboardRemoteDatasource(ref.read(apiClientProvider));
});


final ownerRepositoryProvider = Provider<IOwnerDashboardRepo>((ref) {
  return OwnerDashboardRepoImpl(ref.read(ownerDashboardRemoteDatasourceProvider));
});