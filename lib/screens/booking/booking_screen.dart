import 'package:flutter/material.dart';
import '../../config/theme.dart';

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
            Expanded(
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

class _BookingList extends StatelessWidget {
  final String status;

  const _BookingList({required this.status});

  @override
  Widget build(BuildContext context) {
    // Dummy data
    final bookings = status == "active"
        ? [
            {
              "hotel": "Grand Hyatt Jakarta",
              "room": "Deluxe Ocean View",
              "checkIn": "20 Jun 2026",
              "checkOut": "22 Jun 2026",
              "status": "Confirmed",
              "price": "Rp 2.400.000",
            },
            {
              "hotel": "Grand Hyatt Jakarta",
              "room": "Executive Suite",
              "checkIn": "25 Jun 2026",
              "checkOut": "27 Jun 2026",
              "status": "Pending",
              "price": "Rp 5.000.000",
            },
          ]
        : status == "completed"
        ? [
            {
              "hotel": "Grand Hyatt Jakarta",
              "room": "Deluxe Room",
              "checkIn": "10 Mei 2026",
              "checkOut": "12 Mei 2026",
              "status": "Completed",
              "price": "Rp 1.700.000",
            },
          ]
        : [
            {
              "hotel": "Grand Hyatt Jakarta",
              "room": "Family Room",
              "checkIn": "15 Apr 2026",
              "checkOut": "17 Apr 2026",
              "status": "Cancelled",
              "price": "Rp 3.000.000",
            },
          ];

    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hotel_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              "Tidak ada booking",
              style: TextStyle(color: AppTheme.textLight),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking["hotel"]!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(
                        booking["status"]!,
                      ).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      booking["status"]!,
                      style: TextStyle(
                        color: _getStatusColor(booking["status"]!),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                booking["room"]!,
                style: TextStyle(color: AppTheme.textLight, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: AppTheme.textLight,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "${booking["checkIn"]} - ${booking["checkOut"]}",
                    style: TextStyle(fontSize: 13, color: AppTheme.textLight),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    booking["price"]!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                      fontSize: 16,
                    ),
                  ),
                  TextButton(onPressed: () {}, child: const Text("Detail")),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Confirmed":
        return AppTheme.successColor;
      case "Pending":
        return AppTheme.warningColor;
      case "Completed":
        return AppTheme.primaryColor;
      case "Cancelled":
        return AppTheme.dangerColor;
      default:
        return AppTheme.textLight;
    }
  }
}
