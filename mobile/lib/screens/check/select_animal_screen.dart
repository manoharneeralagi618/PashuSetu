import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/labels.dart';
import '../../state/check_draft.dart';
import '../../state/farm.dart';
import '../../widgets/common.dart';
import '../animal_form_screen.dart';
import '../animals_tab.dart';
import 'check_scaffold.dart';
import 'photos_screen.dart';

class SelectAnimalScreen extends StatelessWidget {
  const SelectAnimalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final farm = context.watch<FarmState>();
    final draft = context.watch<CheckDraft>();

    return CheckScaffold(
      step: 1,
      title: t.whichAnimal,
      bottom: PrimaryButton(
        label: t.next,
        icon: Icons.arrow_forward,
        onPressed: draft.animal == null
            ? null
            : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PhotosScreen())),
      ),
      children: [
        for (final a in farm.animals) ...[
          AnimalTile(a, selected: draft.animal?.id == a.id, onTap: () => draft.selectAnimal(a)),
          const SizedBox(height: 10),
        ],
        OutlinedButton.icon(
          onPressed: () async {
            final created = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AnimalFormScreen()));
            if (created != null && context.mounted) context.read<CheckDraft>().selectAnimal(created);
          },
          icon: const Icon(Icons.add),
          label: Text(t.addAnimal),
        ),
      ],
    );
  }
}
