import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

/// ID produk sekali bayar di Play Console yang membuka seluruh Materi Premium.
const idProdukBukaSemua = 'buka_semua';

enum HasilPembelian { berhasil, dibatalkan, gagal, tidakTersedia }

/// Pembelian lewat Google Play. Dibuat sebagai antarmuka agar bisa diganti
/// dengan versi palsu di test dan di versi web.
abstract class Toko {
  /// Dipanggil setiap kali Pembelian terkonfirmasi (baru atau dipulihkan).
  set onPembelianTerkonfirmasi(void Function() callback);

  Future<void> mulai();

  /// Harga dalam format lokal (mis. "Rp49.000"), bila tersedia.
  Future<String?> harga();

  Future<HasilPembelian> beli();

  /// Memulihkan Pembelian dari akun Google Orang Tua.
  Future<void> pulihkan();

  void tutup();
}

class TokoGooglePlay implements Toko {
  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _langganan;
  void Function()? _onTerkonfirmasi;
  ProductDetails? _produk;
  Completer<HasilPembelian>? _menunggu;

  @override
  set onPembelianTerkonfirmasi(void Function() callback) =>
      _onTerkonfirmasi = callback;

  @override
  Future<void> mulai() async {
    _langganan = _iap.purchaseStream.listen(_tanganiPembaruan);
  }

  Future<ProductDetails?> _ambilProduk() async {
    if (_produk != null) return _produk;
    if (!await _iap.isAvailable()) return null;
    final r = await _iap.queryProductDetails({idProdukBukaSemua});
    _produk = r.productDetails.isEmpty ? null : r.productDetails.first;
    return _produk;
  }

  @override
  Future<String?> harga() async => (await _ambilProduk())?.price;

  @override
  Future<HasilPembelian> beli() async {
    final produk = await _ambilProduk();
    if (produk == null) return HasilPembelian.tidakTersedia;
    _menunggu = Completer();
    final dimulai = await _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: produk),
    );
    if (!dimulai) {
      _menunggu = null;
      return HasilPembelian.gagal;
    }
    return _menunggu!.future;
  }

  @override
  Future<void> pulihkan() => _iap.restorePurchases();

  Future<void> _tanganiPembaruan(List<PurchaseDetails> daftar) async {
    for (final p in daftar) {
      if (p.productID != idProdukBukaSemua) continue;
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _onTerkonfirmasi?.call();
          _selesaikan(HasilPembelian.berhasil);
        case PurchaseStatus.canceled:
          _selesaikan(HasilPembelian.dibatalkan);
        case PurchaseStatus.error:
          _selesaikan(HasilPembelian.gagal);
        case PurchaseStatus.pending:
          break;
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  void _selesaikan(HasilPembelian h) {
    final c = _menunggu;
    _menunggu = null;
    if (c != null && !c.isCompleted) c.complete(h);
  }

  @override
  void tutup() => _langganan?.cancel();
}

/// Toko tanpa Google Play (web, test, pengembangan).
class TokoPalsu implements Toko {
  TokoPalsu({this.hasilBeli = HasilPembelian.tidakTersedia});

  HasilPembelian hasilBeli;
  void Function()? _onTerkonfirmasi;

  @override
  set onPembelianTerkonfirmasi(void Function() callback) =>
      _onTerkonfirmasi = callback;

  @override
  Future<void> mulai() async {}

  @override
  Future<String?> harga() async => null;

  @override
  Future<HasilPembelian> beli() async {
    if (hasilBeli == HasilPembelian.berhasil) _onTerkonfirmasi?.call();
    return hasilBeli;
  }

  @override
  Future<void> pulihkan() async {}

  @override
  void tutup() {}
}
