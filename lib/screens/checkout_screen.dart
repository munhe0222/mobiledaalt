// 10. Захиалга баталгаажуулах дэлгэц

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/qr_payment.dart';
import 'address_screen.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _phone = TextEditingController(text: app.currentUser?.phone ?? '');
  final _note = TextEditingController();
  String? _payment;
  bool _sending = false;

  final List<_PayOption> _payments = const [
    _PayOption('Бэлэн мөнгө', 'Хүргэлтийн үед бэлнээр төлнө', Icons.payments_outlined),
    _PayOption('Карт', 'Хүргэлтийн үед POS-оор төлнө', Icons.credit_card),
    _PayOption('QPay', 'Банкны аппаар QR уншуулна', Icons.qr_code_2),
    _PayOption('SocialPay', 'Голомт банкны SocialPay', Icons.account_balance_wallet_outlined),
  ];

  @override
  void dispose() {
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (app.address == null) {
      showMessage(context, 'Хүргэх хаягаа сонгоно уу');
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressScreen()));
      return;
    }
    if (_phone.text.length != 8) {
      showMessage(context, 'Холбоо барих утас 8 оронтой байна');
      return;
    }
    if (_payment == null) {
      showMessage(context, 'Төлбөрийн хэлбэрээ сонгоно уу');
      return;
    }
    // QPay, SocialPay бол эхлээд QR кодоор төлнө
    if (_payment == 'QPay' || _payment == 'SocialPay') {
      final paid = await showQrPayment(context, method: _payment!, amount: app.selectedTotal + app.deliveryFee);
      if (!mounted) return;
      if (!paid) {
        showMessage(context, 'Төлбөр төлөгдөөгүй тул захиалга илгээгдсэнгүй');
        return;
      }
    }
    setState(() => _sending = true);
    // Сервер рүү илгээж буй мэт 1 секунд хүлээнэ
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final order = app.placeOrder(phone: _phone.text, note: _note.text.trim(), payment: _payment!);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
    );
  }

  Widget _section(String title, IconData icon, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final items = app.selectedItems;
        final address = app.address;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: const Text('Захиалга баталгаажуулах'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---- Хаяг ----
              _section(
                'Хүргэх хаяг',
                Icons.location_on_outlined,
                InkWell(
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const AddressScreen())),
                  child: Row(
                    children: [
                      Expanded(
                        child: address == null
                            ? const Text('Хаяг сонгоогүй байна. Энд дарж сонгоно уу.',
                                style: TextStyle(color: AppColors.primary))
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(address.placeName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(address.detail, style: const TextStyle(color: AppColors.grey)),
                                ],
                              ),
                      ),
                      const Text('Өөрчлөх', style: TextStyle(color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
              // ---- Холбоо барих ----
              _section(
                'Холбоо барих',
                Icons.phone_outlined,
                Column(
                  children: [
                    TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Утасны дугаар',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _note,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Жолоочид өгөх тайлбар (заавал биш)',
                        hintText: 'Жишээ: Хаалганы код 1234#, 2-р давхарт',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              // ---- Төлбөр ----
              _section(
                'Төлбөрийн хэлбэр',
                Icons.account_balance_wallet_outlined,
                Column(
                  children: [
                    for (final p in _payments)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _payment == p.name ? AppColors.primary : const Color(0xFFE6E6E6),
                            width: _payment == p.name ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(p.icon, color: AppColors.primary),
                          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(p.subtitle, style: const TextStyle(fontSize: 12)),
                          trailing: Icon(
                            _payment == p.name ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: AppColors.primary,
                          ),
                          onTap: () => setState(() => _payment = p.name),
                        ),
                      ),
                  ],
                ),
              ),
              // ---- Захиалгын дүн ----
              _section(
                'Захиалгын жагсаалт',
                Icons.receipt_long_outlined,
                Column(
                  children: [
                    for (final item in items)
                      _row('${item.food.name} × ${item.quantity}', mnt(item.total)),
                    const Divider(),
                    _row('Хоолны үнэ', mnt(app.selectedTotal)),
                    _row('Хүргэлт', mnt(app.deliveryFee)),
                    const Divider(),
                    _row('Нийт төлөх', mnt(app.selectedTotal + app.deliveryFee), bold: true),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _sending || items.isEmpty ? null : _submit,
                  child: _sending
                      ? const SizedBox(
                          width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Захиалга баталгаажуулах · ${mnt(app.selectedTotal + app.deliveryFee)}',
                          style: const TextStyle(fontSize: 15)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(String a, String b, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 17 : 14,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: bold ? AppColors.primary : AppColors.text,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(a, style: bold ? style.copyWith(color: AppColors.text) : style)),
          Text(b, style: style),
        ],
      ),
    );
  }
}

class _PayOption {
  final String name;
  final String subtitle;
  final IconData icon;

  const _PayOption(this.name, this.subtitle, this.icon);
}
