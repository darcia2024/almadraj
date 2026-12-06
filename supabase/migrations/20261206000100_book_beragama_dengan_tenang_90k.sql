-- Harga buku "Beragama Dengan Tenang" jadi Rp90.000 (promo PO Rp75.000 selesai). Aman dijalankan ulang.
update public.books
set price = 90000,
    original_price = null,
    order_steps = array_replace(order_steps,
      'Lakukan pembayaran harga promo Pre-Order (Rp75.000)',
      'Lakukan pembayaran harga Pre-Order (Rp90.000)'),
    key_features = array_remove(key_features, 'Harga promo spesial pre-order Rp75.000 (hemat Rp15.000)'),
    whatsapp_message = replace(whatsapp_message, 'Rp75.000', 'Rp90.000'),
    updated_at = now()
where slug = 'beragama-dengan-tenang';

-- Cek: price harus 90000 dan original_price kosong.
select title, price, original_price, order_steps, key_features, whatsapp_message
from public.books
where slug = 'beragama-dengan-tenang';
