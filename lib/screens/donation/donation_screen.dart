import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../models/program_model.dart';
import '../../core/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class DonationScreen extends StatefulWidget {
  final ProgramModel? program;
  final double? initialAmount;

  const DonationScreen({super.key, this.program, this.initialAmount});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  int _currentStep = 1; // 1: Form, 2: Payment, 3: Instructions, 4: Success
  bool _isAnonymous = false;
  String _selectedPaymentMethod = '';
  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _messageController = TextEditingController();
  final _nominalController = TextEditingController();
  
  Timer? _timer;
  int _secondsRemaining = 24 * 3600; // 24 jam

  @override
  void initState() {
    super.initState();
  }

  int _getDonationAmount() {
    String cleanText = _nominalController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleanText) ?? 0;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  String _formatDuration(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep > 1 && _currentStep < 4) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildCurrentStep(),
      ),
      bottomNavigationBar: _buildBottomAction(),
    );
  }

  String _getAppBarTitle() {
    switch (_currentStep) {
      case 1: return 'Konfirmasi Donasi';
      case 2: return 'Metode Pembayaran';
      case 3: return 'Instruksi Bayar';
      case 4: return 'Donasi Berhasil';
      default: return 'Donasi';
    }
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 1: return _buildCheckoutForm();
      case 2: return _buildPaymentMethods();
      case 3: return _buildPaymentInstructions();
      case 4: return _buildFinalStatus();
      default: return const SizedBox();
    }
  }

  // --- STEP 1: CHECKOUT FORM ---
  Widget _buildCheckoutForm() {
    return SingleChildScrollView(
      key: const ValueKey(1),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProgramSummary(),
          const SizedBox(height: 32),
          const Text('Data Diri Donatur', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildTextField('Nama Lengkap', _nameController, Icons.person_outline),
          const SizedBox(height: 16),
          _buildTextField('Email / WhatsApp', _whatsappController, Icons.contact_mail_outlined),
          const SizedBox(height: 16),
          _buildTextField('Nominal Donasi (Rp)', _nominalController, Icons.payments_outlined, isNumber: true),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sembunyikan nama saya (Hamba Allah)', style: TextStyle(fontSize: 13)),
              Switch(
                value: _isAnonymous,
                onChanged: (v) => setState(() => _isAnonymous = v),
                activeColor: Theme.of(context).primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildTextField('Pesan / Doa (Opsional)', _messageController, Icons.chat_bubble_outline, maxLines: 3),
        ],
      ),
    );
  }

  Widget _buildProgramSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.premiumShadowDecoration(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Batasan ukuran Gambar agar tidak Overflow
          SizedBox(
            width: 80,
            height: 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: widget.program?.imageUrl != null && widget.program!.imageUrl.isNotEmpty
                  ? Image.network(
                      widget.program!.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // Pencegah ImageCodecException
                        return _buildPlaceholderIcon();
                      },
                    )
                  : _buildPlaceholderIcon(),
            ),
          ),
          const SizedBox(width: 16),
          // Menggunakan Expanded agar kolom teks tidak menabrak batas layar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.program?.title ?? 'Donasi Umum Sosial',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      width: 70,
      height: 70,
      color: Colors.green[50],
      child: Icon(Icons.volunteer_activism, color: Theme.of(context).primaryColor, size: 30),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1, bool isNumber = false}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumber ? [CurrencyInputFormatter()] : [],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  // --- STEP 2: PAYMENT METHODS ---
  Widget _buildPaymentMethods() {
    return SingleChildScrollView(
      key: const ValueKey(2),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('E-Wallet'),
          _paymentTile('GoPay', 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Gopay_logo.svg/512px-Gopay_logo.svg.png'),
          _paymentTile('OVO', 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/eb/Logo_ovo_purple.svg/512px-Logo_ovo_purple.svg.png'),
          _paymentTile('Dana', 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/72/Logo_dana_blue.svg/512px-Logo_dana_blue.svg.png'),
          const SizedBox(height: 24),
          _buildSectionTitle('Virtual Account Bank'),
          _paymentTile('BSI Virtual Account', 'https://upload.wikimedia.org/wikipedia/id/thumb/a/a0/Bank_Syariah_Indonesia_logo.svg/512px-Bank_Syariah_Indonesia_logo.svg.png'),
          _paymentTile('BCA Virtual Account', 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5c/Bank_Central_Asia.svg/512px-Bank_Central_Asia.svg.png'),
          _paymentTile('Mandiri Virtual Account', 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ad/Bank_Mandiri_logo_2016.svg/512px-Bank_Mandiri_logo_2016.svg.png'),
          const SizedBox(height: 24),
          _buildSectionTitle('Lainnya'),
          _paymentTile('QRIS (Modern & Cepat)', 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a2/Logo_QRIS.svg/512px-Logo_QRIS.svg.png'),
          const SizedBox(height: 32),
          _buildCostSummary(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }

  Widget _paymentTile(String name, String logoUrl) {
    bool isSelected = _selectedPaymentMethod == name;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = name),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Colors.transparent, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 24,
              child: Image.network(
                logoUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(Icons.payment, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 16),
            Text(name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            const Spacer(),
            if (isSelected) Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.blueGrey[50], borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _summaryRow('Donasi', 'Rp ${_getDonationAmount()}'),
          const SizedBox(height: 8),
          _summaryRow('Biaya Admin', 'Gratis', isGreen: true),
          const Divider(height: 24),
          _summaryRow('Total Pembayaran', 'Rp ${_getDonationAmount()}', isBold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isGreen = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        Text(value, style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: isGreen ? Colors.green : (isBold ? Colors.black : Colors.black87),
          fontSize: isBold ? 16 : 13,
        )),
      ],
    );
  }

  // --- STEP 3: PAYMENT INSTRUCTIONS ---
  Widget _buildPaymentInstructions() {
    return SingleChildScrollView(
      key: const ValueKey(3),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.premiumShadowDecoration(context),
            child: Column(
              children: [
                const Text('Batas Waktu Pembayaran', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 8),
                Text(_formatDuration(_secondsRemaining), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                const Divider(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedPaymentMethod, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Icon(Icons.account_balance, color: Colors.blue, size: 32),
                  ],
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Nomor Virtual Account', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '8800112233445566', 
                        style: TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.bold, 
                          letterSpacing: 1.0
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: '8800112233445566'));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor VA disalin!')));
                      },
                      child: const Text('SALIN', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const Divider(height: 32),
                _summaryRow('Total Tagihan', 'Rp ${_getDonationAmount()}', isBold: true),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Cara Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          _buildInstructionStep('1', 'Buka aplikasi Mobile Banking Anda.'),
          _buildInstructionStep('2', 'Pilih menu "Transfer" lalu pilih "Virtual Account".'),
          _buildInstructionStep('3', 'Masukkan nomor VA di atas.'),
          _buildInstructionStep('4', 'Periksa detail donasi dan konfirmasi pembayaran.'),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
            child: Text(number, style: TextStyle(fontSize: 12, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87))),
        ],
      ),
    );
  }

  // --- STEP 4: FINAL STATUS ---
  Widget _buildFinalStatus() {
    return SingleChildScrollView(
      key: const ValueKey(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 100),
            const SizedBox(height: 24),
            const Text('Pembayaran Berhasil!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Terima kasih, donasi Anda telah kami terima.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),
            _buildReceiptCard(),
            const SizedBox(height: 40),
            OutlinedButton.icon(
              onPressed: () {
                final String text = '''
*BUKTI DONASI YAYASAN ZAINUL ILAH*

Alhamdulillah, telah diterima donasi dengan rincian:
🆔 ID: ZIL-99228811
📅 Tanggal: ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())}
🕌 Program: ${widget.program?.title ?? 'Donasi Umum'}
👤 Donatur: ${_isAnonymous ? 'Hamba Allah' : _nameController.text}
💰 Total: Rp ${NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0).format(_getDonationAmount())}

_"Semoga Allah memberikan pahala atas apa yang engkau berikan, dan menjadikannya pembersih bagimu, serta memberkahimu atas apa yang masih engkau sisakan."_

Ayo bantu syiarkan kebaikan ini!
''';
                Share.share(text);
              },
              icon: const Icon(Icons.share),
              label: const Text('BAGIKAN BUKTI KEBAIKAN'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.premiumShadowDecoration(context),
      child: Column(
        children: [
          _receiptRow('ID Transaksi', 'ZIL-99228811'),
          _receiptRow('Tanggal', DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())),
          _receiptRow('Program', widget.program?.title ?? ''),
          _receiptRow('Donatur', _isAnonymous ? 'Hamba Allah' : _nameController.text),
          const Divider(height: 32),
          _receiptRow('Total', 'Rp ${_getDonationAmount()}', isBold: true),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
                color: isBold ? Colors.black : Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // --- BOTTOM ACTION BUTTON ---
  Widget _buildBottomAction() {
    if (_currentStep == 4) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('KEMBALI KE BERANDA'),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ElevatedButton(
        onPressed: () {
          if (_currentStep == 1) {
            if (_nameController.text.isNotEmpty && _whatsappController.text.isNotEmpty) {
              setState(() => _currentStep = 2);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mohon lengkapi data diri Anda')));
            }
          } else if (_currentStep == 2) {
            if (_selectedPaymentMethod.isNotEmpty) {
              _startTimer();
              setState(() => _currentStep = 3);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan pilih metode pembayaran')));
            }
          } else if (_currentStep == 3) {
            setState(() => _currentStep = 4); // Simulasi: Selesai bayar
          }
        },
        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[700], minimumSize: const Size(double.infinity, 55)),
        child: Text(_currentStep == 1 ? 'LANJUT KE PEMBAYARAN' : (_currentStep == 2 ? 'PROSES PEMBAYARAN' : 'SAYA SUDAH TRANSFER')),
      ),
    );
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) return newValue;
    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanText.isEmpty) return newValue.copyWith(text: '', selection: const TextSelection.collapsed(offset: 0));
    double value = double.parse(cleanText);
    final formatter = NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0);
    String newText = formatter.format(value).trim();
    return newValue.copyWith(text: newText, selection: TextSelection.collapsed(offset: newText.length));
  }
}
