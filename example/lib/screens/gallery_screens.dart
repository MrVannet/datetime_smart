import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../widgets/catalog.dart';
import '../widgets/demo_card.dart';
import '../widgets/page_list.dart';

/// Shows every catalogue entry of one section.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) => PageList(
    children: [
      for (final demo in catalog)
        if (demo.section == section) DemoCard(key: ValueKey(demo), demo: demo),
    ],
  );
}

class DatePickerGalleryScreen extends GalleryScreen {
  const DatePickerGalleryScreen({super.key})
    : super(section: AppSection.datePickers);
}

class TimePickerGalleryScreen extends GalleryScreen {
  const TimePickerGalleryScreen({super.key})
    : super(section: AppSection.timePickers);
}

class DateTimePickerGalleryScreen extends GalleryScreen {
  const DateTimePickerGalleryScreen({super.key})
    : super(section: AppSection.dateTimePickers);
}

class DateRangeGalleryScreen extends GalleryScreen {
  const DateRangeGalleryScreen({super.key}) : super(section: AppSection.ranges);
}

class CalendarGalleryScreen extends GalleryScreen {
  const CalendarGalleryScreen({super.key})
    : super(section: AppSection.calendars);
}

class ClockGalleryScreen extends GalleryScreen {
  const ClockGalleryScreen({super.key}) : super(section: AppSection.clocks);
}

class CountdownGalleryScreen extends GalleryScreen {
  const CountdownGalleryScreen({super.key})
    : super(section: AppSection.countdowns);
}

class StopwatchGalleryScreen extends GalleryScreen {
  const StopwatchGalleryScreen({super.key})
    : super(section: AppSection.stopwatches);
}

class TimezoneGalleryScreen extends GalleryScreen {
  const TimezoneGalleryScreen({super.key})
    : super(section: AppSection.timezones);
}
