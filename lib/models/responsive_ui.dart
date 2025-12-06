import 'package:flutter/material.dart';

class ResponsiveUI {
static double getWidth(BuildContext context, double percent) {
return MediaQuery.of(context).size.width / 100 * percent;
}
}
