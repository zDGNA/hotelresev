import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/transaction_model.dart';
import '../../services/transaction_service.dart';
import '../../services/api_exception.dart';
import '../../utils/formatters.dart';
import '../../widgets/state_widgets.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionsResponse? _data;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await TransactionService.instance.getTransactions();
      if (!mounted) return;
      setState(() {
        _data = data;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transaksi"),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textDark,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingState(message: "Memuat transaksi...");
    }
    if (_errorMessage != null) {
      return ErrorState(message: _errorMessage!, onRetry: _loadTransactions);
    }

    final data = _data;
    if (data == null) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        message: "Belum ada transaksi",
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTransactions,
      color: AppTheme.primaryColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Summary Cards ───────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: "Total Pengeluaran",
                  value: Formatters.rupiah(data.summary.totalSpent),
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: "Booking Aktif",
                  value: data.summary.activeBookings.toString(),
                  icon: Icons.hotel_outlined,
                  color: AppTheme.accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Riwayat Transaksi ───────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Riwayat Transaksi",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                "${data.items.length} transaksi",
                style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (data.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: EmptyState(
                icon: Icons.receipt_outlined,
                message: "Belum ada riwayat transaksi",
              ),
            )
          else
            ...data.items.map((item) => _TransactionTile(item: item)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _TransactionTile extends StatelessWidget {
  final TransactionItem item;
  const _TransactionTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isRefund = item.type == TransactionType.refund;
    final color = isRefund ? AppTheme.successColor : AppTheme.primaryColor;
    final amountText = isRefund
        ? "+ ${Formatters.rupiah(item.amount)}"
        : "- ${Formatters.rupiah(item.amount)}";

    // Warna badge status
    Color statusColor;
    switch (item.status) {
      case 'success':
        statusColor = AppTheme.successColor;
        break;
      case 'failed':
        statusColor = AppTheme.dangerColor;
        break;
      default:
        statusColor = AppTheme.warningColor;
    }

    String statusLabel;
    switch (item.status) {
      case 'success':
        statusLabel = "Berhasil";
        break;
      case 'failed':
        statusLabel = "Gagal";
        break;
      default:
        statusLabel = "Menunggu";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon type transaksi
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isRefund ? Icons.undo_rounded : Icons.hotel_outlined,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Info transaksi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 11,
                      color: AppTheme.textLight,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      Formatters.date(item.date),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textLight,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Badge status
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Jumlah
          Text(
            amountText,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isRefund ? AppTheme.successColor : AppTheme.textDark,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
