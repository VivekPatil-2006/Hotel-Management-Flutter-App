import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_dashboard_service.dart';

class SalesExecutiveDashboardScreen extends StatefulWidget {
  const SalesExecutiveDashboardScreen({super.key});

  @override
  State<SalesExecutiveDashboardScreen> createState() =>
      _SalesExecutiveDashboardScreenState();
}

class _SalesExecutiveDashboardScreenState
    extends State<SalesExecutiveDashboardScreen> {
  final SalesExecutiveDashboardService _service =
  const SalesExecutiveDashboardService();

  bool _loading = true;
  SalesExecutiveDashboardData _dashboard = SalesExecutiveDashboardData.empty;

  // ── chart palette (mirrors website config) ──
  static const Color _cPrimary = Color(0xFF3B82F6);
  static const Color _cCompleted = Color(0xFF16A34A);
  static const Color _cPending = Color(0xFFF59E0B);
  static const Color _cCancelled = Color(0xFFDC2626);
  static const Color _cHigh = Color(0xFF16A34A);
  static const Color _cMedium = Color(0xFFF59E0B);
  static const Color _cLow = Color(0xFFDC2626);
  static const Color _cUnknown = Color(0xFF6B7280);
  static const Color _cTeal = Color(0xFF0D9488);
  static const Color _cPurple = Color(0xFF7C3AED);

  // Responsive helpers
  late double _screenWidth;
  late double _screenHeight;
  late bool _isMobile;
  late bool _isTablet;
  late bool _isDesktop;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);
    try {
      final result = await _service.getDashboard();
      if (!mounted) return;
      setState(() => _dashboard = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── helpers ──
  String _toTitle(String v) =>
      v.isEmpty ? v : v[0].toUpperCase() + v.substring(1).toLowerCase();

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'completed':
        return _cCompleted;
      case 'cancelled':
        return _cCancelled;
      default:
        return _cPending;
    }
  }

  Color _interestColor(String l) {
    switch (l.toLowerCase()) {
      case 'high':
        return _cHigh;
      case 'medium':
        return _cMedium;
      case 'low':
        return _cLow;
      default:
        return _cUnknown;
    }
  }

  int get _followUpCoverage {
    final int total = _dashboard.totals.totalMeetings;
    if (total == 0) return 0;
    return (((total - _dashboard.totals.overdueFollowUps) / total) * 100)
        .round()
        .clamp(0, 100);
  }

  // ── section card wrapper ──
  Widget _sectionCard({
    required String title,
    IconData? icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(_isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: _isMobile ? 14 : 16, color: Colors.grey.shade600),
                  const SizedBox(width: 6),
                ],
                Text(title,
                    style: TextStyle(
                        fontSize: _isMobile ? 14 : 15,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  // ── legend dot ──
  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: _isMobile ? 8 : 10,
          height: _isMobile ? 8 : 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: _isMobile ? 10 : 12)),
      ],
    );
  }

  /* =====================================================
     COMPACT KPI CARD - FIXED OVERFLOW ISSUE
     ===================================================== */
  Widget _kpiCard(
      String title,
      String value,
      IconData icon,
      Color color, {
        String? trend,
        bool positive = true,
      }) {
    return Container(
      padding: EdgeInsets.all(_isMobile ? 8 : 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Icon and title in same row for compact layout
          Row(
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(_isMobile ? 4 : 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: _isMobile ? 14 : 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: _isMobile ? 11 : 12,
                        color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Value
          Text(value,
              style: TextStyle(
                  fontSize: _isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold)),
          if (trend != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              trend,
              style: TextStyle(
                fontSize: _isMobile ? 9 : 10,
                color: positive ? _cCompleted : _cCancelled,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  /* =====================================================
     MINI KPI CARD - FOR SECOND ROW (MORE COMPACT)
     ===================================================== */
  Widget _miniKpiCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 12),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /* =====================================================
     LINE CHART — Meetings Trend (Last 6 Months)
     ===================================================== */
  Widget _lineChartCard() {
    final List<SalesExecutiveMonthlyTrendItem> data = _dashboard.monthlyTrend;
    return _sectionCard(
      title: 'Meetings Trend (Last 6 Months)',
      icon: Icons.show_chart,
      children: <Widget>[
        if (data.isEmpty)
          const Text('No trend data', style: TextStyle(color: Colors.grey))
        else ...<Widget>[
          Row(
            children: <Widget>[
              _legendDot(_cPrimary, 'Meetings'),
              const SizedBox(width: 16),
              _legendDot(_cCompleted, 'Completed'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: _isMobile ? 180 : 220,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: _isMobile ? 28 : 32,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: TextStyle(
                            fontSize: _isMobile ? 8 : 10,
                            color: Colors.grey),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final int idx = value.toInt();
                        if (idx < 0 || idx >= data.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            data[idx].label,
                            style: TextStyle(
                                fontSize: _isMobile ? 8 : 9,
                                color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    spots: data
                        .asMap()
                        .entries
                        .map((e) => FlSpot(
                        e.key.toDouble(), e.value.meetings.toDouble()))
                        .toList(),
                    isCurved: true,
                    color: _cPrimary,
                    barWidth: _isMobile ? 2 : 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: _cPrimary.withOpacity(0.07),
                    ),
                  ),
                  LineChartBarData(
                    spots: data
                        .asMap()
                        .entries
                        .map((e) => FlSpot(
                        e.key.toDouble(), e.value.completed.toDouble()))
                        .toList(),
                    isCurved: true,
                    color: _cCompleted,
                    barWidth: _isMobile ? 2 : 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: _cCompleted.withOpacity(0.07),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  /* =====================================================
     DONUT CHART — Status Distribution
     ===================================================== */
  Widget _statusPieCard() {
    final List<SalesExecutiveDistributionItem> data =
        _dashboard.statusDistribution;
    return _sectionCard(
      title: 'Status Distribution',
      icon: Icons.pie_chart_outline,
      children: <Widget>[
        if (data.isEmpty)
          const Text('No data', style: TextStyle(color: Colors.grey))
        else ...<Widget>[
          SizedBox(
            height: _isMobile ? 180 : 220,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: _isMobile ? 46 : 56,
                sectionsSpace: 3,
                sections: data
                    .map(
                      (SalesExecutiveDistributionItem item) =>
                      PieChartSectionData(
                        value: item.count.toDouble(),
                        color: _statusColor(item.key),
                        radius: _isMobile ? 35 : 40,
                        title: '',
                      ),
                )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: _isMobile ? 8 : 12,
            runSpacing: 6,
            children: data
                .map(
                  (SalesExecutiveDistributionItem item) => _legendDot(
                _statusColor(item.key),
                '${_toTitle(item.key)} (${item.count})',
              ),
            )
                .toList(),
          ),
        ],
      ],
    );
  }

  /* =====================================================
     BAR CHART — Agent Interest Mix
     ===================================================== */
  Widget _interestBarCard() {
    final List<SalesExecutiveDistributionItem> data =
        _dashboard.interestDistribution;
    final int total = data.fold<int>(0, (s, e) => s + e.count);
    return _sectionCard(
      title: 'Agent Interest Mix',
      icon: Icons.bar_chart,
      children: <Widget>[
        if (data.isEmpty)
          const Text('No data', style: TextStyle(color: Colors.grey))
        else ...<Widget>[
          SizedBox(
            height: _isMobile ? 160 : 200,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: _isMobile ? 24 : 28,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: TextStyle(
                            fontSize: _isMobile ? 8 : 10,
                            color: Colors.grey),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final int idx = value.toInt();
                        if (idx < 0 || idx >= data.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _toTitle(data[idx].key),
                            style: TextStyle(
                                fontSize: _isMobile ? 8 : 10,
                                color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: data
                    .asMap()
                    .entries
                    .map(
                      (MapEntry<int, SalesExecutiveDistributionItem>
                  entry) =>
                      BarChartGroupData(
                        x: entry.key,
                        barRods: <BarChartRodData>[
                          BarChartRodData(
                            toY: entry.value.count.toDouble(),
                            color: _interestColor(entry.value.key),
                            width: _isMobile ? 22 : 28,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total interest tagged meetings: $total',
            style: TextStyle(fontSize: _isMobile ? 11 : 12, color: Colors.grey.shade600),
          ),
        ],
      ],
    );
  }

  /* =====================================================
     FOLLOW-UP COVERAGE
     ===================================================== */
  Widget _coverageCard() {
    return _sectionCard(
      title: 'Follow-up Coverage',
      icon: Icons.check_circle_outline,
      children: <Widget>[
        Text(
          '$_followUpCoverage%',
          style: TextStyle(fontSize: _isMobile ? 28 : 32, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Coverage estimates active meetings not currently overdue.',
          style: TextStyle(fontSize: _isMobile ? 12 : 13, color: Colors.grey),
        ),
      ],
    );
  }

  /* =====================================================
     RISK SNAPSHOT
     ===================================================== */
  Widget _riskCard() {
    final SalesExecutiveDashboardTotals t = _dashboard.totals;
    return _sectionCard(
      title: 'Risk Snapshot',
      icon: Icons.warning_amber_rounded,
      children: <Widget>[
        _riskRow('Overdue Follow-ups', t.overdueFollowUps, _cCancelled),
        const SizedBox(height: 8),
        _riskRow('Cancelled Meetings', t.cancelledMeetings, _cCancelled),
        const SizedBox(height: 8),
        _riskRow('Pending Meetings', t.pendingMeetings, _cPending),
      ],
    );
  }

  Widget _riskRow(String label, int value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label,
            style: TextStyle(fontSize: _isMobile ? 12 : 13, color: Colors.grey.shade600)),
        Text(
          '$value',
          style: TextStyle(
              fontSize: _isMobile ? 13 : 14,
              fontWeight: FontWeight.w600,
              color: valueColor),
        ),
      ],
    );
  }

  /* =====================================================
     MEETING TILE
     ===================================================== */
  Widget _meetingTile(SalesExecutiveDashboardMeeting m,
      {bool showFollowUp = false}) {
    final Color color = _statusColor(m.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(_isMobile ? 8 : 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  m.city.isEmpty ? 'NA' : m.city,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: _isMobile ? 13 : 14),
                ),
              ),
              Container(
                padding:
                EdgeInsets.symmetric(horizontal: _isMobile ? 6 : 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  border: Border.all(color: color.withOpacity(0.4)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _toTitle(m.status),
                  style: TextStyle(
                      fontSize: _isMobile ? 10 : 11,
                      color: color,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            m.contactPerson.isEmpty ? 'NA' : m.contactPerson,
            style: TextStyle(fontSize: _isMobile ? 11 : 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          if (showFollowUp)
            Text(
              'Follow-up: ${m.nextFollowUpDate.isEmpty ? 'NA' : m.nextFollowUpDate}',
              style: TextStyle(fontSize: _isMobile ? 11 : 12, color: Colors.grey.shade600),
            )
          else
            Text(
              'Visit: ${m.visitDate.isEmpty ? 'NA' : m.visitDate}',
              style: TextStyle(fontSize: _isMobile ? 11 : 12, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }

  /* =====================================================
     BUILD
     ===================================================== */
  @override
  Widget build(BuildContext context) {
    // Get screen dimensions
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;

    // Determine device type
    _isMobile = _screenWidth < 600;
    _isTablet = _screenWidth >= 600 && _screenWidth < 1200;
    _isDesktop = _screenWidth >= 1200;

    final SalesExecutiveDashboardTotals t = _dashboard.totals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeDashboard,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadDashboard,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(_isMobile ? 8 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ── subtitle ──
              Text(
                'Live summary from meetings, follow-ups, and conversion progress.',
                style: TextStyle(
                    fontSize: _isMobile ? 12 : 13,
                    color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),

              // ── KPI row 1 (4 primary cards) ──
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: _isMobile ? 1.5 : 1.6,
                children: <Widget>[
                  _kpiCard(
                    'Total Meetings',
                    '${t.totalMeetings}',
                    Icons.handshake,
                    _cPrimary,
                    trend: '${t.thisMonthMeetings} this month',
                    positive: true,
                  ),
                  _kpiCard(
                    'Completion Rate',
                    '${t.completionRate}%',
                    Icons.trending_up,
                    _cCompleted,
                    trend: '${t.completedMeetings} completed',
                    positive: t.completionRate >= 50,
                  ),
                  _kpiCard(
                    'Overdue Follow-ups',
                    '${t.overdueFollowUps}',
                    Icons.access_time,
                    _cCancelled,
                    trend: 'Needs attention',
                    positive: false,
                  ),
                  _kpiCard(
                    'Expected Room Nights',
                    '${t.expectedRoomNights}',
                    Icons.calendar_today,
                    _cTeal,
                    trend: 'Pipeline potential',
                    positive: true,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // ── KPI row 2 (3 secondary cards) - FIXED OVERFLOW ──
              // Using Row with IntrinsicHeight to prevent overflow
              IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _miniKpiCard(
                        'Pending',
                        '${t.pendingMeetings}',
                        Icons.pending_actions,
                        _cPending,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniKpiCard(
                        'Cancelled',
                        '${t.cancelledMeetings}',
                        Icons.cancel,
                        _cCancelled,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniKpiCard(
                        'High Interest',
                        '${t.highInterestMeetings}',
                        Icons.star,
                        _cPurple,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── Charts Section ──
              _lineChartCard(),
              const SizedBox(height: 12),
              _statusPieCard(),
              const SizedBox(height: 12),
              _interestBarCard(),
              const SizedBox(height: 12),

              // ── Coverage + Risk ──
              _isMobile
                  ? Column(
                children: <Widget>[
                  _coverageCard(),
                  const SizedBox(height: 8),
                  _riskCard(),
                ],
              )
                  : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: _coverageCard()),
                  const SizedBox(width: 10),
                  Expanded(child: _riskCard()),
                ],
              ),

              const SizedBox(height: 12),

              // ── Lists Section ──
              _sectionCard(
                title: 'Upcoming Follow-ups',
                children: _dashboard.upcomingFollowUps.isEmpty
                    ? <Widget>[
                  const Text('No upcoming follow-ups',
                      style: TextStyle(color: Colors.grey)),
                ]
                    : _dashboard.upcomingFollowUps
                    .map((SalesExecutiveDashboardMeeting e) =>
                    _meetingTile(e, showFollowUp: true))
                    .toList(),
              ),

              const SizedBox(height: 12),

              _sectionCard(
                title: 'Recent Meetings',
                children: _dashboard.recentMeetings.isEmpty
                    ? <Widget>[
                  const Text('No recent meetings',
                      style: TextStyle(color: Colors.grey)),
                ]
                    : _dashboard.recentMeetings
                    .map(_meetingTile)
                    .toList(),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}