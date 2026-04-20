import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../api_service.dart';
import '../../Drawer/widgets/admin_drawer.dart';


class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;

  DashboardTotals _totals = const DashboardTotals();
  List<MonthlyBookingPoint> _bookingData = <MonthlyBookingPoint>[];
  List<MonthlyPaymentPoint> _paymentData = <MonthlyPaymentPoint>[];
  final PageController _metricsPageController = PageController();
  int _metricsPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void dispose() {
    _metricsPageController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
    });

    try {
      final dynamic response = await ApiService.get('/api/admins/dashboard');
      final Map<String, dynamic> body = response is Map<String, dynamic>
          ? response
          : <String, dynamic>{};
      final Map<String, dynamic> data =
          body['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
      final Map<String, dynamic> totals =
          data['totals'] as Map<String, dynamic>? ?? <String, dynamic>{};
      final Map<String, dynamic> analytics =
          data['analytics'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final List<dynamic> bookingTrendRaw =
          analytics['monthly_booking_trend'] as List<dynamic>? ?? <dynamic>[];
      final List<dynamic> paymentTrendRaw =
          analytics['monthly_payment_trend'] as List<dynamic>? ?? <dynamic>[];

      if (!mounted) {
        return;
      }

      setState(() {
        _totals = DashboardTotals.fromJson(totals);
        _bookingData = bookingTrendRaw
            .whereType<Map<String, dynamic>>()
            .map(MonthlyBookingPoint.fromJson)
            .toList();
        _paymentData = paymentTrendRaw
            .whereType<Map<String, dynamic>>()
            .map(MonthlyPaymentPoint.fromJson)
            .toList();
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String get _bookingTrendText {
    if (_bookingData.length < 2) {
      return 'Live monthly trend';
    }

    final int last = _bookingData[_bookingData.length - 1].bookings;
    final int prev = _bookingData[_bookingData.length - 2].bookings;
    if (prev <= 0) {
      return 'Live monthly trend';
    }

    final int percent = (((last - prev) / prev) * 100).round().abs();
    return '$percent% vs last month';
  }

  String get _paymentTrendText {
    if (_paymentData.length < 2) {
      return 'Live monthly trend';
    }

    final int last = _paymentData[_paymentData.length - 1].amount;
    final int prev = _paymentData[_paymentData.length - 2].amount;
    if (prev <= 0) {
      return 'Live monthly trend';
    }

    final int percent = (((last - prev) / prev) * 100).round().abs();
    return '$percent% vs last month';
  }

  String _formatInr(int amount) {
    return '₹ ${amount.toString()}';
  }

  double _responsiveChartHeight(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.25);

    if (width < 360) {
      return 160 * textScale;
    }
    if (width < 480) {
      return 180 * textScale;
    }
    if (width < 600) {
      return 200 * textScale;
    }
    if (width < 900) {
      return 220 * textScale;
    }
    return 250 * textScale;
  }

  int _metricsCrossAxisCount(double width) {
    if (width < 360) return 1;
    if (width < 600) return 2;
    if (width < 1024) return 3;
    return 4;
  }

  double _metricsChildAspectRatio(double width) {
    if (width < 360) return 1.05;
    if (width < 480) return 1.15;
    if (width < 720) return 1.2;
    if (width < 1024) return 1.3;
    return 1.4;
  }

  double _metricsSpacing(double width) {
    if (width < 360) return 8;
    if (width < 600) return 10;
    if (width < 1024) return 12;
    return 14;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeDashboard),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(context),
                      const SizedBox(height: 20),
                      _statsCarousel(context),
                      const SizedBox(height: 20),
                      _buildChartsRow(context),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Dashboard',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Platform-wide overview and team performance.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildChartsRow(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    if (width >= 900) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _chartCard(
              context: context,
              title: 'Monthly Booking Trend',
              child: _bookingData.isEmpty
                  ? SizedBox(
                height: _responsiveChartHeight(context),
                child: const _EmptyChart(),
              )
                  : SizedBox(
                height: _responsiveChartHeight(context),
                child: _SimpleBarChart(data: _bookingData),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _chartCard(
              context: context,
              title: 'Payment Trend',
              child: _paymentData.isEmpty
                  ? SizedBox(
                height: _responsiveChartHeight(context),
                child: const _EmptyChart(),
              )
                  : SizedBox(
                height: _responsiveChartHeight(context),
                child: _SimpleLineChart(data: _paymentData),
              ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          _chartCard(
            context: context,
            title: 'Monthly Booking Trend',
            child: _bookingData.isEmpty
                ? SizedBox(
              height: _responsiveChartHeight(context),
              child: const _EmptyChart(),
            )
                : SizedBox(
              height: _responsiveChartHeight(context),
              child: _SimpleBarChart(data: _bookingData),
            ),
          ),
          const SizedBox(height: 16),
          _chartCard(
            context: context,
            title: 'Payment Trend',
            child: _paymentData.isEmpty
                ? SizedBox(
              height: _responsiveChartHeight(context),
              child: const _EmptyChart(),
            )
                : SizedBox(
              height: _responsiveChartHeight(context),
              child: _SimpleLineChart(data: _paymentData),
            ),
          ),
        ],
      );
    }
  }

  Widget _statsCarousel(BuildContext context) {
    final List<_StatTileData> items = [
      _StatTileData('Total Hotels', _loading ? '...' : '${_totals.totalHotels}', Icons.hotel, 'Live count'),
      _StatTileData('Total Bookings', _loading ? '...' : '${_totals.totalBookings}', Icons.calendar_today, _bookingTrendText),
      _StatTileData('Total Agents', _loading ? '...' : '${_totals.totalAgents}', Icons.person_add_alt_1, 'Live count'),
      _StatTileData('Total Payments', _loading ? '...' : _formatInr(_totals.totalPaymentsAmount), Icons.credit_card, _paymentTrendText),
      _StatTileData('Booking Managers', _loading ? '...' : '${_totals.bookingManagers}', Icons.groups, null),
      _StatTileData('Sales Executives', _loading ? '...' : '${_totals.salesExecutives}', Icons.badge, null),
      _StatTileData('Pending Payments', _loading ? '...' : '${_totals.pendingPayments}', Icons.watch_later_outlined, null),
      _StatTileData('Today Check-ins', _loading ? '...' : '${_totals.todayCheckins}', Icons.login, null),
      _StatTileData('Today Check-outs', _loading ? '...' : '${_totals.todayCheckouts}', Icons.logout, null),
    ];

    final double width = MediaQuery.sizeOf(context).width;
    const int cardsPerPage = 4;
    final int maxColumns = math.max(1, math.min(cardsPerPage, _metricsCrossAxisCount(width)));
    final double spacing = _metricsSpacing(width);
    final double childAspectRatio = _metricsChildAspectRatio(width);

    final List<List<_StatTileData>> pages = <List<_StatTileData>>[];
    for (int i = 0; i < items.length; i += cardsPerPage) {
      final int end = math.min(i + cardsPerPage, items.length);
      pages.add(items.sublist(i, end));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Key Metrics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double availableWidth = constraints.maxWidth;
            final double cardHorizontalPadding = 24; // 12 padding on each side
            final double cardVerticalPadding = 24;

            double pageHeightFor(List<_StatTileData> pageItems) {
              final int pageCrossAxisCount = math.min(
                maxColumns,
                math.max(1, pageItems.length),
              );
              final int rows = math.max(1, (pageItems.length / pageCrossAxisCount).ceil());
              final double gridWidth = math.max(
                0,
                availableWidth - cardHorizontalPadding,
              );
              final double tileWidth = (gridWidth - spacing * (pageCrossAxisCount - 1)) /
                  math.max(1, pageCrossAxisCount);
              final double tileHeight = tileWidth / childAspectRatio;
              final double gridHeight =
                  (tileHeight * rows) + spacing * math.max(0, rows - 1);
              return gridHeight + cardVerticalPadding;
            }

            double cardHeight = 0;
            for (final List<_StatTileData> pageItems in pages) {
              cardHeight = math.max(cardHeight, pageHeightFor(pageItems));
            }
            cardHeight = cardHeight.clamp(220, 420).toDouble();

            return SizedBox(
              height: cardHeight,
              child: PageView.builder(
                controller: _metricsPageController,
                itemCount: pages.length,
                onPageChanged: (int index) {
                  setState(() {
                    _metricsPageIndex = index;
                  });
                },
                itemBuilder: (BuildContext context, int pageIndex) {
                  final List<_StatTileData> pageItems = pages[pageIndex];
                  final int pageCrossAxisCount = math.min(
                    maxColumns,
                    math.max(1, pageItems.length),
                  );
                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        itemCount: pageItems.length,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: pageCrossAxisCount,
                          mainAxisSpacing: spacing,
                          crossAxisSpacing: spacing,
                          childAspectRatio: childAspectRatio,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          return _StatTile(item: pageItems[index]);
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        if (pages.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(pages.length, (int index) {
              final bool active = index == _metricsPageIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _chartCard({
    required BuildContext context,
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class DashboardTotals {
  const DashboardTotals({
    this.totalHotels = 0,
    this.totalBookings = 0,
    this.totalAgents = 0,
    this.totalPaymentsAmount = 0,
    this.bookingManagers = 0,
    this.salesExecutives = 0,
    this.pendingPayments = 0,
    this.todayCheckins = 0,
    this.todayCheckouts = 0,
  });

  final int totalHotels;
  final int totalBookings;
  final int totalAgents;
  final int totalPaymentsAmount;
  final int bookingManagers;
  final int salesExecutives;
  final int pendingPayments;
  final int todayCheckins;
  final int todayCheckouts;

  factory DashboardTotals.fromJson(Map<String, dynamic> json) {
    return DashboardTotals(
      totalHotels: _toInt(json['total_hotels']),
      totalBookings: _toInt(json['total_bookings']),
      totalAgents: _toInt(json['total_agents']),
      totalPaymentsAmount: _toInt(json['total_payments_amount']),
      bookingManagers: _toInt(json['booking_managers']),
      salesExecutives: _toInt(json['sales_executives']),
      pendingPayments: _toInt(json['pending_payments']),
      todayCheckins: _toInt(json['today_checkins']),
      todayCheckouts: _toInt(json['today_checkouts']),
    );
  }
}

class MonthlyBookingPoint {
  const MonthlyBookingPoint({required this.month, required this.bookings});

  final String month;
  final int bookings;

  factory MonthlyBookingPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyBookingPoint(
      month: (json['month']?.toString() ?? '').trim(),
      bookings: _toInt(json['bookings']),
    );
  }
}

class MonthlyPaymentPoint {
  const MonthlyPaymentPoint({required this.month, required this.amount});

  final String month;
  final int amount;

  factory MonthlyPaymentPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyPaymentPoint(
      month: (json['month']?.toString() ?? '').trim(),
      amount: _toInt(json['amount']),
    );
  }
}

class _StatTileData {
  const _StatTileData(this.title, this.value, this.icon, this.trend);

  final String title;
  final String value;
  final IconData icon;
  final String? trend;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item});

  final _StatTileData item;

  Color _getIconBgColor(IconData icon) {
    if (icon == Icons.hotel) return Colors.blue.withValues(alpha: 0.1);
    if (icon == Icons.calendar_today) return Colors.orange.withValues(alpha: 0.1);
    if (icon == Icons.person_add_alt_1) return Colors.green.withValues(alpha: 0.1);
    if (icon == Icons.credit_card) return Colors.purple.withValues(alpha: 0.1);
    if (icon == Icons.groups) return Colors.cyan.withValues(alpha: 0.1);
    if (icon == Icons.badge) return Colors.indigo.withValues(alpha: 0.1);
    if (icon == Icons.watch_later_outlined) return Colors.red.withValues(alpha: 0.1);
    if (icon == Icons.login) return Colors.teal.withValues(alpha: 0.1);
    if (icon == Icons.logout) return Colors.amber.withValues(alpha: 0.1);
    return Colors.grey.withValues(alpha: 0.1);
  }

  Color _getIconColor(IconData icon) {
    if (icon == Icons.hotel) return Colors.blue;
    if (icon == Icons.calendar_today) return Colors.orange;
    if (icon == Icons.person_add_alt_1) return Colors.green;
    if (icon == Icons.credit_card) return Colors.purple;
    if (icon == Icons.groups) return Colors.cyan;
    if (icon == Icons.badge) return Colors.indigo;
    if (icon == Icons.watch_later_outlined) return Colors.red;
    if (icon == Icons.login) return Colors.teal;
    if (icon == Icons.logout) return Colors.amber;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _getIconBgColor(item.icon),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                item.icon,
                size: 16,
                color: _getIconColor(item.icon),
              ),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                    ),
                  ),
                  if (item.trend != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.trend!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.grey.shade500,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No trend data available',
        style: TextStyle(color: Colors.grey.shade600),
      ),
    );
  }
}

class _ChartLabel extends StatelessWidget {
  const _ChartLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ),
    );
  }
}

class _SimpleBarChart extends StatelessWidget {
  const _SimpleBarChart({required this.data});

  final List<MonthlyBookingPoint> data;

  @override
  Widget build(BuildContext context) {
    final int maxValue = data.fold<int>(0, (int prev, MonthlyBookingPoint e) {
      return e.bookings > prev ? e.bookings : prev;
    });
    final double safeMax = maxValue <= 0 ? 1 : maxValue.toDouble();

    return Column(
      children: <Widget>[
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: data.map((MonthlyBookingPoint point) {
              final double h = (point.bookings / safeMax) * 120;
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '${point.bookings}',
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: h < 4 ? 4 : h,
                      width: 12,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Colors.blue.shade400,
                            Colors.blue.shade600,
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: data
              .map(
                (MonthlyBookingPoint point) => Expanded(
              child: Center(
                child: _ChartLabel(text: point.month),
              ),
            ),
          )
              .toList(),
        ),
      ],
    );
  }
}

class _SimpleLineChart extends StatelessWidget {
  const _SimpleLineChart({required this.data});

  final List<MonthlyPaymentPoint> data;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LinePainter(data: data, color: Colors.green),
      child: Container(
        padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
        alignment: Alignment.bottomCenter,
        child: Row(
          children: data
              .map(
                (MonthlyPaymentPoint point) => Expanded(
              child: Center(
                child: _ChartLabel(text: point.month),
              ),
            ),
          )
              .toList(),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.data, required this.color});

  final List<MonthlyPaymentPoint> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) {
      return;
    }

    final Paint gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 0.5;

    final Paint axisPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.4)
      ..strokeWidth = 1;

    final double chartTop = 8;
    final double chartBottom = size.height - 24;
    final double chartHeight = chartBottom - chartTop;

    // Draw grid lines
    for (int i = 0; i <= 4; i++) {
      final double y = chartTop + (chartHeight / 4 * i);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    canvas.drawLine(Offset(0, chartBottom), Offset(size.width, chartBottom), axisPaint);

    int maxY = 0;
    int minY = data.first.amount;
    for (final MonthlyPaymentPoint p in data) {
      if (p.amount > maxY) {
        maxY = p.amount;
      }
      if (p.amount < minY) {
        minY = p.amount;
      }
    }

    final double range = (maxY - minY).toDouble() <= 0 ? 1 : (maxY - minY).toDouble();
    final double stepX = size.width / (data.length - 1);

    // Draw line with gradient background
    final Path path = Path();
    for (int i = 0; i < data.length; i++) {
      final double x = stepX * i;
      final double t = (data[i].amount - minY) / range;
      final double y = chartBottom - (t * chartHeight);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Fill area under line
    final Path fillPath = Path.from(path)
      ..lineTo(size.width, chartBottom)
      ..lineTo(0, chartBottom)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          color.withValues(alpha: 0.3),
          color.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(0, chartTop, size.width, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    final Paint linePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, linePaint);

    final Paint dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Paint dotBorder = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < data.length; i++) {
      final double x = stepX * i;
      final double t = (data[i].amount - minY) / range;
      final double y = chartBottom - (t * chartHeight);
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
      canvas.drawCircle(Offset(x, y), 3, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.color != color;
  }
}

int _toInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? 0;
}