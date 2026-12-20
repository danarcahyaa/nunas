import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nunas/core/theme/app_theme.dart';
import 'package:nunas/data.dart';
import 'package:nunas/features/inventory/screens/barang_page.dart';
import 'package:nunas/main.dart';

class _FakeAuthRepository implements AuthRepository {
  AppAuthUser? _user;
  final _controller = StreamController<AppAuthUser?>.broadcast();
  bool failNext = false;

  _FakeAuthRepository({AppAuthUser? initialUser}) : _user = initialUser;

  @override
  AppAuthUser? get currentUser => _user;

  @override
  Stream<AppAuthUser?> watchAuthChanges() => _controller.stream;

  @override
  Future<AppAuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (failNext) {
      failNext = false;
      throw Exception('Email atau password salah');
    }
    _user = AppAuthUser(id: 'user-1', email: email.trim());
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppAuthUser> register({
    required String email,
    required String password,
  }) async {
    if (failNext) {
      failNext = false;
      throw Exception('Email sudah terdaftar');
    }
    _user = AppAuthUser(id: 'user-2', email: email.trim());
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

final _sampleItems = [
  const Item(
    id: '1',
    name: 'Gula Pasir 1kg',
    unit: 'pcs',
    sell: 1500,
    minStock: 5,
    stock: 10,
    cost: 1100,
    barcode: '8990001',
  ),
  const Item(
    id: '2',
    name: 'Kopi Sachet',
    unit: 'pcs',
    sell: 2000,
    minStock: 5,
    stock: 3,
    cost: 1500,
    barcode: '8990002',
  ),
];

final _sampleSales = [
  {
    'qty': 5,
    'sell_price': 1500,
    'cost': 1100,
    'profit': 2000,
    'created_at': DateTime.now().toUtc().toIso8601String(),
    'items': {'name': 'Gula Pasir 1kg'},
  },
];

Widget _wrapApp({
  String initialLocation = '/',
  _FakeAuthRepository? authRepo,
  bool loggedInByDefault = true,
  List<Item>? items,
  List<Map<String, dynamic>>? sales,
  Future<List<Item>> Function()? itemsLoader,
  Size surfaceSize = const Size(390, 844),
  double textScale = 1.0,
}) {
  final repo =
      authRepo ??
      _FakeAuthRepository(
        initialUser: loggedInByDefault
            ? const AppAuthUser(id: 'user-1', email: 'toko@nunas.app')
            : null,
      );
  return ProviderScope(
    key: UniqueKey(),
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      itemsProvider.overrideWith((ref) async {
        final user = ref.watch(authUserProvider);
        if (user == null) return const [];
        if (itemsLoader != null) return itemsLoader();
        return items ?? _sampleItems;
      }),
      reportProvider.overrideWith((ref, day) async {
        final user = ref.watch(authUserProvider);
        if (user == null) return const [];
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        if (day == today) return sales ?? _sampleSales;
        return const [];
      }),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: surfaceSize,
        textScaler: TextScaler.linear(textScale),
      ),
      child: NunasApp(initialLocation: initialLocation),
    ),
  );
}

