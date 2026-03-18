import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';

import '../services/booking_manager_dashboard_service.dart';

class BookingManagerDashboardScreen extends StatefulWidget {
  const BookingManagerDashboardScreen({super.key});

  @override
  State<BookingManagerDashboardScreen> createState() =>
      _BookingManagerDashboardScreenState();
}

class _BookingManagerDashboardScreenState
    extends State<BookingManagerDashboardScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  final BookingManagerDashboardService _service =
  const BookingManagerDashboardService();

  bool _loading = true;
  BookingManagerDashboardData _dashboard = BookingManagerDashboardData.empty;
  late AnimationController _fadeInController;
  late Animation<double> _fadeInAnimation;

  // Responsive layout variables - initialize with default values
  bool _isLargeScreen = false;
  bool _isMediumScreen = false;
  bool _isSmallScreen = true; // Default to small screen
  int _crossAxisCount = 1; // Default to 1 column
  double _kpiCardAspectRatio = 2.2; // Default aspect ratio for small screens

  // Mock data for demonstration
  final List<double> _weeklyBookings = [45, 52, 38, 65, 58, 72, 68];
  final List<double> _weeklyRevenue = [12500, 14800, 11200, 18900, 16500, 21000, 19800];
  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // Monthly data for additional charts
  final List<double> _monthlyBookings = [320, 450, 380, 520, 480, 600, 550, 580, 620, 590, 640, 680];
  final List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fadeInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeInAnimation = CurvedAnimation(
      parent: _fadeInController,
      curve: Curves.easeInOut,
    );

    // Initialize screen size after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScreenSize(MediaQuery.of(context).size.width);
    });

    _loadDashboard();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateScreenSize(MediaQuery.of(context).size.width);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fadeInController.dispose();
    super.dispose();
  }

  void _updateScreenSize(double width) {
    setState(() {
      _isLargeScreen = width > 1200;
      _isMediumScreen = width > 800 && width <= 1200;
      _isSmallScreen = width <= 800;

      if (_isLargeScreen) {
        _crossAxisCount = 3;
        _kpiCardAspectRatio = 1.8;
      } else if (_isMediumScreen) {
        _crossAxisCount = 2;
        _kpiCardAspectRatio = 1.6;
      } else {
        _crossAxisCount = 1;
        _kpiCardAspectRatio = 2.2;
      }
    });
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);

    try {
      final BookingManagerDashboardData result = await _service.getDashboard();

      if (!mounted) return;

      setState(() => _dashboard = result);
      _fadeInController.forward();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _formatInr(int amount) {
    final String digits = amount.toString();
    if (digits.length <= 3) {
      return '₹ $digits';
    }

    final String last3 = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    final List<String> parts = <String>[];

    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return '₹ ${parts.join(',')},$last3';
  }

  String _toTitle(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        return const Color(0xFF10B981);
      case 'cancelled':
        return const Color(0xFFEF4444);
      case 'pending':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Widget _buildGradientBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.05),
            Theme.of(context).colorScheme.secondary.withOpacity(0.05),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard({
    required String title,
    required String value,
    required IconData icon,
    Color? iconColor,
    String? trend,
    bool positiveTrend = true,
    double? trendValue,
  }) {
    final Color resolvedIconColor = iconColor ?? Theme.of(context).colorScheme.primary;

    return LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey.shade50,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.all(_isSmallScreen ? 10 : 12),
                            decoration: BoxDecoration(
                              color: resolvedIconColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              icon,
                              size: _isSmallScreen ? 20 : 24,
                              color: resolvedIconColor,
                            ),
                          ),
                          if (trendValue != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: positiveTrend
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    positiveTrend ? Icons.trending_up : Icons.trending_down,
                                    size: 14,
                                    color: positiveTrend ? Colors.green : Colors.red,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${trendValue.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: _isSmallScreen ? 11 : 12,
                                      fontWeight: FontWeight.w600,
                                      color: positiveTrend ? Colors.green : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: _isSmallScreen ? 12 : 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: _isSmallScreen ? 22 : 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (trend != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          trend,
                          style: TextStyle(
                            fontSize: _isSmallScreen ? 11 : 13,
                            color: positiveTrend ? Colors.green.shade600 : Colors.red.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }
    );
  }

  Widget _buildBookingTrendsChart() {
    final maxValue = _weeklyBookings.reduce((a, b) => a > b ? a : b).toDouble();

    return Container(
      padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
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
              Text(
                'Booking Trends',
                style: TextStyle(
                  fontSize: _isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'This Week',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: _isSmallScreen ? 150 : 200,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_weeklyBookings.length, (index) {
                    final double height = (_weeklyBookings[index] / maxValue) *
                        (_isSmallScreen ? 110 : 160);
                    final bool isToday = index == DateTime.now().weekday - 1;

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: _isSmallScreen ? 2 : 4,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: height,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: isToday
                                      ? [
                                    Theme.of(context).colorScheme.primary,
                                    Theme.of(context).colorScheme.primary.withOpacity(0.7),
                                  ]
                                      : [
                                    Colors.grey.shade300,
                                    Colors.grey.shade400,
                                  ],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                                boxShadow: [
                                  if (isToday)
                                    BoxShadow(
                                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _weekDays[index],
                              style: TextStyle(
                                fontSize: _isSmallScreen ? 10 : 12,
                                fontWeight: isToday ? FontWeight.w700 : FontWeight.normal,
                                color: isToday ? Theme.of(context).colorScheme.primary : Colors.grey,
                              ),
                            ),
                            Text(
                              '${_weeklyBookings[index]}',
                              style: TextStyle(
                                fontSize: _isSmallScreen ? 9 : 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    final maxRevenue = _weeklyRevenue.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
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
              Text(
                'Revenue Overview',
                style: TextStyle(
                  fontSize: _isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 14,
                      color: Colors.teal.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+12.5%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.teal.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: _isSmallScreen ? 200 : 250,
                child: CustomPaint(
                  painter: FixedLineChartPainter(
                    data: _weeklyRevenue,
                    labels: _weekDays,
                    maxValue: maxRevenue.toDouble(),
                    color: Colors.teal,
                    isSmallScreen: _isSmallScreen,
                  ),
                  size: Size(constraints.maxWidth, _isSmallScreen ? 200 : 250),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart() {
    final maxValue = _monthlyBookings.reduce((a, b) => a > b ? a : b).toDouble();

    return Container(
      padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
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
              Text(
                'Monthly Performance',
                style: TextStyle(
                  fontSize: _isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '2024',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.purple.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: _months.length * (_isSmallScreen ? 35.0 : 45.0),
                  height: _isSmallScreen ? 150 : 200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(_monthlyBookings.length, (index) {
                      final double height = (_monthlyBookings[index] / maxValue) *
                          (_isSmallScreen ? 110 : 160);

                      return Container(
                        width: _isSmallScreen ? 30 : 40,
                        margin: EdgeInsets.symmetric(
                          horizontal: _isSmallScreen ? 2 : 4,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: height,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.purple.shade400,
                                    Colors.purple.shade600,
                                  ],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _months[index],
                              style: TextStyle(
                                fontSize: _isSmallScreen ? 9 : 11,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 1,
                            ),
                            Text(
                              '${_monthlyBookings[index]}',
                              style: TextStyle(
                                fontSize: _isSmallScreen ? 8 : 10,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDistributionChart(List<BookingManagerDashboardStatusItem> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    final total = items.fold<int>(0, (sum, item) => sum + item.count);

    return Container(
      padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Status',
            style: TextStyle(
              fontSize: _isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          ...items.map((item) {
            final percentage = (item.count / total) * 100;
            final color = _statusColor(item.status);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _toTitle(item.status),
                            style: TextStyle(
                              fontSize: _isSmallScreen ? 13 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${item.count} (${percentage.toStringAsFixed(1)}%)',
                        style: TextStyle(
                          fontSize: _isSmallScreen ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: item.count / total,
                      minHeight: _isSmallScreen ? 8 : 10,
                      backgroundColor: color.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildRecentBookings(List<BookingManagerDashboardRecentBooking> bookings) {
    return Container(
      padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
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
              Text(
                'Recent Bookings',
                style: TextStyle(
                  fontSize: _isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
                child: Text(
                  'View All',
                  style: TextStyle(
                    fontSize: _isSmallScreen ? 12 : 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (bookings.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No recent bookings',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...bookings.take(5).map((booking) {
              final statusColor = _statusColor(booking.bookingStatus);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(_isSmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey.shade50,
                ),
                child: Row(
                  children: [
                    Container(
                      width: _isSmallScreen ? 40 : 48,
                      height: _isSmallScreen ? 40 : 48,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.receipt_outlined,
                        color: statusColor,
                        size: _isSmallScreen ? 20 : 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.bookingCode.isEmpty ? 'N/A' : booking.bookingCode,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: _isSmallScreen ? 14 : 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            booking.customerName.isEmpty ? 'N/A' : booking.customerName,
                            style: TextStyle(
                              fontSize: _isSmallScreen ? 12 : 13,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _toTitle(booking.bookingStatus),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: _isSmallScreen ? 11 : 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: EdgeInsets.all(_isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: _isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildQuickActionButton(
                icon: Icons.add_circle_outline,
                label: 'New Booking',
                color: Colors.blue,
                onTap: () {},
              ),
              _buildQuickActionButton(
                icon: Icons.checklist_outlined,
                label: 'Check-ins',
                color: Colors.green,
                onTap: () {},
              ),
              _buildQuickActionButton(
                icon: Icons.payment_outlined,
                label: 'Payments',
                color: Colors.purple,
                onTap: () {},
              ),
              _buildQuickActionButton(
                icon: Icons.insert_chart_outlined,
                label: 'Reports',
                color: Colors.orange,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: _isSmallScreen ?
      (MediaQuery.of(context).size.width - 80) / 2 : 120,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: _isSmallScreen ? 20 : 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: _isSmallScreen ? 11 : 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Booking Manager',
                  style: TextStyle(
                    fontSize: _isSmallScreen ? 20 : 24,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                if (!_isSmallScreen)
                  Text(
                    '${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final totals = _dashboard.totals;
    final statusItems = _dashboard.overview.bookingStatusDistribution;
    final recentBookings = _dashboard.overview.recentBookings;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          _isSmallScreen ? 'Dashboard' : 'Booking Manager Dashboard',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          if (!_isSmallScreen)
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () {},
            ),
        ],
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routeDashboard,
      ),
      body: Stack(
        children: [
          _buildGradientBackground(),
          _loading
              ? Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading Dashboard...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          )
              : RefreshIndicator(
            onRefresh: _loadDashboard,
            color: Theme.of(context).colorScheme.primary,
            child: FadeTransition(
              opacity: _fadeInAnimation,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeHeader(),

                        const SizedBox(height: 20),

                        // KPI Cards Grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: _kpiCardAspectRatio,
                          ),
                          itemCount: 6,
                          itemBuilder: (context, index) {
                            switch (index) {
                              case 0:
                                return _kpiCard(
                                  title: 'Total Bookings',
                                  value: '${totals.totalBookings}',
                                  icon: Icons.calendar_month,
                                  iconColor: Colors.blue.shade700,
                                  trendValue: 12.5,
                                  positiveTrend: true,
                                );
                              case 1:
                                return _kpiCard(
                                  title: 'Pending Conf.',
                                  value: '${totals.pendingConfirmations}',
                                  icon: Icons.schedule,
                                  iconColor: Colors.orange.shade700,
                                  trendValue: -5.2,
                                  positiveTrend: false,
                                );
                              case 2:
                                return _kpiCard(
                                  title: 'Today Check-ins',
                                  value: '${totals.todayCheckIns}',
                                  icon: Icons.login,
                                  iconColor: Colors.green.shade700,
                                  trendValue: 8.3,
                                  positiveTrend: true,
                                );
                              case 3:
                                return _kpiCard(
                                  title: 'Today Check-outs',
                                  value: '${totals.todayCheckOuts}',
                                  icon: Icons.logout,
                                  iconColor: Colors.red.shade700,
                                  trendValue: 15.7,
                                  positiveTrend: false,
                                );
                              case 4:
                                return _kpiCard(
                                  title: 'Pending Payments',
                                  value: '${totals.pendingPayments}',
                                  icon: Icons.receipt_long,
                                  iconColor: Colors.deepOrange.shade700,
                                  trendValue: -3.1,
                                  positiveTrend: true,
                                );
                              case 5:
                                return _kpiCard(
                                  title: 'Payments Collected',
                                  value: _formatInr(totals.paymentsCollectedAmount),
                                  icon: Icons.credit_card,
                                  iconColor: Colors.teal.shade700,
                                  trendValue: 22.4,
                                  positiveTrend: true,
                                );
                              default:
                                return const SizedBox.shrink();
                            }
                          },
                        ),

                        const SizedBox(height: 20),

                        // Charts Row - Responsive Layout
                        if (_isLargeScreen)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: _buildBookingTrendsChart(),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 2,
                                child: _buildStatusDistributionChart(statusItems),
                              ),
                            ],
                          )
                        else if (_isMediumScreen)
                          Column(
                            children: [
                              _buildBookingTrendsChart(),
                              const SizedBox(height: 16),
                              _buildStatusDistributionChart(statusItems),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _buildBookingTrendsChart(),
                              const SizedBox(height: 16),
                              _buildStatusDistributionChart(statusItems),
                            ],
                          ),

                        const SizedBox(height: 20),

                        // Revenue Chart
                        _buildRevenueChart(),

                        const SizedBox(height: 20),

                        // Monthly Chart
                        _buildMonthlyChart(),

                        const SizedBox(height: 20),

                        // Recent Bookings and Quick Actions - Responsive Layout
                        if (_isLargeScreen)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildRecentBookings(recentBookings),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 1,
                                child: _buildQuickActions(),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _buildRecentBookings(recentBookings),
                              const SizedBox(height: 16),
                              _buildQuickActions(),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Fixed Custom Painter for Line Chart
class FixedLineChartPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final double maxValue;
  final Color color;
  final bool isSmallScreen;

  FixedLineChartPainter({
    required this.data,
    required this.labels,
    required this.maxValue,
    required this.color,
    required this.isSmallScreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || size.width <= 0 || size.height <= 0) return;

    final paint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = isSmallScreen ? 2 : 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pointPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final path = Path();
    final points = <Offset>[];

    final margin = 30.0;
    final graphWidth = size.width - (2 * margin);
    final graphHeight = size.height - (2 * margin);

    if (graphWidth <= 0 || graphHeight <= 0) return;

    final stepX = graphWidth / (data.length - 1);

    // Calculate points
    for (int i = 0; i < data.length; i++) {
      final x = margin + (i * stepX);
      final y = margin + graphHeight - ((data[i] / maxValue) * graphHeight);
      points.add(Offset(x, y));
    }

    // Draw fill
    final fillPath = Path();
    fillPath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      fillPath.lineTo(points[i].dx, points[i].dy);
    }
    fillPath.lineTo(points.last.dx, size.height - margin);
    fillPath.lineTo(points.first.dx, size.height - margin);
    fillPath.close();
    canvas.drawPath(fillPath, paint);

    // Draw line
    path.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // Draw points and labels
    for (int i = 0; i < points.length; i++) {
      // Draw point
      canvas.drawCircle(points[i], isSmallScreen ? 4 : 5, pointPaint);

      // Draw value label above point
      final valueText = '₹${(data[i] / 1000).toStringAsFixed(1)}k';
      textPainter.text = TextSpan(
        text: valueText,
        style: TextStyle(
          color: Colors.grey.shade800,
          fontSize: isSmallScreen ? 9 : 10,
          fontWeight: FontWeight.w600,
          backgroundColor: Colors.white.withOpacity(0.8),
        ),
      );
      textPainter.layout();

      // Ensure text stays within canvas bounds
      double textX = points[i].dx - textPainter.width / 2;
      textX = textX.clamp(margin / 2, size.width - textPainter.width - margin / 2);

      textPainter.paint(
        canvas,
        Offset(textX, points[i].dy - 20),
      );

      // Draw day label
      textPainter.text = TextSpan(
        text: labels[i],
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: isSmallScreen ? 9 : 10,
        ),
      );
      textPainter.layout();

      textX = points[i].dx - textPainter.width / 2;
      textX = textX.clamp(0, size.width - textPainter.width);

      textPainter.paint(
        canvas,
        Offset(textX, size.height - margin + 5),
      );
    }

    // Draw y-axis labels
    for (int i = 0; i <= 5; i++) {
      final value = (maxValue * i / 5).round();
      final y = margin + graphHeight - (graphHeight * i / 5);

      textPainter.text = TextSpan(
        text: '₹${(value / 1000).toStringAsFixed(0)}k',
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 8,
        ),
      );
      textPainter.layout();

      canvas.drawLine(
        Offset(margin - 5, y),
        Offset(margin, y),
        Paint()..color = Colors.grey.shade300..strokeWidth = 1,
      );

      textPainter.paint(
        canvas,
        Offset(0, y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}