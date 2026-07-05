import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../services/api_exception.dart';
import '../../utils/formatters.dart';
import '../../widgets/state_widgets.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Saya"),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textDark,
        elevation: 0,
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              child: const TabBar(
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: AppTheme.textLight,
                indicatorColor: AppTheme.primaryColor,
                tabs: [
                  Tab(text: "Aktif"),
                  Tab(text: "Selesai"),
                  Tab(text: "Dibatalkan"),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _BookingList(status: "active"),
                  _BookingList(status: "completed"),
                  _BookingList(status: "cancelled"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _BookingList extends StatefulWidget {
  final String status;
  const _BookingList({required this.status});

  @override
  State<_BookingList> createState() => _BookingListState();
}

class _BookingListState extends State<_BookingList>
    with AutomaticKeepAliveClientMixin {
  List<Booking> _bookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final bookings = await BookingService.instance.getBookings(
        status: widget.status,
      );
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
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

  Future<void> _cancelBooking(Booking booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Batalkan Booking?"),
        content: Text(
          "Yakin ingin membatalkan booking ${booking.room.name}?\n\nKode: ${booking.bookingCode}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerColor,
            ),
            child: const Text("Ya, Batalkan"),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    // Tampilkan loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await BookingService.instance.cancelBooking(booking.id);
      if (!mounted) return;
      Navigator.pop(context); // tutup loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Booking berhasil dibatalkan"),
          backgroundColor: AppTheme.successColor,
        ),
      );
      _loadBookings(); // refresh list
    } on ApiException catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // tutup loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const LoadingState(message: "Memuat booking...");
    }
    if (_errorMessage != null) {
      return ErrorState(message: _errorMessage!, onRetry: _loadBookings);
    }
    if (_bookings.isEmpty) {
      return EmptyState(
        icon: Icons.hotel_outlined,
        message: "Tidak ada booking ${_labelFor(widget.status)}",
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      color: AppTheme.primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _bookings.length,
        itemBuilder: (context, index) => _BookingCard(
          booking: _bookings[index],
          onCancel: widget.status == "active"
              ? () => _cancelBooking(_bookings[index])
              : null,
        ),
      ),
    );
  }

  String _labelFor(String status) {
    switch (status) {
      case "active":
        return "aktif";
      case "completed":
        return "selesai";
      case "cancelled":
        return "dibatalkan";
      default:
        return "";
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onCancel;

  const _BookingCard({required this.booking, this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Gambar kamar
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: booking.room.imageUrl.isNotEmpty
                ? Image.network(
                    booking.room.imageUrl,
                    width: double.infinity,
                    height: 130,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                  )
                : _imagePlaceholder(),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama kamar + badge status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        booking.room.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusBadge(status: booking.status),
                  ],
                ),
                const SizedBox(height: 4),

                // Kode booking
                Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 13,
                      color: AppTheme.textLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      booking.bookingCode,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),

                // Check-in & check-out
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.login_outlined,
                        label: "Check-in",
                        value: Formatters.date(booking.checkIn),
                      ),
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: Colors.grey.shade200,
                    ),
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.logout_outlined,
                        label: "Check-out",
                        value: Formatters.date(booking.checkOut),
                        crossAxisAlignment: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Durasi & tamu
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.nights_stay_outlined,
                        label: "Durasi",
                        value: "${booking.nights} malam",
                      ),
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: Colors.grey.shade200,
                    ),
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.people_outline,
                        label: "Tamu",
                        value: "${booking.guests} orang",
                        crossAxisAlignment: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),

                // Total harga + tombol batalkan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total Harga",
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.rupiah(booking.totalPrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    if (onCancel != null)
                      OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(
                          Icons.cancel_outlined,
                          size: 16,
                          color: AppTheme.dangerColor,
                        ),
                        label: const Text(
                          "Batalkan",
                          style: TextStyle(color: AppTheme.dangerColor),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.dangerColor),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 130,
      color: Colors.grey.shade200,
      child: const Icon(Icons.hotel, size: 48, color: Colors.grey),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final CrossAxisAlignment crossAxisAlignment;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          Row(
            mainAxisAlignment: crossAxisAlignment == CrossAxisAlignment.end
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              Icon(icon, size: 13, color: AppTheme.textLight),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final BookingStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case BookingStatus.confirmed:
        color = AppTheme.successColor;
        break;
      case BookingStatus.pending:
        color = AppTheme.warningColor;
        break;
      case BookingStatus.completed:
        color = AppTheme.primaryColor;
        break;
      case BookingStatus.cancelled:
        color = AppTheme.dangerColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
