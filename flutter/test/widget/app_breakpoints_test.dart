import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/core/design_system/tokens/app_breakpoints.dart';

void main() {
  Future<void> pumpAtWidth(WidgetTester tester, double width, void Function(BuildContext context) probe) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: Builder(builder: (context) {
          probe(context);
          return const SizedBox.shrink();
        }),
      ),
    );
  }

  testWidgets('isWide is false below the breakpoint and true at or above it', (tester) async {
    bool? narrowResult;
    bool? wideResult;
    bool? exactResult;

    await pumpAtWidth(tester, AppBreakpoints.wide - 1, (context) => narrowResult = AppBreakpoints.isWide(context));
    await pumpAtWidth(tester, AppBreakpoints.wide + 100, (context) => wideResult = AppBreakpoints.isWide(context));
    await pumpAtWidth(tester, AppBreakpoints.wide, (context) => exactResult = AppBreakpoints.isWide(context));

    expect(narrowResult, isFalse);
    expect(wideResult, isTrue);
    expect(exactResult, isTrue); // the breakpoint itself counts as wide
  });

  testWidgets('columnsFor never returns fewer than minColumns even on a very narrow screen', (tester) async {
    int? columns;
    await pumpAtWidth(
      tester,
      200,
      (context) => columns = AppBreakpoints.columnsFor(context, minColumns: 2, maxColumns: 5, targetItemWidth: 260),
    );

    expect(columns, 2);
  });

  testWidgets('columnsFor never exceeds maxColumns even on a very wide screen', (tester) async {
    int? columns;
    await pumpAtWidth(
      tester,
      4000,
      (context) => columns = AppBreakpoints.columnsFor(context, minColumns: 1, maxColumns: 4, targetItemWidth: 260),
    );

    expect(columns, 4);
  });

  testWidgets('columnsFor scales with width between the min and max bounds', (tester) async {
    int? columns;
    await pumpAtWidth(
      tester,
      900, // 900 / 300 = 3 exactly
      (context) => columns = AppBreakpoints.columnsFor(context, minColumns: 1, maxColumns: 6, targetItemWidth: 300),
    );

    expect(columns, 3);
  });
}
