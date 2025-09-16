import 'package:flip_board/flip_clock.dart';
import 'package:flutter/material.dart';

/// An example page to show a [FlipClock]
///
/// Colors are use ThemeData and are customized at constructor level.
/// Demonstrates both 24-hour and 12-hour format options.
class FlipClockPage extends StatelessWidget {
  const FlipClockPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSwatch(primarySwatch: Colors.amber);
    return Theme(
      data: ThemeData.from(colorScheme: colors),
      child: Scaffold(
        backgroundColor: Colors.grey[900],
        appBar: AppBar(
          title: const Text('Flip Clock'),
          backgroundColor: colors.background,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 24-hour format clock
              Column(
                children: [
                  const Text(
                    '24-Hour Format',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.onPrimary,
                      borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: FlipClock(
                      digitSize: 54.0,
                      width: 46.0,
                      height: 62.0,
                      separatorColor: colors.primary,
                      hingeColor: Colors.black,
                      is24HourFormat: true,
                    ),
                  ),
                ],
              ),
              // 12-hour format clock with AM/PM
              Column(
                children: [
                  const Text(
                    '12-Hour Format with AM/PM',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.onPrimary,
                      borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: FlipClock(
                      digitSize: 54.0,
                      width: 46.0,
                      height: 62.0,
                      separatorColor: colors.primary,
                      hingeColor: Colors.black,
                      is24HourFormat: false,
                      showAmPm: true,
                    ),
                  ),
                ],
              ),
              // 12-hour format clock without AM/PM
              Column(
                children: [
                  const Text(
                    '12-Hour Format (no AM/PM)',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.onPrimary,
                      borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: FlipClock(
                      digitSize: 54.0,
                      width: 46.0,
                      height: 62.0,
                      separatorColor: colors.primary,
                      hingeColor: Colors.black,
                      is24HourFormat: false,
                      showAmPm: false,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
