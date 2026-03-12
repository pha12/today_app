import 'package:flutter/material.dart';

import '../../data/api_service.dart';
import '../../state/app_state.dart';
import '../../utils/otp_service.dart';
import '../../utils/translations.dart';

class PaymentPage extends StatefulWidget {
  final int totalAmount;
  const PaymentPage({super.key, required this.totalAmount});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? selectedPaymentMethod;
  bool acceptedConditions = false;
  final passwordController = TextEditingController();
  final cardNumberController = TextEditingController();
  final expiryDateController = TextEditingController();
  final cvvController = TextEditingController();
  final phoneController = TextEditingController();
  bool obscurePassword = true;

  final List<PaymentMethod> bankCards = [
    PaymentMethod(
      id: 'visa',
      name: 'Visa',
      type: PaymentType.bankCard,
      logo: 'VISA',
      color: const Color(0xFF1A1F71),
    ),
    PaymentMethod(
      id: 'mastercard',
      name: 'MasterCard',
      type: PaymentType.bankCard,
      logo: 'MasterCard',
      color: const Color(0xFFEB001B),
    ),
  ];

  final List<PaymentMethod> mobileWallets = [
    PaymentMethod(
      id: 'wf',
      name: 'WF',
      type: PaymentType.mobileWallet,
      logo: 'WF',
      color: Colors.green,
    ),
    PaymentMethod(
      id: 'dhuhty',
      name: 'D-Huhty',
      type: PaymentType.mobileWallet,
      logo: 'DH',
      color: Colors.orange,
    ),
    PaymentMethod(
      id: 'lgluoy',
      name: 'L-Gluoy',
      type: PaymentType.mobileWallet,
      logo: 'LG',
      color: Colors.blue,
    ),
    PaymentMethod(
      id: 'dsib',
      name: 'DSIB BANK',
      type: PaymentType.mobileWallet,
      logo: 'DSIB',
      color: Colors.blue,
    ),
    PaymentMethod(
      id: 'saba',
      name: 'SABA',
      type: PaymentType.mobileWallet,
      logo: 'SABA',
      color: Colors.blue,
    ),
  ];

