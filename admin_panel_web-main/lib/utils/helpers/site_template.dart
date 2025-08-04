import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SiteTemplate extends StatelessWidget{
  const SiteTemplate({super.key, this.desktop, this.tablet, this.mobile, required this.useLayout});

  final Widget? desktop;

  final Widget? tablet;

  final Widget? mobile;

  final bool useLayout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(

    );
  }
}