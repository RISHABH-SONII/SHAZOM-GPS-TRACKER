import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shazomgps/app/data_models/vehicleList/vehicle_response_model.dart' show Items;
import 'package:shazomgps/app/modules/vehicle_info_module/components/dash.dart';
import 'package:shazomgps/app/theme/app_colors.dart';
import 'package:shazomgps/app/utils/common.dart';
import 'package:shazomgps/app/utils/utils.dart';

/// Displays a single vehicle's status card in the vehicle list.
class VehicleCardWidget extends StatelessWidget {
  final Items vehicle;
  final String groupName;
  final int count;

  const VehicleCardWidget({
    super.key,
    required this.vehicle,
    required this.groupName,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final status = _VehicleStatus.resolve(
      groupName: groupName,
      iconColor: vehicle.iconColor,
    );

    final speedText =
        vehicle.speed?.toStringAsFixed(0).padLeft(2, '0') ?? '00';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Left accent bar ──────────────────────────────────────────
              Container(width: 4, color: status.color),

              // ── Vehicle icon + speed column ──────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 6, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: AssetImage(status.imagePath),
                          fit: BoxFit.contain,
                          scale: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      speedText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        fontFamily: 'Digital-7-Regular',
                        color: ApplicationColors.blackColor2E,
                      ),
                    ),
                    const Text(
                      'kmph',
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Poppins-Regular',
                        color: ApplicationColors.lightBlack,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Divider ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Colors.grey.shade200,
                ),
              ),

              // ── Vehicle info column ──────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Vehicle name row
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/car_icon.png',
                            scale: 6,
                            color: status.color,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              vehicle.name?.toUpperCase() ?? '',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.only(left: 5),
                        child: Dash(
                          direction: Axis.vertical,
                          length: 10,
                          dashLength: 2,
                          dashColor: Color(0xFFCCCCCC),
                        ),
                      ),

                      // Status row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CommonWidget().iconsDots(status: status.dotKey),
                          const SizedBox(width: 6),
                          Flexible(
                            child: RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.black87,
                                  fontFamily: 'Poppins-Regular',
                                ),
                                children: [
                                  TextSpan(
                                    text: status.sinceLabel,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  TextSpan(
                                    text: _formatDate(
                                        vehicle.time?.toString()),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.only(left: 5),
                        child: Dash(
                          direction: Axis.vertical,
                          length: 10,
                          dashLength: 2,
                          dashColor: Color(0xFFCCCCCC),
                        ),
                      ),

                      // Timestamp row
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/clock_icon_vehicle_Page.png',
                            scale: 7,
                            color: ApplicationColors.lightBlack,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              vehicle.time != null && vehicle.time != ''
                                  ? _formatDate(vehicle.time.toString())
                                  : ' --- ',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 10,
                                color: ApplicationColors.lightBlack,
                                fontWeight: FontWeight.w400,
                                fontFamily: 'Poppins-Regular',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Tap arrow hint ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Center(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey.shade300,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  // Output format — created once as a static final, not on every build.
  static final _outFmt = DateFormat('MMM dd,yyyy hh:mm:ss a');

  // Input format instances — also created once and reused.
  static final _fmtYmdAmPm   = DateFormat('yyyy-MM-dd hh:mm:ss a');
  static final _fmtDmySlash  = DateFormat('dd/MM/yyyy hh:mm:ss a');
  static final _fmtMdySlash  = DateFormat('MM/dd/yyyy hh:mm:ss a');
  static final _fmtDmyDash   = DateFormat('dd-MM-yyyy hh:mm:ss a');
  static final _fmtMdyDash   = DateFormat('MM-dd-yyyy hh:mm:ss a');

  /// Formats a raw date string for display.
  ///
  /// Previous implementation tried all 5 [DateFormat]s using exceptions as
  /// control flow — up to 6 throw/catch cycles per card per build, causing
  /// scroll jank with 50+ vehicles (R1 #6).
  ///
  /// Fix: detect the format structurally from character positions so at most
  /// one format is attempted in the happy path. `DateTime.tryParse()` handles
  /// ISO 8601 (`yyyy-MM-dd HH:mm:ss`) with zero exceptions.
  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final s = raw.trim();
    if (s.length < 10) return raw;

    DateTime? dt;

    // Character at index 4 distinguishes year-first (yyyy-…) from day/month-first.
    if (s.length > 4 && s[4] == '-') {
      // yyyy-MM-dd … format family
      final hasAmPm = s.endsWith('M') || s.endsWith('m'); // AM/PM/am/pm
      if (hasAmPm) {
        // 12-hour: yyyy-MM-dd hh:mm:ss a
        try { dt = _fmtYmdAmPm.parse(s); } catch (_) {}
      }
      // 24-hour ISO (e.g. "2024-01-15 14:30:00") — tryParse, zero exceptions
      dt ??= DateTime.tryParse(s);
    } else if (s.length > 2 && s[2] == '/') {
      // dd/MM/yyyy or MM/dd/yyyy
      try { dt = _fmtDmySlash.parse(s); } catch (_) {}
      if (dt == null) try { dt = _fmtMdySlash.parse(s); } catch (_) {}
    } else if (s.length > 2 && s[2] == '-') {
      // dd-MM-yyyy or MM-dd-yyyy
      try { dt = _fmtDmyDash.parse(s); } catch (_) {}
      if (dt == null) try { dt = _fmtMdyDash.parse(s); } catch (_) {}
    } else {
      // Unknown structure — last-resort ISO attempt
      dt = DateTime.tryParse(s);
    }

    return dt != null ? _outFmt.format(dt) : raw;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _VehicleStatus
// ─────────────────────────────────────────────────────────────────────────────

class _VehicleStatus {
  final String imagePath;
  final Color color;
  final String sinceLabel;
  final String dotKey;

  const _VehicleStatus({
    required this.imagePath,
    required this.color,
    required this.sinceLabel,
    required this.dotKey,
  });

  static const _base = 'assets/images/vehicle/navigatorIcons/';

  factory _VehicleStatus.resolve({
    required String groupName,
    required String? iconColor,
  }) {
    switch (groupName.toLowerCase()) {
      case 'running':
        return const _VehicleStatus(
          imagePath: '${_base}running_vehicles.png',
          color: ApplicationColors.darkGreen,
          sinceLabel: 'Running since ',
          dotKey: 'RUNNING',
        );
      case 'idle':
        return const _VehicleStatus(
          imagePath: '${_base}notReporting_vehicles.png',
          color: ApplicationColors.lightBlue2,
          sinceLabel: 'Idle since ',
          dotKey: 'IDLE',
        );
      case 'offline':
        return const _VehicleStatus(
          imagePath: '${_base}stopped_vehicles.png',
          color: ApplicationColors.lightRed,
          sinceLabel: 'Offline since ',
          dotKey: 'OFFLINE',
        );
      case 'stop':
        return const _VehicleStatus(
          imagePath: '${_base}idle_vehicles.png',
          color: ApplicationColors.lightYellow,
          sinceLabel: 'Stop since ',
          dotKey: 'STOP',
        );
      case 'blocked':
        return const _VehicleStatus(
          imagePath: '${_base}blocked_vehicles.png',
          color: ApplicationColors.lightBlack,
          sinceLabel: 'Blocked since ',
          dotKey: 'NO_DATA',
        );
      default:
        return _VehicleStatus._fromIconColor(iconColor);
    }
  }

  factory _VehicleStatus._fromIconColor(String? iconColor) {
    switch (iconColor?.toLowerCase()) {
      case 'green':
        return const _VehicleStatus(
          imagePath: '${_base}running_vehicles.png',
          color: ApplicationColors.darkGreen,
          sinceLabel: 'Running since ',
          dotKey: 'RUNNING',
        );
      case 'yellow':
        return const _VehicleStatus(
          imagePath: '${_base}idle_vehicles.png',
          color: ApplicationColors.lightYellow,
          sinceLabel: 'Stop since ',
          dotKey: 'STOP',
        );
      case 'red':
        return const _VehicleStatus(
          imagePath: '${_base}stopped_vehicles.png',
          color: ApplicationColors.lightRed,
          sinceLabel: 'Offline since ',
          dotKey: 'OFFLINE',
        );
      case 'blue':
        return const _VehicleStatus(
          imagePath: '${_base}notReporting_vehicles.png',
          color: ApplicationColors.lightBlue2,
          sinceLabel: 'Idle since ',
          dotKey: 'IDLE',
        );
      case 'black':
        return const _VehicleStatus(
          imagePath: '${_base}blocked_vehicles.png',
          color: ApplicationColors.lightBlack,
          sinceLabel: 'Blocked since ',
          dotKey: 'NO_DATA',
        );
      default:
        return const _VehicleStatus(
          imagePath: '${_base}blocked_vehicles.png',
          color: ApplicationColors.lightBlack,
          sinceLabel: 'N/A',
          dotKey: 'NO_DATA',
        );
    }
  }
}
