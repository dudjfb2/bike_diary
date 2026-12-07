import 'package:flutter/material.dart';
import 'ride_form_screen.dart';

/// Legacy entry point for adding a ride, redirects to [RideFormScreen].
class AddRideScreen extends StatelessWidget {
  const AddRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RideFormScreen();
  }
}
