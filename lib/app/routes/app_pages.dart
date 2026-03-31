import 'package:get/get.dart';
import 'package:shazomgps/app/modules/Geofences_module/Geofences_module_binding/Geofences_module_binding.dart';
import 'package:shazomgps/app/modules/add_alerts_module/add_alerts_module_binding.dart';
import 'package:shazomgps/app/modules/add_alerts_module/add_alerts_module_page.dart';
import 'package:shazomgps/app/modules/alerts_module/alerts_binding.dart';
import 'package:shazomgps/app/modules/dash_board_screen_module/dash_board_binding.dart';
import 'package:shazomgps/app/modules/dash_board_screen_module/dash_board_page.dart';
import 'package:shazomgps/app/modules/edit_alerts_module/edit_alerts_module_binding.dart';
import 'package:shazomgps/app/modules/edit_alerts_module/edit_alerts_module_page.dart';
import 'package:shazomgps/app/modules/forget_password_module/forget_module_binding/forget_module_binding.dart';
import 'package:shazomgps/app/modules/forget_password_module/forget_module_page/enter_email_page.dart';
import 'package:shazomgps/app/modules/forget_password_module/forget_module_page/reset_password_page.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_binding.dart';
import 'package:shazomgps/app/modules/report_category_module/report_category_module_screen.dart';
import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_binding.dart';
import 'package:shazomgps/app/modules/report_category_module/report_module/report_module_screen.dart';
import 'package:shazomgps/app/modules/services_module/Services_module_page/Services_module_page.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/events_page/events_page_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/events_page/events_page_screen.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/components/record_page/history_route_record_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/components/record_page/history_route_record_screen.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/history_page_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/history_page/history_page_screen.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/playback_page/playback_page_screen.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/services_page/more_page_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/services_page/more_page_screen.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/summary_page/summary_page_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/components/summary_page/summary_page_screen.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_binding.dart';
import 'package:shazomgps/app/modules/track_vehicle_module/track_vehicle_page.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_bindings.dart';
import 'package:shazomgps/app/modules/vehicle_info_module/vehicle_info_page.dart';

import '../../app/modules/login_screen_module/login_screen_bindings.dart';
import '../../app/modules/login_screen_module/login_screen_page.dart';
import '../modules/Geofences_module/Geofences_module_binding/add_edit_geofence_binding.dart';
import '../modules/Geofences_module/Geofences_module_page/Geofences_module_page.dart';
import '../modules/Geofences_module/Geofences_module_page/add_edit_geofence_page.dart';
import '../modules/alerts_module/alerts_module_page.dart';

part './app_routes.dart';

abstract class AppPages {
  static var initialRoute = Routes.loginScreen;
  static final routes = [
    GetPage(
      name: Routes.loginScreen,
      page: () => LoginScreenPage(),
      binding: LoginScreenBinding(),
    ),
    GetPage(
      name: Routes.enterEmailScreen,
      page: () => EnterEmailPage(),
      binding: ForgetModuleBinding(),
    ),
    GetPage(
      name: Routes.resetPasswordScreen,
      page: () => ResetPasswordPage(),
      binding: ForgetModuleBinding(),
    ),
    GetPage(
      name: Routes.dashBoardScreen,
      page: () => DashBoardPage(),
      binding: DashBoardBinding(),
    ),
    GetPage(
      name: Routes.vehicleInfoScreen,
      page: () => VehicleInfoPage(),
      binding: VehicleInfoBinding(),
    ),
    GetPage(
      name: Routes.dashBoardReportCategoryScreen,
      page: () => ReportCategoryModuleScreen(),
      binding: ReportCategoryModuleBinding(),
    ),
    GetPage(
      name: Routes.dashBoardReportScreen,
      page: () => ReportModuleScreen(),
      binding: ReportModuleBinding(),
    ),
    GetPage(
      name: Routes.trackVehicleScreen,
      page: () => TrackPage(),
      binding: TrackBinding(),
    ),
    GetPage(
      name: Routes.playBackScreen,
      page: () => PlaybackPageScreen(
          deviceId: Get.arguments?['id'],
          vehicleName: Get.arguments?['name'],
          info: Get.arguments?['info']),
      binding: PlaybackPageBinding(),
    ),
    GetPage(
      name: Routes.historyPageScreen,
      page: () => HistoryPageScreen(),
      binding: HistoryPageBinding(),
    ),
    GetPage(
      name: Routes.historyRouteRecordScreen,
      page: () => HistoryRouteRecordScreen(),
      binding: HistoryRouteRecordBinding(),
    ),
    GetPage(
      name: Routes.summaryPageScreen,
      page: () => SummaryPageScreen(),
      binding: SummaryPageBinding(),
    ),
    GetPage(
      name: Routes.morePageScreen,
      page: () => const MorePageScreen(),
      binding: ServicePageBinding(),
    ),
    GetPage(
      name: Routes.eventsPageScreen,
      page: () => EventsPageScreen(),
      binding: EventsPageBinding(),
    ),
    GetPage(
      name: Routes.alertListScreen,
      page: () => AlertsModulePage(),
      binding: ConfigureAlertsBinding(),
    ),
    GetPage(
      name: Routes.addAlertScreen,
      page: () => AddAlertsModulePage(),
      binding: AddAlertsModuleBinding(),
    ),
    GetPage(
      name: Routes.editAlertScreen,
      page: () => EditAlertsModulePage(),
      binding: EditAlertsModuleBinding(),
    ),
    GetPage(
        name: Routes.geofenceScreen,
        page: () => GeofencesModulePage(),
        binding: GeofencesModuleBinding()),
    GetPage(
        name: Routes.addEditGeofenceScreen,
        page: () => AddEditGeofencePage(),
        binding: AddEditGeofenceBinding()),
    GetPage(
      name: Routes.servicesScreen,
      page: () => ServicesModulePage(),
      // binding: ServicesModuleBinding(), //
    ),
  ];
}