void main() {
  testWidgets(
    'Redirect ke halaman login saat belum masuk, lalu register & logout bekerja',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fakeAuth = _FakeAuthRepository();
      await tester.pumpWidget(_wrapApp(authRepo: fakeAuth));
      await tester.pumpAndSettle();

      // Belum login -> diarahkan ke AuthPage
      expect(find.text('Masuk ke Toko'), findsOneWidget);

      // Validasi email dan password
      await tester.tap(find.text('Masuk ke Toko'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);

      // Pindah ke tab Daftar dan daftar langsung tanpa konfirmasi email
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Buat Akun'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Email'),
        'baru@nunas.app',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'rahasia123',
      );
      await tester.tap(find.text('Buat Akun'));
      await tester.pumpAndSettle();

      // Setelah register berhasil -> langsung masuk ke Beranda dengan email akun
      expect(find.text('baru@nunas.app'), findsOneWidget);
      expect(find.text('Mulai Penjualan'), findsOneWidget);

      // Buka sheet akun dan keluar
      await tester.tap(find.text('baru@nunas.app'));
      await tester.pumpAndSettle();
      expect(find.text('Akun Toko'), findsOneWidget);

      await tester.tap(find.text('Keluar dari Akun'));
      await tester.pumpAndSettle();

      // Kembali ke halaman AuthPage
      expect(find.text('Masuk ke Toko'), findsOneWidget);
    },
  );

  testWidgets(
    'Beranda menampilkan tema Editorial Dark Mode dan laba hari ini',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapApp());
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppColors.canvas);
      expect(find.text('toko@nunas.app'), findsOneWidget);
      expect(find.text('Rp2.000'), findsOneWidget);
      expect(find.text('Mulai Penjualan'), findsOneWidget);
      expect(find.text('Kopi Sachet'), findsOneWidget);
    },
  );

  testWidgets(
    'Loading dan error state menyediakan skeleton serta tombol coba lagi',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final completer = Completer<List<Item>>();
      await tester.pumpWidget(_wrapApp(itemsLoader: () => completer.future));
      await tester.pump();
      expect(find.text('Mulai Penjualan'), findsOneWidget);
      completer.complete(_sampleItems);
      await tester.pumpAndSettle();

      var shouldFail = true;
      await tester.pumpWidget(
        _wrapApp(
          initialLocation: '/barang',
          itemsLoader: () async {
            if (shouldFail) throw Exception('Koneksi terputus');
            return _sampleItems;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Data belum dapat dimuat'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text('Gula Pasir 1kg'), findsOneWidget);
    },
  );

  testWidgets(
    'BottomSheet tampil di atas bottom navbar dan tombol Batal dapat ditekan',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapApp(initialLocation: '/barang'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tambah Barang'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Barang Baru'), findsOneWidget);
      final cancelFinder = find.text('Batal').hitTestable();
      expect(cancelFinder, findsOneWidget);

      await tester.tap(cancelFinder);
      await tester.pumpAndSettle();
      expect(find.text('Tambah Barang Baru'), findsNothing);
    },
  );

  testWidgets('Perpindahan tab bottom navbar menggeser horizontal kanan-kiri', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapApp(initialLocation: '/'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Barang'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final barangOffset = tester.getTopLeft(find.byType(BarangPage));
    expect(barangOffset.dx, greaterThan(0));
    expect(barangOffset.dy, equals(0));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Beranda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final transitions = tester
        .widgetList<SlideTransition>(find.byType(SlideTransition))
        .toList();
    expect(transitions, isNotEmpty);
    for (final t in transitions) {
      expect(t.position.value.dy, equals(0));
    }
    await tester.pumpAndSettle();
  });

  testWidgets(
    'BarangPage filter, pencarian, dan validasi sheet Tambah Barang',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapApp(initialLocation: '/barang'));
      await tester.pumpAndSettle();

      expect(find.text('Gula Pasir 1kg'), findsOneWidget);
      expect(find.text('Kopi Sachet'), findsOneWidget);

      await tester.tap(find.text('Stok Rendah'));
      await tester.pumpAndSettle();
      expect(find.text('Gula Pasir 1kg'), findsNothing);
      expect(find.text('Kopi Sachet'), findsOneWidget);

      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Cari nama barang atau barcode'),
        'Gula',
      );
      await tester.pumpAndSettle();
      expect(find.text('Gula Pasir 1kg'), findsOneWidget);
      expect(find.text('Kopi Sachet'), findsNothing);

      await tester.tap(find.text('Tambah Barang'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Barang Baru'), findsOneWidget);
    expect(
      find.widgetWithText(TextField, 'Stok awal'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(TextField, 'Harga beli / modal (Rp)'),
      findsOneWidget,
    );

    await tester.tap(find.text('Tambah Barang').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Nama barang, satuan, dan harga jual wajib diisi valid.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama barang'),
      'Teh Celup',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Harga jual (Rp)'),
      '5000',
    );
    await tester.tap(find.text('Tambah Barang').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Stok awal wajib diisi lebih dari 0.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Stok awal'),
      '10',
    );
    await tester.tap(find.text('Tambah Barang').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Isi harga beli / modal untuk stok awal.'),
      findsOneWidget,
    );
  });

  testWidgets('RestockPage menghitung pratinjau HPP baru secara real-time', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapApp(initialLocation: '/restock?id=1'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Jumlah beli (pcs)'),
      '10',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Harga beli per satuan (Rp)'),
      '1300',
    );
    await tester.pumpAndSettle();

    expect(find.text('Rp1.200'), findsOneWidget);
  });

  testWidgets('KasirPage hitung estimasi laba dan blokir stok kurang', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapApp(initialLocation: '/kasir'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Kopi Sachet').last);
    await tester.pumpAndSettle();

    final plusBtn = find.byTooltip('Tambah jumlah');
    await tester.tap(plusBtn);
    await tester.pumpAndSettle();
    await tester.tap(plusBtn);
    await tester.pumpAndSettle();
    await tester.tap(plusBtn);
    await tester.pumpAndSettle();

    expect(
      find.text('Stok tidak mencukupi. Tersisa 3 item (Kopi Sachet).'),
      findsOneWidget,
    );

    final payBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Selesaikan Penjualan'),
    );
    expect(payBtn.onPressed, isNull);
  });

  testWidgets('LaporanPage tab Ringkasan dan Riwayat bekerja tanpa error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapApp(initialLocation: '/laporan'));
    await tester.pumpAndSettle();

    expect(find.text('Total Transaksi'), findsOneWidget);
    expect(find.text('Tren Laba per Transaksi'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Gula Pasir 1kg × 5'), findsOneWidget);
  });

  testWidgets(
    'Responsif di ponsel sempit, tablet, desktop, dan textScale 1.3x',
    (tester) async {
      final sizes = [
        const Size(360, 740),
        const Size(390, 844),
        const Size(768, 1024),
        const Size(1280, 800),
      ];
      final routes = ['/', '/barang', '/kasir', '/restock?id=1', '/laporan'];

      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(
          _wrapApp(
            initialLocation: '/auth',
            loggedInByDefault: false,
            surfaceSize: size,
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow pada $size route /auth',
        );

        for (final route in routes) {
          await tester.pumpWidget(
            _wrapApp(initialLocation: route, surfaceSize: size, textScale: 1.3),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow pada $size route $route',
          );
        }
      }
      tester.view.reset();
    },
  );
}
