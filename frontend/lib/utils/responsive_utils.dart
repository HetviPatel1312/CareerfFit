import 'package:flutter/material.dart';

class ResponsiveUtils {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 768 && width < 1024;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return 16.0;
    if (isTablet(context)) return 24.0;
    return 32.0;
  }

  static double getResponsiveFontSize(BuildContext context, double baseFontSize) {
    if (isMobile(context)) return baseFontSize;
    if (isTablet(context)) return baseFontSize * 1.1;
    return baseFontSize * 1.2;
  }

  static int getResponsiveColumns(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }

  static EdgeInsets getResponsiveEdgeInsets(BuildContext context) {
    final padding = getResponsivePadding(context);
    return EdgeInsets.all(padding);
  }

  static double getResponsiveCardWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (isMobile(context)) return screenWidth - 32;
    if (isTablet(context)) return (screenWidth - 48) / 2;
    return (screenWidth - 64) / 3;
  }

  static Widget buildResponsiveGrid(BuildContext context, List<Widget> children) {
    final columns = getResponsiveColumns(context);
    final padding = getResponsivePadding(context);
    
    return Padding(
      padding: EdgeInsets.all(padding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
        ),
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
      ),
    );
  }

  static Widget buildResponsiveList(BuildContext context, List<Widget> children) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: getResponsiveEdgeInsets(context),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }

  static Widget buildResponsiveButton(
    BuildContext context, {
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isExpanded = false,
  }) {
    final button = ElevatedButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Icon(icon ?? Icons.arrow_forward, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          vertical: isMobile(context) ? 12 : 16,
          horizontal: isMobile(context) ? 16 : 24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );

    return isExpanded ? Expanded(child: button) : button;
  }

  static Widget buildResponsiveCard(
    BuildContext context, {
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    double? elevation,
    BorderRadius? borderRadius,
    Color? backgroundColor,
  }) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      child: Card(
        elevation: elevation ?? 4,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(16),
        ),
        color: backgroundColor,
        child: Padding(
          padding: padding ?? getResponsiveEdgeInsets(context),
          child: child,
        ),
      ),
    );
  }

  static Widget buildResponsiveText(
    BuildContext context,
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  static Widget buildResponsiveSpacing(BuildContext context, {double? height, double? width}) {
    return SizedBox(
      height: height ?? (isMobile(context) ? 16 : 24),
      width: width ?? 0,
    );
  }

  static Widget buildResponsiveContainer(
    BuildContext context, {
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    Color? color,
    BorderRadius? borderRadius,
    double? width,
    double? height,
  }) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? getResponsiveEdgeInsets(context),
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius ?? BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  static Widget buildResponsiveRow(
    BuildContext context, {
    required List<Widget> children,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    double? spacing,
  }) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: spacing != null
          ? children
              .expand((child) => [child, SizedBox(width: spacing)])
              .take(children.length * 2 - 1)
              .toList()
          : children,
    );
  }

  static Widget buildResponsiveColumn(
    BuildContext context, {
    required List<Widget> children,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    double? spacing,
  }) {
    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: spacing != null
          ? children
              .expand((child) => [child, SizedBox(height: spacing)])
              .take(children.length * 2 - 1)
              .toList()
          : children,
    );
  }
}
