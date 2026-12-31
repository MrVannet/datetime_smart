import 'package:clock/clock.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../../themes/smart_datetime_theme.dart';
import '../../timezone/smart_timezone.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';

/// Picks an IANA timezone from a searchable list.
///
/// Search by city, region, abbreviation or offset ("+07:00").
class SmartTimezonePicker extends SmartPicker<String> {
  /// Creates a timezone picker.
  const SmartTimezonePicker({
    super.key,
    super.value,
    super.controller,
    super.onChanged,
    super.onConfirm,
    super.onCancel,
    super.title,
    super.showSurface,
    super.style,
    super.locale,
    super.theme,
    super.enableAnimation,
    super.enableHaptics,
    this.zones,
    this.referenceDate,
    this.height = 360,
    this.use24HourFormat,
  });

  /// Zones offered; all of them when null.
  final List<String>? zones;

  /// Moment for which offsets are shown; now by default.
  final DateTime? referenceDate;

  /// Height of the list.
  final double height;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Opens a modal picker. Completes with a zone name, or null if cancelled.
  static Future<String?> show({
    required BuildContext context,
    String? initialTimezone,
    List<String>? zones,
    DateTime? referenceDate,
    bool? use24HourFormat,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<String>(
    context: context,
    initialValue: initialTimezone,
    title: (l) => title ?? l.selectTimezone,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartTimezonePicker(
      controller: value,
      zones: zones,
      referenceDate: referenceDate,
      use24HourFormat: use24HourFormat,
      height: (MediaQuery.sizeOf(context).height * 0.5).clamp(160, 420),
      showSurface: false,
    ),
  );

  @override
  State<SmartTimezonePicker> createState() => _SmartTimezonePickerState();
}

class _SmartTimezonePickerState
    extends SmartPickerState<String, SmartTimezonePicker> {
  final TextEditingController _query = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late List<SmartTimezoneInfo> _results = _search();

  DateTime get _moment => widget.referenceDate ?? clock.now();

  List<SmartTimezoneInfo> _search() {
    final allowed = widget.zones?.toSet();
    final results = [
      for (final zone in SmartTimezone.search(_query.text, at: _moment))
        if (allowed == null || allowed.contains(zone.name)) zone,
    ];
    // Keep the current choice in reach.
    final selected = results.indexWhere((zone) => zone.name == value);
    if (selected > 0) results.insert(0, results.removeAt(selected));
    return results;
  }

  void _onQueryChanged(String _) {
    setState(() => _results = _search());
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void didUpdateWidget(SmartTimezonePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zones != widget.zones ||
        oldWidget.referenceDate != widget.referenceDate) {
      _results = _search();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final s = scope.style;
    final l = scope.strings;
    final moment = _moment;
    final use24Hour = widget.use24HourFormat ?? scope.use24HourFormat;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: l.search,
          textField: true,
          // Works in both Material and Cupertino apps.
          child: CupertinoTextField(
            controller: _query,
            onChanged: _onQueryChanged,
            placeholder: l.search,
            autocorrect: false,
            style: s.body,
            placeholderStyle: s.body.copyWith(color: s.muted),
            cursorColor: s.primary,
            padding: EdgeInsets.all(s.tokens.spaceMd),
            prefix: Padding(
              padding: EdgeInsetsDirectional.only(start: s.tokens.spaceMd),
              child: Icon(Icons.search_rounded, color: s.muted, size: 20),
            ),
            decoration: BoxDecoration(
              color: s.fill,
              borderRadius: BorderRadius.circular(s.controlRadius),
              border: Border.all(color: s.outline),
            ),
          ),
        ),
        Semantics(
          liveRegion: true,
          label: l.results(_results.length),
          child: SizedBox(height: s.tokens.spaceSm),
        ),
        SizedBox(
          height: widget.height,
          child: _results.isEmpty
              ? Center(child: Text(l.noResults, style: s.caption))
              : ListView.builder(
                  controller: _scroll,
                  padding: EdgeInsets.zero,
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final zone = _results[index];
                    final time = SmartTimezone.convert(moment, zone.name);
                    return _ZoneTile(
                      zone: zone,
                      time: l.formatTime(time, use24Hour: use24Hour),
                      isSelected: zone.name == value,
                      onTap: () => select(zone.name),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ZoneTile extends StatelessWidget {
  const _ZoneTile({
    required this.zone,
    required this.time,
    required this.isSelected,
    required this.onTap,
  });

  final SmartTimezoneInfo zone;
  final String time;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final l = scope.strings;
    final offset = l.localizeDigits(zone.offsetLabel);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SmartTappable(
        onTap: onTap,
        selected: isSelected,
        semanticLabel: [
          zone.city,
          if (zone.region.isNotEmpty) zone.region,
          offset,
          if (zone.isDst) l.daylightSaving,
          time,
        ].join(', '),
        builder: (context, state) => AnimatedContainer(
          duration: scope.animation.press,
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.symmetric(
            horizontal: s.tokens.spaceMd,
            vertical: s.tokens.spaceSm,
          ),
          decoration: BoxDecoration(
            color: isSelected || state.hovered
                ? s.primaryTint
                : s.fill.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(s.controlRadius),
            border: Border.all(
              color: isSelected ? s.primary : s.primary.withValues(alpha: 0),
            ),
          ),
          child: Row(
            children: [
              if (isSelected)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: s.tokens.spaceSm),
                  child: Icon(Icons.check_rounded, size: 20, color: s.primary),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zone.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s.text(15, weight: FontWeight.w600),
                    ),
                    Text(
                      [
                        if (zone.region.isNotEmpty) zone.region,
                        offset,
                        if (zone.isDst) 'DST',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s.text(12, color: s.muted),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(time, style: s.text(15, weight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
