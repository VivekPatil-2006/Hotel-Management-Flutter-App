import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_follow_ups_service.dart';

enum _AnalyticsCategory { agent, hotel }

enum _AgentAnalyticsTab {
  topAgents,
  agentWise,
  bookingTrends,
  canceledBookings,
  perDayNewBookings,
  monthly,
}

enum _HotelAnalyticsTab {
  topHotels,
  hotelWise,
  hotelsNoBusiness,
  topCities,
  bookingTrends,
  canceledBookings,
  perDayNewBookings,
  monthly,
}


class SalesExecutiveBusinessAnalyticsScreen extends StatefulWidget {
  const SalesExecutiveBusinessAnalyticsScreen({super.key});

  @override
  State<SalesExecutiveBusinessAnalyticsScreen> createState() =>
      _SalesExecutiveBusinessAnalyticsScreenState();
}

class _SalesExecutiveBusinessAnalyticsScreenState
    extends State<SalesExecutiveBusinessAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  final SalesExecutiveMeetingFollowUpsService _service =
      const SalesExecutiveMeetingFollowUpsService();
  late TabController _tabController;
  _AnalyticsCategory _category = _AnalyticsCategory.agent;

  List<AgentProfitInsight> _insights = <AgentProfitInsight>[];
  bool _loading = true;
  bool _filtering = false;
  String _regionFilter = 'all';
  String _cityFilter = 'all';

  List<AgentBusinessBreakdown> _agentBusiness = <AgentBusinessBreakdown>[];
  bool _agentBusinessLoading = false;
  bool _agentBusinessLoaded = false;
  String _agentBusinessSearch = '';
  final TextEditingController _agentBusinessSearchController = TextEditingController();
  bool _agentBusinessOnlyNoBusiness = false;
  bool _agentBusinessSortByProfit = true;
  bool _agentBusinessSortDesc = true;
  String _agentBusinessRegionFilter = 'all';
  String _agentBusinessCityFilter = 'all';

  List<HotelBusinessBreakdown> _hotelBusiness = <HotelBusinessBreakdown>[];
  bool _hotelBusinessLoading = false;
  bool _hotelBusinessLoaded = false;
  String _hotelBusinessSearch = '';
  final TextEditingController _hotelBusinessSearchController = TextEditingController();
  bool _hotelBusinessOnlyNoBusiness = false;
  bool _hotelBusinessSortByProfit = true;
  bool _hotelBusinessSortDesc = true;
  String _hotelBusinessRegionFilter = 'all';
  String _hotelBusinessCityFilter = 'all';

  List<BookingTrendStat> _bookingTrends = <BookingTrendStat>[];
  bool _bookingTrendsLoading = false;
  bool _bookingTrendsLoaded = false;

  List<CanceledBookingInsight> _canceledBookings = <CanceledBookingInsight>[];
  bool _canceledBookingsLoading = false;
  bool _canceledBookingsLoaded = false;

  List<DailyBookingStat> _dailyBookings = <DailyBookingStat>[];
  bool _dailyBookingsLoading = false;
  bool _dailyBookingsLoaded = false;

  List<MonthlyAnalyticsStat> _monthlyAnalytics = <MonthlyAnalyticsStat>[];
  bool _monthlyAnalyticsLoading = false;
  bool _monthlyAnalyticsLoaded = false;

  List<TopHotelStat> _topHotels = <TopHotelStat>[];
  bool _topHotelsLoading = false;
  bool _topHotelsLoaded = false;

  List<TopCityStat> _topCities = <TopCityStat>[];
  bool _topCitiesLoading = false;
  bool _topCitiesLoaded = false;

  List<String> _noBusinessHotels = <String>[];
  bool _noBusinessHotelsLoading = false;
  bool _noBusinessHotelsLoaded = false;

  @override
  void initState() {
    super.initState();
    _initTabController();
    _loadTopAgents();
  }

  List<HotelBusinessBreakdown> get _filteredHotelBusiness {
    Iterable<HotelBusinessBreakdown> filtered = _hotelBusiness;
    if (_hotelBusinessOnlyNoBusiness) {
      filtered = filtered.where((HotelBusinessBreakdown row) => row.totalBookings == 0);
    }
    if (_hotelBusinessRegionFilter != 'all') {
      filtered = filtered.where(
        (HotelBusinessBreakdown row) =>
            row.region.toLowerCase() == _hotelBusinessRegionFilter.toLowerCase(),
      );
    }
    if (_hotelBusinessCityFilter != 'all') {
      filtered = filtered.where(
        (HotelBusinessBreakdown row) => row.city.toLowerCase() == _hotelBusinessCityFilter.toLowerCase(),
      );
    }
    final String query = _hotelBusinessSearch.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((HotelBusinessBreakdown row) {
        return <String>[row.hotelName, row.region, row.city]
            .join(' ')
            .toLowerCase()
            .contains(query);
      });
    }

    final List<HotelBusinessBreakdown> sorted = filtered.toList()
      ..sort((HotelBusinessBreakdown a, HotelBusinessBreakdown b) {
        final num primaryA = _hotelBusinessSortByProfit ? a.totalProfit : a.totalBookings;
        final num primaryB = _hotelBusinessSortByProfit ? b.totalProfit : b.totalBookings;
        final int comparison = primaryB.compareTo(primaryA);
        return _hotelBusinessSortDesc ? comparison : -comparison;
      });
    return sorted;
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabIndexChanged);
    _tabController.dispose();
    _agentBusinessSearchController.dispose();
    _hotelBusinessSearchController.dispose();
    super.dispose();
  }

  void _initTabController({int initialIndex = 0}) {
    _tabController = TabController(
      length: _currentTabCount,
      vsync: this,
      initialIndex: initialIndex.clamp(0, _currentTabCount - 1),
    );
    _tabController.addListener(_handleTabIndexChanged);
  }

  void _handleTabIndexChanged() {
    if (_tabController.indexIsChanging) {
      return;
    }
    _handleTabChanged();
  }

  int get _currentTabCount => _category == _AnalyticsCategory.agent
      ? _AgentAnalyticsTab.values.length
      : _HotelAnalyticsTab.values.length;

  void _switchCategory(_AnalyticsCategory category) {
    if (_category == category) {
      return;
    }
    _tabController.removeListener(_handleTabIndexChanged);
    _tabController.dispose();
    setState(() {
      _category = category;
      _initTabController();
    });
    if (_category == _AnalyticsCategory.agent) {
      _loadTopAgents();
    } else {
      _loadTopHotels();
    }
  }

  List<String> get _availableRegions {
    final Set<String> regions = _insights
        .map((AgentProfitInsight insight) => insight.region.trim())
        .where((String region) => region.isNotEmpty)
        .toSet();
    final List<String> sorted = regions.toList()..sort((String a, String b) => a.compareTo(b));
    return sorted;
  }

  List<String> get _availableCities {
    final Set<String> cities = _insights
      .map((AgentProfitInsight insight) => insight.city.trim())
        .where((String city) => city.isNotEmpty)
        .toSet();
    final List<String> sorted = cities.toList()..sort((String a, String b) => a.compareTo(b));
    return sorted;
  }

  List<String> get _agentBusinessRegions {
    final Set<String> regions = _agentBusiness
        .map((AgentBusinessBreakdown row) => row.region.trim())
        .where((String region) => region.isNotEmpty)
        .toSet();
    final List<String> sorted = regions.toList()..sort((String a, String b) => a.compareTo(b));
    return sorted;
  }

  List<String> get _agentBusinessCities {
    final Iterable<AgentBusinessBreakdown> scopedRows = _agentBusinessRegionFilter == 'all'
      ? _agentBusiness
      : _agentBusiness.where(
            (AgentBusinessBreakdown row) =>
                row.region.toLowerCase() == _agentBusinessRegionFilter.toLowerCase(),
          );
    final Set<String> cities = scopedRows
        .map((AgentBusinessBreakdown row) => row.city.trim())
        .where((String city) => city.isNotEmpty)
        .toSet();
    final List<String> sorted = cities.toList()..sort((String a, String b) => a.compareTo(b));
    return sorted;
  }

  List<String> get _hotelBusinessRegions {
    final Set<String> regions = _hotelBusiness
        .map((HotelBusinessBreakdown row) => row.region.trim())
        .where((String region) => region.isNotEmpty)
        .toSet();
    final List<String> sorted = regions.toList()..sort((String a, String b) => a.compareTo(b));
    return sorted;
  }

  List<String> get _hotelBusinessCities {
    final Iterable<HotelBusinessBreakdown> scopedRows = _hotelBusinessRegionFilter == 'all'
      ? _hotelBusiness
      : _hotelBusiness.where(
            (HotelBusinessBreakdown row) =>
                row.region.toLowerCase() == _hotelBusinessRegionFilter.toLowerCase(),
          );
    final Set<String> cities = scopedRows
        .map((HotelBusinessBreakdown row) => row.city.trim())
        .where((String city) => city.isNotEmpty)
        .toSet();
    final List<String> sorted = cities.toList()..sort((String a, String b) => a.compareTo(b));
    return sorted;
  }

  List<AgentBusinessBreakdown> get _filteredAgentBusiness {
    Iterable<AgentBusinessBreakdown> filtered = _agentBusiness;
    if (_agentBusinessOnlyNoBusiness) {
      filtered = filtered.where((AgentBusinessBreakdown row) => row.totalBookings == 0);
    }
    if (_agentBusinessRegionFilter != 'all') {
      filtered = filtered.where(
        (AgentBusinessBreakdown row) => row.region.toLowerCase() == _agentBusinessRegionFilter.toLowerCase(),
      );
    }
    if (_agentBusinessCityFilter != 'all') {
      filtered = filtered.where(
        (AgentBusinessBreakdown row) => row.city.toLowerCase() == _agentBusinessCityFilter.toLowerCase(),
      );
    }
    final String query = _agentBusinessSearch.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((AgentBusinessBreakdown row) {
        return <String>[row.agentName, row.region, row.city]
            .join(' ')
            .toLowerCase()
            .contains(query);
      });
    }

    final List<AgentBusinessBreakdown> sorted = filtered.toList()
      ..sort((AgentBusinessBreakdown a, AgentBusinessBreakdown b) {
        final num primaryA = _agentBusinessSortByProfit ? a.totalProfit : a.totalBookings;
        final num primaryB = _agentBusinessSortByProfit ? b.totalProfit : b.totalBookings;
        final int comparison = primaryB.compareTo(primaryA);
        return _agentBusinessSortDesc ? comparison : -comparison;
      });
    return sorted;
  }

  Future<void> _loadTopAgents({bool showGlobalLoader = true}) async {
    if (showGlobalLoader) {
      setState(() => _loading = true);
    } else {
      setState(() => _filtering = true);
    }
    try {
      final List<AgentProfitInsight> data = await _service.getAgentProfitAnalytics(
        region: _regionFilter == 'all' ? '' : _regionFilter,
        city: _cityFilter == 'all' ? '' : _cityFilter,
      );
      if (!mounted) {
        return;
      }
      setState(() => _insights = data);
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (!mounted) {
        return;
      }
      if (showGlobalLoader) {
        setState(() => _loading = false);
      } else {
        setState(() => _filtering = false);
      }
    }
  }

  void _handleTabChanged() {
    if (_category == _AnalyticsCategory.agent) {
      final _AgentAnalyticsTab agentTab = _AgentAnalyticsTab.values[_tabController.index];
      switch (agentTab) {
        case _AgentAnalyticsTab.topAgents:
          break;
        case _AgentAnalyticsTab.agentWise:
          _loadAgentBusiness();
          break;
        case _AgentAnalyticsTab.bookingTrends:
          _loadBookingTrends();
          break;
        case _AgentAnalyticsTab.canceledBookings:
          _loadCanceledBookings();
          break;
        case _AgentAnalyticsTab.perDayNewBookings:
          _loadDailyBookings();
          break;
        case _AgentAnalyticsTab.monthly:
          _loadMonthlyAnalytics();
          break;
      }
      return;
    }

    final _HotelAnalyticsTab hotelTab = _HotelAnalyticsTab.values[_tabController.index];
    switch (hotelTab) {
      case _HotelAnalyticsTab.topHotels:
        _loadTopHotels();
        break;
      case _HotelAnalyticsTab.hotelWise:
        _loadHotelBusiness();
        break;
      case _HotelAnalyticsTab.hotelsNoBusiness:
        _loadNoBusinessHotels();
        break;
      case _HotelAnalyticsTab.topCities:
        _loadTopCities();
        break;
      case _HotelAnalyticsTab.bookingTrends:
        _loadBookingTrends();
        break;
      case _HotelAnalyticsTab.canceledBookings:
        _loadCanceledBookings();
        break;
      case _HotelAnalyticsTab.perDayNewBookings:
        _loadDailyBookings();
        break;
      case _HotelAnalyticsTab.monthly:
        _loadMonthlyAnalytics();
        break;
    }
  }

  Future<void> _loadAgentBusiness({bool force = false}) async {
    if (_agentBusinessLoading) {
      return;
    }
    if (!force && _agentBusinessLoaded) {
      return;
    }
    setState(() => _agentBusinessLoading = true);
    try {
      final List<AgentBusinessBreakdown> data = await _service.getAgentWiseBusiness();
      if (!mounted) {
        return;
      }
      setState(() {
        _agentBusiness = data;
        _agentBusinessLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _agentBusinessLoading = false);
      }
    }
  }

  Future<void> _loadBookingTrends({bool force = false}) async {
    if (_bookingTrendsLoading) {
      return;
    }
    if (!force && _bookingTrendsLoaded) {
      return;
    }
    setState(() => _bookingTrendsLoading = true);
    try {
      final List<BookingTrendStat> data = await _service.getBookingTrends();
      if (!mounted) {
        return;
      }
      setState(() {
        _bookingTrends = data;
        _bookingTrendsLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _bookingTrendsLoading = false);
      }
    }
  }

  Future<void> _loadCanceledBookings({bool force = false}) async {
    if (_canceledBookingsLoading) {
      return;
    }
    if (!force && _canceledBookingsLoaded) {
      return;
    }
    setState(() => _canceledBookingsLoading = true);
    try {
      final List<CanceledBookingInsight> data = await _service.getCanceledBookings();
      if (!mounted) {
        return;
      }
      setState(() {
        _canceledBookings = data;
        _canceledBookingsLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _canceledBookingsLoading = false);
      }
    }
  }

  Future<void> _loadDailyBookings({bool force = false}) async {
    if (_dailyBookingsLoading) {
      return;
    }
    if (!force && _dailyBookingsLoaded) {
      return;
    }
    setState(() => _dailyBookingsLoading = true);
    try {
      final List<DailyBookingStat> data = await _service.getDailyBookingStats();
      if (!mounted) {
        return;
      }
      setState(() {
        _dailyBookings = data;
        _dailyBookingsLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _dailyBookingsLoading = false);
      }
    }
  }

  Future<void> _loadMonthlyAnalytics({bool force = false}) async {
    if (_monthlyAnalyticsLoading) {
      return;
    }
    if (!force && _monthlyAnalyticsLoaded) {
      return;
    }
    setState(() => _monthlyAnalyticsLoading = true);
    try {
      final List<MonthlyAnalyticsStat> data = await _service.getMonthlyAnalytics();
      if (!mounted) {
        return;
      }
      setState(() {
        _monthlyAnalytics = data;
        _monthlyAnalyticsLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _monthlyAnalyticsLoading = false);
      }
    }
  }

  Future<void> _loadTopHotels({bool force = false}) async {
    if (_topHotelsLoading) {
      return;
    }
    if (!force && _topHotelsLoaded) {
      return;
    }
    setState(() => _topHotelsLoading = true);
    try {
      final List<TopHotelStat> data = await _service.getTopHotels();
      if (!mounted) {
        return;
      }
      setState(() {
        _topHotels = data;
        _topHotelsLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _topHotelsLoading = false);
      }
    }
  }

  Future<void> _loadHotelBusiness({bool force = false}) async {
    if (_hotelBusinessLoading) {
      return;
    }
    if (!force && _hotelBusinessLoaded) {
      return;
    }
    setState(() => _hotelBusinessLoading = true);
    try {
      final List<HotelBusinessBreakdown> data = await _service.getHotelWiseBusiness();
      if (!mounted) {
        return;
      }
      setState(() {
        _hotelBusiness = data;
        _hotelBusinessLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _hotelBusinessLoading = false);
      }
    }
  }

  Future<void> _loadTopCities({bool force = false}) async {
    if (_topCitiesLoading) {
      return;
    }
    if (!force && _topCitiesLoaded) {
      return;
    }
    setState(() => _topCitiesLoading = true);
    try {
      final List<TopCityStat> data = await _service.getTopCities();
      if (!mounted) {
        return;
      }
      setState(() {
        _topCities = data;
        _topCitiesLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _topCitiesLoading = false);
      }
    }
  }

  Future<void> _loadNoBusinessHotels({bool force = false}) async {
    if (_noBusinessHotelsLoading) {
      return;
    }
    if (!force && _noBusinessHotelsLoaded) {
      return;
    }
    setState(() => _noBusinessHotelsLoading = true);
    try {
      final List<String> data = await _service.getHotelsWithoutBusiness();
      if (!mounted) {
        return;
      }
      setState(() {
        _noBusinessHotels = data;
        _noBusinessHotelsLoaded = true;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _noBusinessHotelsLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Tab> tabs = _category == _AnalyticsCategory.agent
        ? const <Tab>[
            Tab(text: 'Top Agents'),
            Tab(text: 'Agent-wise Business'),
            Tab(text: 'Booking Trends'),
            Tab(text: 'Canceled Bookings'),
            Tab(text: 'Per Day New'),
            Tab(text: 'Monthly'),
          ]
        : const <Tab>[
            Tab(text: 'Top Hotels'),
            Tab(text: 'Hotel-wise Business'),
            Tab(text: 'Hotels No Business'),
            Tab(text: 'Top Cities'),
            Tab(text: 'Booking Trends'),
            Tab(text: 'Canceled Bookings'),
            Tab(text: 'Per Day New'),
            Tab(text: 'Monthly'),
          ];
    final List<Widget> tabViews = _category == _AnalyticsCategory.agent
        ? <Widget>[
            _buildTopAgentsTab(),
            _buildAgentBusinessTab(),
            _buildBookingTrendsTab(),
            _buildCanceledBookingsTab(),
            _buildDailyBookingsTab(),
            _buildMonthlyAnalyticsTab(),
          ]
        : <Widget>[
            _buildTopHotelsTab(),
            _buildHotelBusinessTab(),
            _buildHotelsNoBusinessTab(),
            _buildTopCitiesTab(),
            _buildBookingTrendsTab(),
            _buildCanceledBookingsTab(),
            _buildDailyBookingsTab(),
            _buildMonthlyAnalyticsTab(),
          ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Analytics'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeBusinessAnalytics,
      ),
      body: Column(
        children: <Widget>[
          _buildCategoryToggle(theme),
          Material(
            color: theme.colorScheme.surface,
            elevation: 1,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: theme.colorScheme.primary,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
              tabs: tabs,
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: tabViews,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryToggle(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Analytics Focus',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Switch between agent-centric and hotel-centric KPIs.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: const Text('Agents'),
                selected: _category == _AnalyticsCategory.agent,
                onSelected: (bool selected) {
                  if (selected) {
                    _switchCategory(_AnalyticsCategory.agent);
                  }
                },
              ),
              ChoiceChip(
                label: const Text('Hotels'),
                selected: _category == _AnalyticsCategory.hotel,
                onSelected: (bool selected) {
                  if (selected) {
                    _switchCategory(_AnalyticsCategory.hotel);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopAgentsTab() {
    return RefreshIndicator(
      onRefresh: () => _loadTopAgents(showGlobalLoader: false),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildPageIntro(),
          const SizedBox(height: 16),
          _buildFilters(),
          if (_filtering)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          const SizedBox(height: 16),
          if (_loading) _buildLoadingList(),
          if (!_loading && _insights.isEmpty) _buildEmptyState(),
          if (!_loading && _insights.isNotEmpty)
            ..._insights.asMap().entries.map(
              (MapEntry<int, AgentProfitInsight> entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildInsightCard(entry.value, entry.key + 1),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAgentBusinessTab() {
    final List<AgentBusinessBreakdown> rows = _filteredAgentBusiness;
    final bool showInlineLoader = _agentBusinessLoading && _agentBusinessLoaded;
    return RefreshIndicator(
      onRefresh: () => _loadAgentBusiness(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Agent-wise Business',
            subtitle: 'Track every agent’s contribution by bookings and profit.',
          ),
          const SizedBox(height: 16),
          _buildAgentBusinessControls(),
          if (showInlineLoader)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          const SizedBox(height: 16),
          if (_agentBusinessLoading && !_agentBusinessLoaded) _buildBlockLoading(count: 4, height: 110),
          if (!_agentBusinessLoading && rows.isEmpty)
            _buildGenericEmptyState(
              'No agent records',
              'Adjust filters or pull to refresh to sync with the dashboard.',
            ),
          if (rows.isNotEmpty)
            ...rows.map(
              (AgentBusinessBreakdown row) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildAgentBusinessCard(row),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopHotelsTab() {
    final List<TopHotelStat> hotels = _topHotels;
    return RefreshIndicator(
      onRefresh: () => _loadTopHotels(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Top Hotels',
            subtitle: 'Hotel-wise business leaderboard ranked by profit.',
          ),
          const SizedBox(height: 16),
          if (_topHotelsLoading && !_topHotelsLoaded) _buildBlockLoading(count: 4, height: 110),
          if (!_topHotelsLoading && hotels.isEmpty)
            _buildGenericEmptyState(
              'No hotel analytics',
              'Pull to refresh to sync with web dashboard.',
            ),
          ...hotels.asMap().entries.map(
            (MapEntry<int, TopHotelStat> entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildTopHotelCard(entry.value, entry.key + 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotelBusinessTab() {
    final List<HotelBusinessBreakdown> rows = _filteredHotelBusiness;
    final bool showInlineLoader = _hotelBusinessLoading && _hotelBusinessLoaded;
    return RefreshIndicator(
      onRefresh: () => _loadHotelBusiness(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Hotel-wise Business',
            subtitle: 'Drill into bookings and profit for every partner hotel.',
          ),
          const SizedBox(height: 16),
          _buildHotelBusinessControls(),
          if (showInlineLoader)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          const SizedBox(height: 16),
          if (_hotelBusinessLoading && !_hotelBusinessLoaded) _buildBlockLoading(count: 4, height: 110),
          if (!_hotelBusinessLoading && rows.isEmpty)
            _buildGenericEmptyState(
              'No hotel records',
              'Adjust filters or pull to refresh to sync with the dashboard.',
            ),
          if (rows.isNotEmpty)
            ...rows.map(
              (HotelBusinessBreakdown row) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildHotelBusinessCard(row),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHotelsNoBusinessTab() {
    final List<String> hotels = _noBusinessHotels;
    return RefreshIndicator(
      onRefresh: () => _loadNoBusinessHotels(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Hotels Without Business',
            subtitle: 'Focus follow-ups on dormant hotels that need attention.',
          ),
          const SizedBox(height: 16),
          if (_noBusinessHotelsLoading && !_noBusinessHotelsLoaded) _buildBlockLoading(count: 4, height: 60),
          if (!_noBusinessHotelsLoading && hotels.isEmpty)
            _buildGenericEmptyState(
              'All hotels have business',
              'No dormant hotels detected from backend.',
            ),
          if (hotels.isNotEmpty)
            ...hotels.map(
              (String hotel) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Theme.of(context).colorScheme.surface,
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.4)),
                ),
                child: Text(
                  hotel,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopCitiesTab() {
    final List<TopCityStat> cities = _topCities;
    return RefreshIndicator(
      onRefresh: () => _loadTopCities(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Top Cities',
            subtitle: 'Cities bringing the highest constant business.',
          ),
          const SizedBox(height: 16),
          if (_topCitiesLoading && !_topCitiesLoaded) _buildBlockLoading(count: 4, height: 110),
          if (!_topCitiesLoading && cities.isEmpty)
            _buildGenericEmptyState(
              'No city analytics',
              'Pull to refresh to sync with web dashboard.',
            ),
          ...cities.asMap().entries.map(
            (MapEntry<int, TopCityStat> entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildTopCityCard(entry.value, entry.key + 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingTrendsTab() {
    final int maxBookings = _bookingTrends.fold<int>(0, (int prev, BookingTrendStat stat) => stat.totalBookings > prev ? stat.totalBookings : prev);
    return RefreshIndicator(
      onRefresh: () => _loadBookingTrends(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Booking Trends',
            subtitle: 'Month-on-month momentum covering both volume and profit.',
          ),
          const SizedBox(height: 16),
          if (_bookingTrendsLoading && !_bookingTrendsLoaded) _buildBlockLoading(count: 4, height: 100),
          if (!_bookingTrendsLoading && _bookingTrends.isEmpty)
            _buildGenericEmptyState(
              'No trend data',
              'Pull to refresh to fetch the latest month-wise analytics.',
            ),
          if (_bookingTrends.isNotEmpty)
            ..._bookingTrends.map(
              (BookingTrendStat stat) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTrendCard(stat, maxBookings),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCanceledBookingsTab() {
    return RefreshIndicator(
      onRefresh: () => _loadCanceledBookings(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Canceled Bookings',
            subtitle: 'Understand churn reasons to improve follow-ups instantly.',
          ),
          const SizedBox(height: 16),
          if (_canceledBookingsLoading && !_canceledBookingsLoaded)
            _buildBlockLoading(count: 4, height: 110),
          if (!_canceledBookingsLoading && _canceledBookings.isEmpty)
            _buildGenericEmptyState(
              'All clear',
              'No cancellations were reported for the selected range.',
            ),
          if (_canceledBookings.isNotEmpty)
            ..._canceledBookings.map(
              (CanceledBookingInsight insight) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildCanceledBookingCard(insight),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDailyBookingsTab() {
    final int maxDaily = _dailyBookings.fold<int>(0, (int prev, DailyBookingStat stat) => stat.newBookings > prev ? stat.newBookings : prev);
    return RefreshIndicator(
      onRefresh: () => _loadDailyBookings(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Per Day New Bookings',
            subtitle: 'Daily pulse to catch slowdowns before they grow.',
          ),
          const SizedBox(height: 16),
          if (_dailyBookingsLoading && !_dailyBookingsLoaded) _buildBlockLoading(count: 5, height: 90),
          if (!_dailyBookingsLoading && _dailyBookings.isEmpty)
            _buildGenericEmptyState(
              'No daily stats',
              'Pull to refresh so the chart reflects the newest bookings.',
            ),
          if (_dailyBookings.isNotEmpty)
            ..._dailyBookings.map(
              (DailyBookingStat stat) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildDailyBookingCard(stat, maxDaily),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMonthlyAnalyticsTab() {
    final int maxBookings = _monthlyAnalytics.fold<int>(0, (int prev, MonthlyAnalyticsStat stat) => stat.totalBookings > prev ? stat.totalBookings : prev);
    return RefreshIndicator(
      onRefresh: () => _loadMonthlyAnalytics(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: <Widget>[
          _buildSectionHeader(
            title: 'Monthly Analytics',
            subtitle: 'Top-line view of bookings vs profit for each month.',
          ),
          const SizedBox(height: 16),
          if (_monthlyAnalyticsLoading && !_monthlyAnalyticsLoaded)
            _buildBlockLoading(count: 4, height: 110),
          if (!_monthlyAnalyticsLoading && _monthlyAnalytics.isEmpty)
            _buildGenericEmptyState(
              'No monthly analytics',
              'Refresh to sync the mobile dashboard with the web view.',
            ),
          if (_monthlyAnalytics.isNotEmpty)
            ..._monthlyAnalytics.map(
              (MonthlyAnalyticsStat stat) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMonthlyCard(stat, maxBookings),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAgentBusinessControls() {
    final ThemeData theme = Theme.of(context);
    final List<String> regions = _agentBusinessRegions;
    final List<String> cities = _agentBusinessCities;
    final bool disableSelectors = _agentBusinessLoading && !_agentBusinessLoaded;

    DropdownButtonFormField<String> buildDropdown({
      required String label,
      required String value,
      required List<String> options,
      required ValueChanged<String?> onChanged,
    }) {
      return DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        items: <DropdownMenuItem<String>>[
          DropdownMenuItem<String>(
            value: 'all',
            child: Text('All ${label.toLowerCase()}s'),
          ),
          ...options.map(
            (String option) => DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            ),
          ),
        ],
        onChanged: disableSelectors ? null : onChanged,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _agentBusinessSearchController,
            onChanged: (String value) => setState(() => _agentBusinessSearch = value),
            decoration: InputDecoration(
              labelText: 'Search agents, regions, cities',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _agentBusinessSearch.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _agentBusinessSearchController.clear();
                        setState(() => _agentBusinessSearch = '');
                      },
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilterChip(
                label: const Text('Only zero business'),
                selected: _agentBusinessOnlyNoBusiness,
                onSelected: (bool selected) => setState(() => _agentBusinessOnlyNoBusiness = selected),
              ),
              ChoiceChip(
                label: const Text('Sort: Profit'),
                selected: _agentBusinessSortByProfit,
                onSelected: (bool selected) {
                  if (!selected) {
                    return;
                  }
                  setState(() => _agentBusinessSortByProfit = true);
                },
              ),
              ChoiceChip(
                label: const Text('Sort: Bookings'),
                selected: !_agentBusinessSortByProfit,
                onSelected: (bool selected) {
                  if (!selected) {
                    return;
                  }
                  setState(() => _agentBusinessSortByProfit = false);
                },
              ),
              FilterChip(
                label: Text(_agentBusinessSortDesc ? 'High to Low' : 'Low to High'),
                selected: _agentBusinessSortDesc,
                onSelected: (bool selected) => setState(() => _agentBusinessSortDesc = selected),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool wide = constraints.maxWidth > 600;
              final Widget regionDropdown = buildDropdown(
                label: 'Region',
                value: _agentBusinessRegionFilter,
                options: regions,
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _agentBusinessRegionFilter = value;
                    _agentBusinessCityFilter = 'all';
                  });
                },
              );
              final Widget cityDropdown = buildDropdown(
                label: 'City',
                value: _agentBusinessCityFilter,
                options: cities,
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _agentBusinessCityFilter = value);
                },
              );

              if (wide) {
                return Row(
                  children: <Widget>[
                    Expanded(child: regionDropdown),
                    const SizedBox(width: 12),
                    Expanded(child: cityDropdown),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  regionDropdown,
                  const SizedBox(height: 12),
                  cityDropdown,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHotelBusinessControls() {
    final ThemeData theme = Theme.of(context);
    final List<String> regions = _hotelBusinessRegions;
    final List<String> cities = _hotelBusinessCities;
    final bool disableSelectors = _hotelBusinessLoading && !_hotelBusinessLoaded;

    DropdownButtonFormField<String> buildDropdown({
      required String label,
      required String value,
      required List<String> options,
      required ValueChanged<String?> onChanged,
    }) {
      return DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        items: <DropdownMenuItem<String>>[
          DropdownMenuItem<String>(
            value: 'all',
            child: Text('All ${label.toLowerCase()}s'),
          ),
          ...options.map(
            (String option) => DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            ),
          ),
        ],
        onChanged: disableSelectors ? null : onChanged,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _hotelBusinessSearchController,
            onChanged: (String value) => setState(() => _hotelBusinessSearch = value),
            decoration: InputDecoration(
              labelText: 'Search hotels, regions, cities',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _hotelBusinessSearch.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _hotelBusinessSearchController.clear();
                        setState(() => _hotelBusinessSearch = '');
                      },
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilterChip(
                label: const Text('Only zero business'),
                selected: _hotelBusinessOnlyNoBusiness,
                onSelected: (bool selected) => setState(() => _hotelBusinessOnlyNoBusiness = selected),
              ),
              ChoiceChip(
                label: const Text('Sort: Profit'),
                selected: _hotelBusinessSortByProfit,
                onSelected: (bool selected) {
                  if (!selected) {
                    return;
                  }
                  setState(() => _hotelBusinessSortByProfit = true);
                },
              ),
              ChoiceChip(
                label: const Text('Sort: Bookings'),
                selected: !_hotelBusinessSortByProfit,
                onSelected: (bool selected) {
                  if (!selected) {
                    return;
                  }
                  setState(() => _hotelBusinessSortByProfit = false);
                },
              ),
              FilterChip(
                label: Text(_hotelBusinessSortDesc ? 'High to Low' : 'Low to High'),
                selected: _hotelBusinessSortDesc,
                onSelected: (bool selected) => setState(() => _hotelBusinessSortDesc = selected),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool wide = constraints.maxWidth > 600;
              final Widget regionDropdown = buildDropdown(
                label: 'Region',
                value: _hotelBusinessRegionFilter,
                options: regions,
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _hotelBusinessRegionFilter = value;
                    _hotelBusinessCityFilter = 'all';
                  });
                },
              );
              final Widget cityDropdown = buildDropdown(
                label: 'City',
                value: _hotelBusinessCityFilter,
                options: cities,
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _hotelBusinessCityFilter = value);
                },
              );

              if (wide) {
                return Row(
                  children: <Widget>[
                    Expanded(child: regionDropdown),
                    const SizedBox(width: 12),
                    Expanded(child: cityDropdown),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  regionDropdown,
                  const SizedBox(height: 12),
                  cityDropdown,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAgentBusinessCard(AgentBusinessBreakdown row) {
    final ThemeData theme = Theme.of(context);
    final String subtitle = <String>[row.region.trim(), row.city.trim()].where((String value) => value.isNotEmpty).join(' • ');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            row.agentName,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _buildMetricTile(
                  label: 'Bookings',
                  value: row.totalBookings.toString(),
                  icon: Icons.event_available,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  label: 'Profit',
                  value: _formatCurrency(row.totalProfit),
                  icon: Icons.currency_rupee,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHotelBusinessCard(HotelBusinessBreakdown row) {
    final ThemeData theme = Theme.of(context);
    final String subtitle = <String>[row.region.trim(), row.city.trim()].where((String value) => value.isNotEmpty).join(' • ');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            row.hotelName,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _buildMetricTile(
                  label: 'Bookings',
                  value: row.totalBookings.toString(),
                  icon: Icons.meeting_room,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  label: 'Profit',
                  value: _formatCurrency(row.totalProfit),
                  icon: Icons.currency_rupee,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopHotelCard(TopHotelStat stat, int rank) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                stat.hotelName,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: theme.colorScheme.primary.withOpacity(0.1),
                ),
                child: Text('Rank #$rank', style: TextStyle(color: theme.colorScheme.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Bookings: ${stat.totalBookings}', style: theme.textTheme.bodyMedium),
          Text(
            'Profit: ${_formatCurrency(stat.totalProfit)}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCityCard(TopCityStat stat, int rank) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                stat.city,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text('Rank #$rank', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 8),
          Text('Bookings: ${stat.totalBookings}', style: theme.textTheme.bodyMedium),
          Text(
            'Profit: ${_formatCurrency(stat.totalProfit.toDouble())}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendCard(BookingTrendStat stat, int maxBookings) {
    final ThemeData theme = Theme.of(context);
    final double progress = maxBookings == 0 ? 0 : stat.totalBookings / maxBookings;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                stat.label,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${stat.totalBookings} bookings',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 6),
          const SizedBox(height: 8),
          Text(
            'Profit ${_formatCurrency(stat.totalProfit)}',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildCanceledBookingCard(CanceledBookingInsight insight) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.warning_amber, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Text(
                'Booking #${insight.bookingId}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Hotel: ${insight.hotelName}', style: theme.textTheme.bodyMedium),
          Text('Agent: ${insight.agentName}', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            insight.reason,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyBookingCard(DailyBookingStat stat, int maxValue) {
    final ThemeData theme = Theme.of(context);
    final double progress = maxValue == 0 ? 0 : stat.newBookings / maxValue;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            stat.date,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 6),
          const SizedBox(height: 8),
          Text(
            '${stat.newBookings} new bookings',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyCard(MonthlyAnalyticsStat stat, int maxBookings) {
    final ThemeData theme = Theme.of(context);
    final double progress = maxBookings == 0 ? 0 : stat.totalBookings / maxBookings;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                stat.month,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${stat.totalBookings} bookings',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 6),
          const SizedBox(height: 8),
          Text(
            'Profit ${_formatCurrency(stat.totalProfit)}',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required String subtitle}) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withOpacity(0.08),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenericEmptyState(String title, String message) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.insights_outlined, size: 48, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBlockLoading({int count = 4, double height = 90}) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: List<Widget>.generate(count, (int index) {
        return Container(
          margin: EdgeInsets.only(bottom: index == count - 1 ? 0 : 12),
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: theme.colorScheme.surfaceVariant.withOpacity(0.4),
          ),
        );
      }),
    );
  }

  Widget _buildPageIntro() {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Business Analytics',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Top agents by profit (constant business)',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final ThemeData theme = Theme.of(context);
    final List<String> regions = _availableRegions;
    final List<String> cities = _availableCities;
    final bool disabled = _loading && _insights.isEmpty;

    DropdownButtonFormField<String> buildDropdown({
      required String label,
      required String value,
      required List<String> options,
      required ValueChanged<String?> onChanged,
    }) {
      final String pluralLabel = label == 'City'
          ? 'cities'
          : label.toLowerCase().endsWith('s')
              ? '${label.toLowerCase()}'
              : '${label.toLowerCase()}s';
      return DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        items: <DropdownMenuItem<String>>[
          DropdownMenuItem<String>(
            value: 'all',
            child: Text('All $pluralLabel'),
          ),
          ...options.map(
            (String option) => DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            ),
          ),
        ],
        onChanged: disabled ? null : onChanged,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.4)),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth > 600;
          final Widget regionDropdown = buildDropdown(
            label: 'Region',
            value: _regionFilter,
            options: regions,
            onChanged: (String? value) {
              if (value == null || value == _regionFilter) {
                return;
              }
              setState(() {
                _regionFilter = value;
                _cityFilter = 'all';
              });
              _loadTopAgents(showGlobalLoader: false);
            },
          );
          final Widget cityDropdown = buildDropdown(
            label: 'City',
            value: _cityFilter,
            options: cities,
            onChanged: (String? value) {
              if (value == null || value == _cityFilter) {
                return;
              }
              setState(() => _cityFilter = value);
              _loadTopAgents(showGlobalLoader: false);
            },
          );

          if (wide) {
            return Row(
              children: <Widget>[
                Expanded(child: regionDropdown),
                const SizedBox(width: 12),
                Expanded(child: cityDropdown),
              ],
            );
          }

          return Column(
            children: <Widget>[
              regionDropdown,
              const SizedBox(height: 12),
              cityDropdown,
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoadingList() {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: List<Widget>.generate(5, (int index) {
        return Container(
          margin: EdgeInsets.only(bottom: index == 4 ? 0 : 12),
          height: 90,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: theme.colorScheme.surfaceVariant.withOpacity(0.4),
          ),
        );
      }),
    );
  }

  Widget _buildInsightCard(AgentProfitInsight insight, int rank) {
    final ThemeData theme = Theme.of(context);
    final String displayName = insight.agentName.isEmpty ? 'Unknown Agent' : insight.agentName;
    final String region = insight.region.trim().isEmpty ? 'NA' : insight.region.trim();
    final String city = insight.city.trim().isEmpty ? 'NA' : insight.city.trim();
    final String initials = displayName
        .split(' ')
        .where((String word) => word.trim().isNotEmpty)
        .map((String word) => word[0])
        .take(2)
        .join()
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                child: Text(
                  initials.isEmpty ? 'NA' : initials,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      displayName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Region: $region | City: $city',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Rank #$rank',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Profit: ${_formatCurrency(insight.totalProfit)}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: <Widget>[
          Icon(Icons.insights_outlined,
              size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            'No analytics available',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Adjust filters or pull to refresh to sync with the backend dashboards.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double value) {
    if (value >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(1)} Cr';
    }
    if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(1)} L';
    }
    return '₹${value.toStringAsFixed(0)}';
  }

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
