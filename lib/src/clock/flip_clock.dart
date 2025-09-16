import 'dart:async';

import 'package:flutter/material.dart';

import '../../flip_widget.dart';
import 'flip_clock_builder.dart';

/// FlipClock display with current time.
///
/// Display a row of [FlipWidget] to show the current time digits,
/// this digits are refreshed by a stream of [DateTime].now() instances.
/// Since FlipWidget animates only changes, just digits that actually
/// change between seconds are flipped.
class FlipClock extends StatelessWidget {
  /// FlipClock constructor.
  ///
  /// Parameters define clock digits and flip panel appearance.
  /// - flipDirection defaults to AxisDirection.down.
  /// - flipCurve defaults to FlipWidget.bounceFastFlip when direction is down, to FlipWidget.defaultFlip otherwise
  /// - is24HourFormat defaults to true (24-hour format). Set to false for 12-hour format.
  /// - showAmPm defaults to false. Set to true to show AM/PM indicator when using 12-hour format.
  /// - digitColor and separatorColor defaults to colorScheme.onPrimary.
  /// - backgroundColor defauts to colorScheme.primary.
  /// - separatorWidth defaults to width / 3.
  /// - separatorColor defaults to colorScheme.onPrimary.
  /// - separatorBackground defaults to null (transparent).
  /// - showBorder can be set or defaults to true if boderColor or borderWidth is set
  /// - borderWidth defaults to 1.0 when a borderColor is set
  /// - borderColor defaults to colorScheme.onPrimary when a width is set.
  /// - borderRadius defaults to Radius.circular(4.0)
  /// - hingeWidth defaults to 0.8
  /// - hindeLength defaults to CrossAxis size
  /// - hingeColor defaults to null (transparent)
  /// - digitSpacing defaults to horizontal: 2.0
  FlipClock({
    Key? key,
    required double digitSize,
    required double width,
    required double height,
    AxisDirection flipDirection = AxisDirection.down,
    this.showSeconds = true,
    this.is24HourFormat = true,
    this.showAmPm = false,
    Curve? flipCurve,
    Color? digitColor,
    Color? backgroundColor,
    double? separatorWidth,
    Color? separatorColor,
    Color? separatorBackgroundColor,
    bool? showBorder,
    double? borderWidth,
    Color? borderColor,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(4.0)),
    double hingeWidth = 0.8,
    double? hingeLength,
    Color? hingeColor,
    EdgeInsets digitSpacing = const EdgeInsets.symmetric(horizontal: 2.0),
  })  : assert(hingeLength == null || hingeWidth == 0.0 && hingeLength == 0.0 || hingeWidth > 0.0 && hingeLength > 0.0),
        assert((borderWidth == null && borderColor == null) || (showBorder == null || showBorder == true)),
        _displayBuilder = FlipClockBuilder(
          digitSize: digitSize,
          width: width,
          height: height,
          flipDirection: flipDirection,
          flipCurve:
              flipCurve ?? (flipDirection == AxisDirection.down ? FlipWidget.bounceFastFlip : FlipWidget.defaultFlip),
          digitColor: digitColor,
          backgroundColor: backgroundColor,
          separatorWidth: separatorWidth ?? width / 3.0,
          separatorColor: separatorColor,
          separatorBackgroundColor: separatorBackgroundColor,
          showBorder: showBorder ?? (borderColor != null || borderWidth != null),
          borderWidth: borderWidth,
          borderColor: borderColor,
          borderRadius: borderRadius,
          hingeWidth: hingeWidth,
          hingeLength: hingeWidth == 0.0
              ? 0.0
              : hingeLength ??
                  (flipDirection == AxisDirection.down || flipDirection == AxisDirection.up ? width : height),
          hingeColor: hingeColor,
          digitSpacing: digitSpacing,
        ),
        super(key: key);

  /// Builder with common code for all FlipClock types.
  ///
  /// This builder is created with most of my constructor parameters
  final FlipClockBuilder _displayBuilder;

  final bool showSeconds;

  /// Whether to display time in 24-hour format (true) or 12-hour format (false).
  /// Defaults to true for backward compatibility.
  final bool is24HourFormat;

  /// Whether to show AM/PM indicator when using 12-hour format.
  /// Only has effect when is24HourFormat is false. Defaults to false.
  final bool showAmPm;

  @override
  Widget build(BuildContext context) {
    final initValue = DateTime.now();
    final timeStream = Stream<DateTime>.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now(),
    ).asBroadcastStream();

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildHourDisplay(timeStream, initValue),
        _displayBuilder.buildSeparator(context),
        _buildMinuteDisplay(timeStream, initValue),
        if (showSeconds) ...[
          _displayBuilder.buildSeparator(context),
          _buildSecondDisplay(timeStream, initValue),
        ],
        if (!is24HourFormat && showAmPm) ...[
          const SizedBox(width: 8.0),
          _buildAmPmDisplay(timeStream, initValue),
        ],
      ],
    );
  }

  Widget _buildHourDisplay(Stream<DateTime> timeStream, DateTime initValue) =>
      _displayBuilder.buildTimePartDisplay(
          timeStream.map((time) => is24HourFormat ? time.hour : _convertTo12Hour(time.hour)), 
          is24HourFormat ? initValue.hour : _convertTo12Hour(initValue.hour));

  Widget _buildMinuteDisplay(Stream<DateTime> timeStream, DateTime initValue) =>
      _displayBuilder.buildTimePartDisplay(timeStream.map((time) => time.minute), initValue.minute);

  Widget _buildSecondDisplay(Stream<DateTime> timeStream, DateTime initValue) =>
      _displayBuilder.buildTimePartDisplay(timeStream.map((time) => time.second), initValue.second);

  Widget _buildAmPmDisplay(Stream<DateTime> timeStream, DateTime initValue) {
    return StreamBuilder<DateTime>(
      stream: timeStream,
      initialData: initValue,
      builder: (context, snapshot) {
        final time = snapshot.data ?? initValue;
        final isAm = time.hour < 12;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
          decoration: BoxDecoration(
            color: _displayBuilder.backgroundColor ?? Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(4.0),
            border: _displayBuilder.showBorder
                ? Border.all(
                    color: _displayBuilder.borderColor ?? Theme.of(context).colorScheme.onPrimary,
                    width: _displayBuilder.borderWidth ?? 1.0,
                  )
                : null,
          ),
          child: Text(
            isAm ? 'AM' : 'PM',
            style: TextStyle(
              fontSize: _displayBuilder.digitSize * 0.4,
              fontWeight: FontWeight.bold,
              color: _displayBuilder.digitColor ?? Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        );
      },
    );
  }

  /// Converts 24-hour format (0-23) to 12-hour format (1-12).
  int _convertTo12Hour(int hour24) {
    if (hour24 == 0) return 12; // 12 AM
    if (hour24 <= 12) return hour24; // 1 AM - 12 PM
    return hour24 - 12; // 1 PM - 11 PM
  }
}
