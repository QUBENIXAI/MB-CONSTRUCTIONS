import 'package:go_router/go_router.dart';
import '../features/approvals/approvals_screen.dart';
import '../features/attendance/attendance_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/cash/cash_screen.dart';
import '../features/estimates/estimate_screen.dart';
import '../features/expenses/expense_screen.dart';
import '../features/home/home_shell.dart';
import '../features/home/today_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/sites/site_detail_screen.dart';
import '../features/sites/sites_screen.dart';
import '../features/staff_log/my_day_screen.dart';
import '../features/survey/survey_screen.dart';
import '../features/sync/sync_status_screen.dart';
import '../features/workers/register_worker_screen.dart';
import '../features/workers/workers_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => HomeShell(child: child),
      routes: [
        GoRoute(
          path: '/today',
          builder: (context, state) => const TodayScreen(),
        ),
        GoRoute(
          path: '/approvals',
          builder: (context, state) => const ApprovalsScreen(),
        ),
        GoRoute(
          path: '/sites',
          builder: (context, state) => const SitesScreen(),
        ),
        GoRoute(
          path: '/cash',
          builder: (context, state) => const CashScreen(),
        ),
        GoRoute(
          path: '/more',
          builder: (context, state) => const SyncStatusScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/sites/:code',
      builder: (context, state) => SiteDetailScreen(
        siteCode: state.pathParameters['code'] ?? 'BALIKUDA-04',
      ),
    ),
    GoRoute(
      path: '/attendance',
      builder: (context, state) => const AttendanceScreen(),
    ),
    GoRoute(
      path: '/expense/new',
      builder: (context, state) => const ExpenseScreen(),
    ),
    GoRoute(
      path: '/estimate/new',
      builder: (context, state) => const EstimateScreen(),
    ),
    GoRoute(
      path: '/survey/new',
      builder: (context, state) => const SurveyScreen(),
    ),
    GoRoute(
      path: '/progress',
      builder: (context, state) => const ProgressScreen(),
    ),
    GoRoute(
      path: '/workers',
      builder: (context, state) => const WorkersScreen(),
    ),
    GoRoute(
      path: '/workers/new',
      builder: (context, state) => const RegisterWorkerScreen(),
    ),
    GoRoute(
      path: '/my-day',
      builder: (context, state) => const MyDayScreen(),
    ),
    GoRoute(
      path: '/sync',
      builder: (context, state) => const SyncStatusScreen(),
    ),
  ],
);
