/// Kategorija vježbe vlastitom težinom.
enum ExerciseCategory {
  push('Potisak'),
  pull('Povlačenje'),
  legs('Noge'),
  core('Trup'),
  fullBody('Cijelo tijelo');

  const ExerciseCategory(this.label);

  /// Naziv kategorije za prikaz u sučelju.
  final String label;
}

/// Vježba iz kataloga vježbi (npr. sklekovi, zgibovi, čučnjevi).
class Exercise {
  const Exercise({
    this.id,
    required this.name,
    required this.category,
    this.description,
    this.isTimed = false,
  });

  /// Identifikator iz baze; `null` dok vježba nije spremljena.
  final int? id;
  final String name;
  final ExerciseCategory category;
  final String? description;

  /// `true` za vježbe koje se mjere trajanjem (npr. izdržaj u planku), a ne ponavljanjima.
  final bool isTimed;
}
