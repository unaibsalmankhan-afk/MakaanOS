import 'package:flutter_test/flutter_test.dart';
import 'package:tameer_pro/main.dart';
import 'package:tameer_pro/models/app_models.dart';
import 'package:tameer_pro/models/consultation_models.dart';
import 'package:tameer_pro/models/qto_models.dart';
import 'package:tameer_pro/services/calculator_engine.dart';
import 'package:tameer_pro/services/drawing_qto_engine.dart';
import 'package:tameer_pro/services/live_rates_service.dart';
import 'package:tameer_pro/state/app_state.dart';

void main() {
  group('CalculatorEngine BOQ Tests', () {
    test('calculates 5 Marla Double Story grey vs finishing cost accurately', () {
      final area = CalculatorEngine.computeCoveredArea(
        singleFloorSqFt: 1020,
        floors: 2,
        includeBasement: false,
        includeMumty: true,
      );
      expect(area, closeTo(2077.6, 0.1));

      final greyOnly = CalculatorEngine.calculate(
        coveredAreaSqFt: area,
        includeFinishing: false,
        quality: ConstructionQuality.standard,
        rates: const MaterialRateCard(),
      );
      expect(greyOnly.finishingCost, 0);
      expect(greyOnly.cementBags, greaterThan(800));
      expect(greyOnly.bricksCount, greaterThan(55000));
      expect(greyOnly.totalCost, equals(greyOnly.greyStructureCost));

      final complete = CalculatorEngine.calculate(
        coveredAreaSqFt: area,
        includeFinishing: true,
        quality: ConstructionQuality.standard,
        rates: const MaterialRateCard(),
      );
      expect(complete.finishingCost, greaterThan(0));
      expect(complete.totalCost, greaterThan(greyOnly.totalCost));
    });
  });

  group('DrawingQtoEngine DWG / DXF / PDF Tests', () {
    test('parses DWG header, PDF pages, DXF LINE vectors & calculates QTO BOQ', () {
      final dwgDoc = DrawingQtoEngine.parseDrawingBytes(
        fileName: 'plot_5_marla.dwg',
        bytes: 'AC1032_binary_sample'.codeUnits,
      );
      expect(dwgDoc.format, DrawingFormat.dwg);
      expect(dwgDoc.detectedVersion, contains('2018'));

      final pdfDoc = DrawingQtoEngine.parseDrawingBytes(
        fileName: 'submission_plan.pdf',
        bytes: '%PDF-1.7\n/Type /Page\n/Type /Page\n'.codeUnits,
      );
      expect(pdfDoc.format, DrawingFormat.pdf);
      expect(pdfDoc.pageCount, 2);

      const dxfSample =
          '0\nSECTION\n2\nENTITIES\n0\nLINE\n8\nA-WALL\n10\n0\n20\n0\n11\n25\n21\n0\n0\nLINE\n8\nA-WALL\n10\n25\n20\n0\n11\n25\n21\n45\n0\nENDSEC\n0\nEOF';
      final dxfDoc = DrawingQtoEngine.parseDrawingBytes(
        fileName: 'walls.dxf',
        bytes: dxfSample.codeUnits,
      );
      expect(dxfDoc.format, DrawingFormat.dxf);
      expect(dxfDoc.detectedLayers, contains('A-WALL'));
      expect(dxfDoc.measurements.first.value, closeTo(70.0, 0.1));

      final qto = DrawingQtoEngine.calculateQto(
        doc: dwgDoc,
        rates: const MaterialRateCard(),
      );
      expect(qto.totalBricks, greaterThan(10000));
      expect(qto.totalCementBags, greaterThan(100));
      expect(qto.steelKg, greaterThan(1000));
      expect(qto.totalEstimatedCost, greaterThan(500000));

      final csv = DrawingQtoEngine.exportBoqCsv(dwgDoc, qto);
      expect(csv, contains('plot_5_marla.dwg'));
      expect(csv, contains('TOTAL'));
    });
  });

  group('AppState Operations', () {
    test('adds expense, toggles attendance, sends quote & adds QTO takeoff', () {
      final state = AppState();
      final projectId = state.activeProject.id;
      final initialExpenses = state.activeProject.expenses.length;

      state.addExpense(
        projectId,
        ExpenseItem(
          id: 'test-exp',
          title: '50 Bags Bestway Cement',
          category: 'Material',
          amount: 71000,
          date: DateTime.now(),
          isPaid: false,
          vendor: 'Test Depot',
        ),
      );
      expect(state.activeProject.expenses.length, initialExpenses + 1);

      final worker = state.activeProject.workers.first;
      final oldStatus = worker.todayStatus;
      state.cycleWorkerAttendance(projectId, worker.id);
      expect(state.activeProject.workers.first.todayStatus, isNot(oldStatus));

      state.sendQuoteRequest(
        listing: state.listings.first,
        clientNote: 'Need quote for 5 Marla grey structure',
      );
      expect(state.quotes.length, 1);

      final drwId = state.activeDrawing.id;
      final initialCount = state.activeDrawing.measurements.length;
      state.addTakeoffMeasurement(
        drwId,
        const TakeoffMeasurement(
          id: 'tm-1',
          label: 'Extra Boundary Wall',
          type: TakeoffItemType.outerWall9Inch,
          value: 40,
          heightOrThickness: 10.5,
        ),
      );
      expect(state.activeDrawing.measurements.length, initialCount + 1);

      final lahoreCrush = state.rateCard.crushPerCft;
      state.setCityAndRefreshLiveRates('Islamabad');
      expect(state.selectedCity, 'Islamabad');
      expect(state.rateCard.crushPerCft, lessThan(lahoreCrush));
      expect(
        state.ratesMonthLabel,
        equals(LiveRatesService.formatMonthYear(DateTime.now())),
      );

      // Easy Planning & Schedule cascading test
      final firstTask = state.scheduleTasks.first;
      final oldLastEnd = state.scheduleTasks.last.endDate;
      state.adjustScheduleTaskWeeks(firstTask.id, 2);
      expect(
        state.scheduleTasks.last.endDate.difference(oldLastEnd).inDays,
        equals(14),
      );
      final oldTaskStatus = state.scheduleTasks.first.status;
      state.cycleScheduleTaskStatus(firstTask.id);
      expect(state.scheduleTasks.first.status, isNot(oldTaskStatus));

      // Subscription & 1-to-1 Expert Consultation test
      expect(
        ConsultationCatalog.developerSupportEmail,
        equals('unaibsalmankhan@gmail.com'),
      );
      state.activateSubscription(SubscriptionTier.builderPro);
      expect(state.remainingConsultCredits, equals(2));
      state.bookExpertConsultation(
        expert: ConsultationCatalog.experts.first,
        dateLabel: '30 Dec 2026',
        timeSlot: '02:00 PM',
        mode: 'Video Call (1-to-1)',
        topic: '5 Marla structural drawing review',
      );
      expect(state.bookings.length, 1);
      expect(state.bookings.first.coveredBySubscription, isTrue);
      expect(state.remainingConsultCredits, equals(1));
    });
  });

  testWidgets('TameerPro app navigates across all 5 modules including DWG/PDF QTO & Schedule', (tester) async {
    final appState = AppState();
    await tester.pumpWidget(TameerProApp(appState: appState));

    expect(find.text('TameerPro'), findsOneWidget);

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Rates'), findsOneWidget);

    await tester.tap(find.text('Site Khata'));
    await tester.pumpAndSettle();
    expect(find.text('Khata / Bills'), findsOneWidget);
    expect(find.text('Labor Hazri'), findsOneWidget);
    expect(find.text('Schedule / Plan'), findsOneWidget);

    await tester.tap(find.text('Market'));
    await tester.pumpAndSettle();
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Materials'), findsOneWidget);

    await tester.tap(find.text('QTO & Plans'));
    await tester.pumpAndSettle();
    expect(find.text('DWG/PDF QTO'), findsOneWidget);
    expect(find.text('2D House Maps'), findsOneWidget);
    expect(find.text('Calibrate Scale'), findsOneWidget);
  });
}
