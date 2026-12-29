import 'package:flutter/foundation.dart';
import '../core/local_storage.dart';
import '../data/seed_data.dart';
import '../models/app_models.dart';
import '../models/consultation_models.dart';
import '../models/qto_models.dart';
import '../models/schedule_models.dart';
import '../services/drawing_qto_engine.dart';
import '../services/live_rates_service.dart';

class AppState extends ChangeNotifier {
  UserRole _role = UserRole.client;
  bool _romanUrduLabels = true;
  String _selectedCity = 'Lahore';
  String _ratesMonthLabel = LiveRatesService.formatMonthYear(DateTime.now());
  DateTime _ratesUpdatedAt = DateTime.now();
  bool _ratesCustomEdited = false;
  MaterialRateCard _rateCard = LiveRatesService.fetchCurrentMonthRates(
    city: 'Lahore',
  ).rates;
  List<ConstructionProject> _projects = SeedData.initialProjects();
  String _activeProjectId = 'proj-1';
  List<MarketplaceListing> _listings = SeedData.initialListings();
  List<QuoteRequest> _quotes = [];
  Set<String> _completedChecklistKeys = {
    'stage-1:0',
    'stage-1:1',
    'stage-2:0',
  };

  List<DrawingDocument> _drawings = DrawingQtoEngine.sampleDrawings();
  String _activeDrawingId = 'sample-5m-dwg';

  String _schedulePlotSize = '5 Marla';
  List<ScheduleTask> _scheduleTasks = SchedulePlannerEngine.generateTemplate(
    plotSize: '5 Marla',
    startDate: DateTime.now().subtract(const Duration(days: 42)),
  );

  SubscriptionTier _activeSubscription = SubscriptionTier.free;
  int _remainingConsultCredits = 0;
  List<ConsultationBooking> _bookings = [];

  // Optional calculator preset triggered from House Plans screen
  double? _pendingCalcSqFt;
  int? _pendingCalcFloors;
  String? _pendingCalcLabel;

  UserRole get role => _role;
  bool get romanUrduLabels => _romanUrduLabels;
  String get selectedCity => _selectedCity;
  String get ratesMonthLabel => _ratesMonthLabel;
  DateTime get ratesUpdatedAt => _ratesUpdatedAt;
  bool get ratesCustomEdited => _ratesCustomEdited;
  MaterialRateCard get rateCard => _rateCard;
  String get schedulePlotSize => _schedulePlotSize;
  List<ScheduleTask> get scheduleTasks => List.unmodifiable(_scheduleTasks);
  SubscriptionTier get activeSubscription => _activeSubscription;
  int get remainingConsultCredits => _remainingConsultCredits;
  List<ConsultationBooking> get bookings => List.unmodifiable(_bookings);
  List<ConstructionProject> get projects => List.unmodifiable(_projects);
  List<MarketplaceListing> get listings => List.unmodifiable(_listings);
  List<QuoteRequest> get quotes => List.unmodifiable(_quotes);
  Set<String> get completedChecklistKeys =>
      Set.unmodifiable(_completedChecklistKeys);
  List<DrawingDocument> get drawings => List.unmodifiable(_drawings);

  DrawingDocument get activeDrawing => _drawings.firstWhere(
    (d) => d.id == _activeDrawingId,
    orElse: () => _drawings.first,
  );

  double? get pendingCalcSqFt => _pendingCalcSqFt;
  int? get pendingCalcFloors => _pendingCalcFloors;
  String? get pendingCalcLabel => _pendingCalcLabel;

  ConstructionProject get activeProject => _projects.firstWhere(
    (p) => p.id == _activeProjectId,
    orElse: () => _projects.first,
  );