  @override
  void dispose() {
    passwordController.dispose();
    cardNumberController.dispose();
    expiryDateController.dispose();
    cvvController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  PaymentMethod? get selectedMethod {
    if (selectedPaymentMethod == null) return null;
    try {
      return bankCards.firstWhere((m) => m.id == selectedPaymentMethod);
    } catch (_) {
      try {
        return mobileWallets.firstWhere((m) => m.id == selectedPaymentMethod);
      } catch (_) {
        return null;
      }
    }
  }

  void _showPaymentForm() {
    if (selectedMethod == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  Text(
                    context.t.paymentInfo,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Conditions de paiement
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue[700]),
                              const SizedBox(width: 8),
                              Text(
                                context.t.paymentConditions,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            selectedMethod!.type == PaymentType.bankCard
                                ? context.t.cardConditions
                                : context.t.walletConditions.replaceAll('%s', selectedMethod!.name),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Checkbox accepter les conditions
                    CheckboxListTile(
                      value: acceptedConditions,
                      onChanged: (value) => setState(() => acceptedConditions = value ?? false),
                      title: Text(
                        context.t.acceptConditions,
                        style: const TextStyle(fontSize: 14),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Formulaire selon le type de paiement
                    if (selectedMethod!.type == PaymentType.bankCard) ...[
                      Text(
                        context.t.cardInfo,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: cardNumberController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.t.cardNumber,
                          hintText: context.t.cardNumberHint,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.credit_card),
                        ),
                        maxLength: 19,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: expiryDateController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: context.t.expiryDate,
                                hintText: context.t.expiryDateHint,
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.calendar_today),
                              ),
                              maxLength: 5,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: cvvController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: context.t.cvv,
                                hintText: context.t.cvvHint,
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.lock),
                              ),
                              maxLength: 3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: context.t.cardPassword,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => obscurePassword = !obscurePassword),
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        context.t.mobileWalletInfo,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: context.t.phoneNumber,
                          hintText: context.t.phoneHint,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.phone),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: context.t.walletPin.replaceAll('%s', selectedMethod!.name),
                          hintText: context.t.walletPinHint,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => obscurePassword = !obscurePassword),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                      ),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    // Bouton de confirmation
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: acceptedConditions &&
                                (selectedMethod!.type == PaymentType.bankCard
                                    ? cardNumberController.text.isNotEmpty &&
                                      expiryDateController.text.isNotEmpty &&
                                      cvvController.text.isNotEmpty &&
                                      passwordController.text.isNotEmpty
                                    : phoneController.text.isNotEmpty &&
                                      passwordController.text.isNotEmpty)
                            ? () {
                                Navigator.pop(context);
                                _requestPaymentWithOtpVerification();
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          context.t.confirmPayment,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestPaymentWithOtpVerification() async {
    final app = AppStateScope.of(context);
    final profile = app.profile;
    final email = (profile?.mail ?? '').trim();
    if (profile == null || email.isEmpty || !OtpService.isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.loginRequiredForPayment)),
      );
      return;
    }
    final otp = OtpService.generateOtp6();
    // Simuler envoi email : vérification paiement avec OTP
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    final verified = await _showPaymentOtpDialog(
      email: email,
      expectedOtp: otp,
      testHint: context.t.languageCode == 'fr'
          ? 'Pour test, code envoyé à $email : $otp'
          : 'For test, code sent to $email: $otp',
    );
    if (verified == true && mounted) _processPayment();
  }

  Future<bool?> _showPaymentOtpDialog({
    required String email,
    required String expectedOtp,
    String? testHint,
  }) async {
    final otpCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(context.t.otpCode),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.paymentOtpSentToEmail.replaceAll('%s', email),
                  style: const TextStyle(fontSize: 14),
                ),
                if (testHint != null) ...[
                  const SizedBox(height: 8),
                  Text(testHint, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
                const SizedBox(height: 16),
                Form(
                  key: formKey,
                  child: TextFormField(
                    controller: otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: context.t.otpCode,
                      hintText: context.t.otpHint,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return context.t.required;
                      if (v.trim().length != 6) return context.t.otpMustBe6Digits;
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.t.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                if (otpCtrl.text.trim() != expectedOtp) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.t.invalidOtp)),
                  );
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(context.t.verifyCode),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processPayment() async {
    final app = AppStateScope.of(context);
    final lines = app.cartLines;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Relation directe : commande en base (orders, order_items) puis paiement (payments, payment_items)
    final orderId = await ApiService.createOrder(
      clientId: app.profile?.id,
      clientTelephone: app.profile?.telephone,
      totalAmount: widget.totalAmount,
      lines: lines,
      paymentMethod: selectedMethod?.name,
    );

    if (orderId != null) {
      await ApiService.recordPayment(
        orderId: orderId,
        clientId: app.profile?.id,
        amount: widget.totalAmount,
        method: selectedMethod?.name ?? 'mobile',
        lines: lines,
      );
    }

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    Navigator.pop(context); // Fermer le loading

    if (orderId != null) {
      app.clearCart();
      await app.loadProductsAndCategoriesFromApi(); // Rafraîchir produits/catégories
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 32),
            const SizedBox(width: 8),
            Text(context.t.paymentSuccess),
          ],
        ),
        content: Text(
          context.t.paymentSuccessMessage
              .replaceAll('%d', widget.totalAmount.toString())
              .replaceAll('%s', selectedMethod?.name ?? (context.t.languageCode == 'fr' ? 'méthode sélectionnée' : 'selected method')),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Retour au panier
            },
            child: Text(context.t.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.t.payment,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Total à payer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF4CAF50)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.t.totalToPay,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${widget.totalAmount} Fr',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4CAF50),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // CARTES BANCAIRES
          Text(
            context.t.bankCards,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemCount: bankCards.length,
            itemBuilder: (context, index) {
              final method = bankCards[index];
              final isSelected = selectedPaymentMethod == method.id;
              return _PaymentCard(
                method: method,
                isSelected: isSelected,
                onTap: () => setState(() => selectedPaymentMethod = method.id),
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          // MOBILE WALLETS
          Text(
            context.t.mobileWallets,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemCount: mobileWallets.length,
            itemBuilder: (context, index) {
              final method = mobileWallets[index];
              final isSelected = selectedPaymentMethod == method.id;
              return _PaymentCard(
                method: method,
                isSelected: isSelected,
                onTap: () => setState(() => selectedPaymentMethod = method.id),
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          // Bouton de paiement
          ElevatedButton(
            onPressed: selectedPaymentMethod == null ? null : _showPaymentForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              context.t.payNow,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: method.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  method.logo,
                  style: TextStyle(
                    color: method.color,
                    fontWeight: FontWeight.bold,
                    fontSize: method.logo.length > 4 ? 10 : 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              method.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF4CAF50) : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (isSelected)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(
                  Icons.check_circle,
                  color: Color(0xFF4CAF50),
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum PaymentType {
  bankCard,
  mobileWallet,
}

class PaymentMethod {
  final String id;
  final String name;
  final PaymentType type;
  final String logo;
  final Color color;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.type,
    required this.logo,
    required this.color,
  });
}
