import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/features/home/screens/home_screen.dart';
import 'package:sketchoo/features/notifications/models/notification_item.dart';
import 'package:sketchoo/features/notifications/screens/notifications_screen.dart';

void main() {
  final refDate = DateTime(2026, 12, 6);

  List<NotificationItem> sampleItems() => [
    NotificationItem(
      id: 'n1',
      title: 'Misi Baru',
      message: 'Ayo gambar apel merah hari ini!',
      timeLabel: '10:30',
      date: DateTime(2026, 12, 6),
      category: NotificationCategory.mission,
    ),
    NotificationItem(
      id: 'n2',
      title: 'Badge Terbuka',
      message: 'Kamu dapat badge Pelukis Cilik!',
      timeLabel: '15:00',
      date: DateTime(2026, 12, 5),
      category: NotificationCategory.badge,
      isRead: true,
    ),
    NotificationItem(
      id: 'n3',
      title: 'Cerita Siap',
      message: 'Ceritamu sudah selesai dibuat.',
      timeLabel: '09:00',
      date: DateTime(2026, 12, 3),
      category: NotificationCategory.story,
      isRead: true,
    ),
  ];

  testWidgets('mengelompokkan notifikasi per tanggal dan mendukung hapus satuan', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsScreen(
          initialNotifications: sampleItems(),
          referenceDate: refDate,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Hari Ini'), findsOneWidget);
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text('3 Des 2026'), findsOneWidget);

    expect(find.text('Misi Baru'), findsOneWidget);
    expect(find.text('Badge Terbuka'), findsOneWidget);
    expect(find.text('Cerita Siap'), findsOneWidget);

    // Hapus satu item lewat tombol sampah
    await tester.tap(find.byKey(const Key('notification_delete_n1')));
    await tester.pumpAndSettle();

    expect(find.text('Misi Baru'), findsNothing);
    expect(find.text('Hari Ini'), findsNothing);
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text('Badge Terbuka'), findsOneWidget);
  });

  testWidgets('hapus semua notifikasi lewat tombol sampah di header menampilkan empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsScreen(
          initialNotifications: sampleItems(),
          referenceDate: refDate,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notifications_clear_all_button')));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Semua Notifikasi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notifications_confirm_clear_all')));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada notifikasi'), findsOneWidget);
    expect(
      find.byKey(const Key('notifications_empty_back_button')),
      findsOneWidget,
    );
  });

  testWidgets('menampilkan empty state jika tidak ada notifikasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NotificationsScreen(initialNotifications: []),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada notifikasi'), findsOneWidget);
    expect(find.byKey(const Key('notifications_clear_all_button')), findsNothing);
  });

  testWidgets('aman di HP landscape 844x390 dan tablet 1024x768 tanpa overflow', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(844, 390), const Size(1024, 768)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          home: NotificationsScreen(
            initialNotifications: sampleItems(),
            referenceDate: refDate,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('tap tombol lonceng di HomeScreen membuka halaman Notifikasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          AppRoutes.notifications: (_) => const NotificationsScreen(),
        },
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_notification_button')));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
  });
}