  Future<void> loadFromStorage() async {
    final json = await LocalStorage.readState();
    if (json == null) return;
    try {
      _role = UserRole.values.firstWhere(
        (r) => r.name == json['role'],
        orElse: () => UserRole.client,
      );
      _romanUrduLabels = json['romanUrduLabels'] as bool? ?? true;
      _selectedCity = json['selectedCity'] as String? ?? 'Lahore';
      final savedMonth = json['ratesMonthLabel'] as String?;
      final currentMonth = LiveRatesService.formatMonthYear(DateTime.now());
      if (savedMonth != currentMonth) {
        // Automatically refresh rates when the user opens the app in a new month!
        final snap = LiveRatesService.fetchCurrentMonthRates(
          city: _selectedCity,
          simulateLiveRefresh: true,
        );
        _rateCard = snap.rates;
        _ratesMonthLabel = snap.monthYearLabel;
        _ratesUpdatedAt = snap.updatedAt;
        _ratesCustomEdited = false;
      } else if (json['rateCard'] is Map<String, dynamic>) {
        _rateCard = MaterialRateCard.fromJson(
          json['rateCard'] as Map<String, dynamic>,
        );
        _ratesMonthLabel = savedMonth ?? currentMonth;
        _ratesCustomEdited = json['ratesCustomEdited'] as bool? ?? false;
      }
      if (json['projects'] is List) {
        final loaded = (json['projects'] as List)
            .map((e) => ConstructionProject.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) {
          _projects = loaded;
        }
      }
      _activeProjectId =
          json['activeProjectId'] as String? ?? _projects.first.id;
      if (json['listings'] is List) {
        final loaded = (json['listings'] as List)
            .map((e) => MarketplaceListing.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) {
          _listings = loaded;
        }
      }
      if (json['quotes'] is List) {
        _quotes = (json['quotes'] as List)
            .map((e) => QuoteRequest.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (json['completedChecklistKeys'] is List) {
        _completedChecklistKeys = (json['completedChecklistKeys'] as List)
            .map((e) => e.toString())
            .toSet();
      }
      if (json['drawings'] is List) {
        final loaded = (json['drawings'] as List)
            .map((e) => DrawingDocument.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) {
          _drawings = loaded;
        }
      }
      _activeDrawingId =
          json['activeDrawingId'] as String? ?? _drawings.first.id;
      _schedulePlotSize = json['schedulePlotSize'] as String? ?? '5 Marla';
      if (json['scheduleTasks'] is List) {
        final loaded = (json['scheduleTasks'] as List)
            .map((e) => ScheduleTask.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) {
          _scheduleTasks = loaded;
        }
      }
      _activeSubscription = SubscriptionTier.values.firstWhere(
        (t) => t.name == json['activeSubscription'],
        orElse: () => SubscriptionTier.free,
      );
      _remainingConsultCredits =
          (json['remainingConsultCredits'] as num?)?.toInt() ?? 0;
      if (json['bookings'] is List) {
        _bookings = (json['bookings'] as List)
            .map((e) => ConsultationBooking.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
    } catch (_) {
      // Keep default seed data if local file schema is corrupted.
    }
  }

  Future<void> _persist() async {
    await LocalStorage.writeState({
      'role': _role.name,
      'romanUrduLabels': _romanUrduLabels,
      'selectedCity': _selectedCity,
      'ratesMonthLabel': _ratesMonthLabel,
      'ratesCustomEdited': _ratesCustomEdited,
      'rateCard': _rateCard.toJson(),
      'projects': _projects.map((p) => p.toJson()).toList(),
      'activeProjectId': _activeProjectId,
      'listings': _listings.map((l) => l.toJson()).toList(),
      'quotes': _quotes.map((q) => q.toJson()).toList(),
      'completedChecklistKeys': _completedChecklistKeys.toList(),
      'drawings': _drawings.map((d) => d.toJson()).toList(),
      'activeDrawingId': _activeDrawingId,
      'schedulePlotSize': _schedulePlotSize,
      'scheduleTasks': _scheduleTasks.map((t) => t.toJson()).toList(),
      'activeSubscription': _activeSubscription.name,
      'remainingConsultCredits': _remainingConsultCredits,
      'bookings': _bookings.map((b) => b.toJson()).toList(),
    });
  }

  void setRole(UserRole newRole) {
    if (_role == newRole) return;
    _role = newRole;
    notifyListeners();
    _persist();
  }

  void toggleLanguage() {
    _romanUrduLabels = !_romanUrduLabels;
    notifyListeners();
    _persist();
  }

  void updateRateCard(MaterialRateCard updated) {
    _rateCard = updated;
    _ratesCustomEdited = true;
    _ratesUpdatedAt = DateTime.now();
    _ratesMonthLabel = LiveRatesService.formatMonthYear(_ratesUpdatedAt);
    notifyListeners();
    _persist();
  }

  void setCityAndRefreshLiveRates(String city) {
    _selectedCity = city;
    refreshLiveMonthlyRates();
  }

  void refreshLiveMonthlyRates() {
    final snap = LiveRatesService.fetchCurrentMonthRates(
      city: _selectedCity,
      simulateLiveRefresh: true,
    );
    _rateCard = snap.rates;
    _ratesMonthLabel = snap.monthYearLabel;
    _ratesUpdatedAt = snap.updatedAt;
    _ratesCustomEdited = false;
    notifyListeners();
    _persist();
  }

  void setActiveProject(String projectId) {
    _activeProjectId = projectId;
    notifyListeners();
    _persist();
  }

  void addProject({
    required String name,
    required String location,
    required String plotSizeLabel,
    required double coveredAreaSqFt,
    required double totalBudget,
  }) {
    final newProj = ConstructionProject(
      id: 'proj-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      location: location,
      plotSizeLabel: plotSizeLabel,
      coveredAreaSqFt: coveredAreaSqFt,
      totalBudget: totalBudget,
      progressPercent: 5,
      currentStage: 'Planning & Excavation',
      expenses: [],
      workers: [],
      logs: [
        DailySiteLog(
          id: 'log-${DateTime.now().millisecondsSinceEpoch}',
          date: DateTime.now(),
          stage: 'Kickoff',
          note: 'Project created from TameerPro estimator.',
          workersPresent: 0,
        ),
      ],
    );
    _projects = [newProj, ..._projects];
    _activeProjectId = newProj.id;
    notifyListeners();
    _persist();
  }

  void addExpense(String projectId, ExpenseItem item) {
    _projects = _projects.map((p) {
      if (p.id != projectId) return p;
      return p.copyWith(expenses: [item, ...p.expenses]);
    }).toList();
    notifyListeners();
    _persist();
  }

  void toggleExpensePaid(String projectId, String expenseId) {
    _projects = _projects.map((p) {
      if (p.id != projectId) return p;
      final updated = p.expenses
          .map((e) => e.id == expenseId ? e.copyWith(isPaid: !e.isPaid) : e)
          .toList();
      return p.copyWith(expenses: updated);
    }).toList();
    notifyListeners();
    _persist();
  }

  void addWorker(String projectId, LaborWorker worker) {
    _projects = _projects.map((p) {
      if (p.id != projectId) return p;
      return p.copyWith(workers: [...p.workers, worker]);
    }).toList();
    notifyListeners();
    _persist();
  }

  void cycleWorkerAttendance(String projectId, String workerId) {
    _projects = _projects.map((p) {
      if (p.id != projectId) return p;
      final updated = p.workers.map((w) {
        if (w.id != workerId) return w;
        final next = switch (w.todayStatus) {
          AttendanceStatus.present => AttendanceStatus.halfDay,
          AttendanceStatus.halfDay => AttendanceStatus.absent,
          AttendanceStatus.absent => AttendanceStatus.present,
        };
        return w.copyWith(todayStatus: next);
      }).toList();
      return p.copyWith(workers: updated);
    }).toList();
    notifyListeners();
    _persist();
  }

  void addSiteLog(String projectId, DailySiteLog log) {
    _projects = _projects.map((p) {
      if (p.id != projectId) return p;
      return p.copyWith(logs: [log, ...p.logs]);
    }).toList();
    notifyListeners();
    _persist();
  }

  void updateProjectProgress(String projectId, double percent) {
    _projects = _projects.map((p) {
      if (p.id != projectId) return p;
      return p.copyWith(progressPercent: percent.clamp(0, 100));
    }).toList();
    notifyListeners();
    _persist();
  }

  void addMarketplaceListing(MarketplaceListing listing) {
    _listings = [listing, ..._listings];
    notifyListeners();
    _persist();
  }

  void sendQuoteRequest({
    required MarketplaceListing listing,
    required String clientNote,
  }) {
    final req = QuoteRequest(
      id: 'q-${DateTime.now().millisecondsSinceEpoch}',
      listingName: listing.name,
      category: listing.category,
      city: listing.city,
      clientNote: clientNote,
      createdAt: DateTime.now(),
      status: 'Sent',
    );
    _quotes = [req, ..._quotes];
    notifyListeners();
    _persist();
  }

  void toggleChecklistItem(String key) {
    final next = Set<String>.from(_completedChecklistKeys);
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    _completedChecklistKeys = next;
    notifyListeners();
    _persist();
  }

  // Drawing & QTO Management
  void setActiveDrawing(String drawingId) {
    _activeDrawingId = drawingId;
    notifyListeners();
    _persist();
  }

  void addDrawing(DrawingDocument doc) {
    _drawings = [doc, ..._drawings];
    _activeDrawingId = doc.id;
    notifyListeners();
    _persist();
  }

  void updateDrawingScale({
    required String drawingId,
    required double widthFt,
    required double depthFt,
    required String scaleLabel,
  }) {
    _drawings = _drawings.map((d) {
      if (d.id != drawingId) return d;
      return d.copyWith(
        plotWidthFt: widthFt.clamp(5, 500),
        plotDepthFt: depthFt.clamp(5, 500),
        scaleLabel: scaleLabel,
      );
    }).toList();
    notifyListeners();
    _persist();
  }

  void addTakeoffMeasurement(String drawingId, TakeoffMeasurement item) {
    _drawings = _drawings.map((d) {
      if (d.id != drawingId) return d;
      return d.copyWith(measurements: [item, ...d.measurements]);
    }).toList();
    notifyListeners();
    _persist();
  }

  void removeTakeoffMeasurement(String drawingId, String measurementId) {
    _drawings = _drawings.map((d) {
      if (d.id != drawingId) return d;
      return d.copyWith(
        measurements: d.measurements
            .where((m) => m.id != measurementId)
            .toList(),
      );
    }).toList();
    notifyListeners();
    _persist();
  }

  // Easy Construction Planning & Schedule
  void regenerateSchedule({
    required String plotSize,
    required DateTime startDate,
  }) {
    _schedulePlotSize = plotSize;
    _scheduleTasks = SchedulePlannerEngine.generateTemplate(
      plotSize: plotSize,
      startDate: startDate,
    );
    notifyListeners();
    _persist();
  }

  void cycleScheduleTaskStatus(String taskId) {
    _scheduleTasks = _scheduleTasks.map((t) {
      if (t.id != taskId) return t;
      final next = switch (t.status) {
        TaskStatus.pending => TaskStatus.inProgress,
        TaskStatus.inProgress => TaskStatus.done,
        TaskStatus.done => TaskStatus.pending,
      };
      return t.copyWith(status: next);
    }).toList();
    notifyListeners();
    _persist();
  }

  void adjustScheduleTaskWeeks(String taskId, int deltaWeeks) {
    final updated = _scheduleTasks.map((t) {
      if (t.id != taskId) return t;
      return t.copyWith(
        durationWeeks: (t.durationWeeks + deltaWeeks).clamp(1, 52),
      );
    }).toList();
    _scheduleTasks = SchedulePlannerEngine.cascadeDates(updated);
    notifyListeners();
    _persist();
  }

  void addCustomScheduleTask({
    required String title,
    required String urduHint,
    required int durationWeeks,
  }) {
    final start = _scheduleTasks.isEmpty
        ? DateTime.now()
        : _scheduleTasks.last.endDate;
    final weeks = durationWeeks.clamp(1, 52);
    final newTask = ScheduleTask(
      id: 'sch-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      urduHint: urduHint,
      durationWeeks: weeks,
      startDate: start,
      endDate: start.add(Duration(days: weeks * 7)),
      status: TaskStatus.pending,
      colorHex: 0xFF0EA5E9,
    );
    _scheduleTasks = SchedulePlannerEngine.cascadeDates([
      ..._scheduleTasks,
      newTask,
    ]);
    notifyListeners();
    _persist();
  }

  // Subscriptions & 1-to-1 Expert Consultations
  void activateSubscription(SubscriptionTier tier) {
    _activeSubscription = tier;
    final plan = ConsultationCatalog.plans.firstWhere(
      (p) => p.tier == tier,
      orElse: () => ConsultationCatalog.plans.first,
    );
    _remainingConsultCredits = plan.includedSessionsPerMonth;
    notifyListeners();
    _persist();
  }

  void bookExpertConsultation({
    required ExpertConsultant expert,
    required String dateLabel,
    required String timeSlot,
    required String mode,
    required String topic,
  }) {
    final useCredit = _remainingConsultCredits > 0;
    if (useCredit) {
      _remainingConsultCredits--;
    }
    final booking = ConsultationBooking(
      id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
      expertName: expert.name,
      expertTitle: expert.title,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      mode: mode,
      topic: topic,
      coveredBySubscription: useCredit,
      feePkr: useCredit ? 0 : expert.singleSessionFeePkr,
      status: 'Confirmed',
    );
    _bookings = [booking, ..._bookings];
    notifyListeners();
    _persist();
  }

  void loadPlanIntoCalculator(HousePlan plan) {
    _pendingCalcSqFt = plan.coveredAreaSqFt;
    _pendingCalcFloors = plan.floors;
    _pendingCalcLabel = '${plan.plotSize} (${plan.title})';
    notifyListeners();
  }

  void clearPendingCalcPreset() {
    _pendingCalcSqFt = null;
    _pendingCalcFloors = null;
    _pendingCalcLabel = null;
  }
}
