import 'package:flutter/material.dart';

import '../models/missions_layout_data.dart';
import 'missions_state_views.dart';

/// Menampilkan status loading / gagal / kosong halaman Misi.
///
/// Dipakai oleh layout portrait dan landscape agar pesan serta aksinya sama.
class MissionsStatusView extends StatelessWidget {
  const MissionsStatusView({
    super.key,
    required this.data,
    required this.onRetry,
  });

  final MissionsLayoutData data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (data.loading) return const MissionsLoadingView();

    final failure = data.failure;
    if (failure != null) {
      return MissionsErrorView(
        failure: failure,
        isSessionExpired: data.sessionExpired,
        onRetry: onRetry,
      );
    }

    return const MissionsEmptyView();
  }
}
