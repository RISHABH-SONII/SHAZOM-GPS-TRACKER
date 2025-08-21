import 'package:get/get.dart';

class ReportCategoryModuleController extends GetxController{
  final List<Map<String,dynamic>> reportOptions = [
    {
      'label':'Ignition Report','image':'assets/images/colorful_icon/ignition_report.png',
    },
    {
      'label':'AC Report','image':'assets/images/colorful_icon/ac_report.png',
    },
    {
      'label':'Trip Report','image':'assets/images/colorful_icon/trip_report.png',
    },
    {
      'label':'Stoppage Report','image':'assets/images/colorful_icon/stoppage_report.png',
    },
    {
      'label':'Summary Report','image':'assets/images/colorful_icon/summary_report.png',
    },
    {
      'label':'Daily Report','image':'assets/images/colorful_icon/daily_report.png',
    },
    {
      'label':'OverSpeed Report','image':'assets/images/colorful_icon/speed_report.png',
    },
    {
      'label':'Geofence Report','image':'assets/images/colorful_icon/geofence.png',
    },
  ];
}