// ssc1_app/lib/screens/biographie/biographie_home.dart

import 'package:flutter/material.dart';

import 'identite_screen.dart';
import 'residence_screen.dart';
import '../acquisition/acquisition_list.dart';
import 'reference_screen.dart';
import 'evenement_list.dart';

class BiographieHome extends StatelessWidget {
  const BiographieHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _menuButton(context, "Identité", const IdentiteScreen()),
              const SizedBox(height: 12),

              _menuButton(context, "Événements", EvenementList()),
              const SizedBox(height: 12),

              _menuButton(context, "Acquisitions", AcquisitionList()),
            ],
          ),

          const SizedBox(width: 20),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _menuButton(context, "Résidences", const ResidencesScreen()),
              const SizedBox(height: 12),

              _menuButton(context, "Références", const ReferencesScreen()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuButton(BuildContext context, String texte, Widget screen) {
    return SizedBox(
      width: 240,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        },
        child: Text(texte),
      ),
    );
  }
}
