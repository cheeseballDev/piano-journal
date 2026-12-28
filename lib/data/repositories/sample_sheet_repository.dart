import 'package:piano_journal/data/models/sheet_pdf.dart';
import 'package:piano_journal/data/repositories/sheet_repository.dart';

class SampleSheetRepository implements SheetRepository {
  const SampleSheetRepository();

  static const List<String> _titles = [
    'Arabesque No. 1',
    'Ave Maria',
    'Ballade No. 1',
    'Barcarolle',
    'Canon in D',
    'Clair de Lune',
    'Consolation No. 3',
    'Dance of the Sugar Plum Fairy',
    'Etude Op. 10 No. 3',
    'Fantaisie-Impromptu',
    'Für Elise',
    'Gnossienne No. 1',
    'Gymnopédie No. 1',
    'Hungarian Dance No. 5',
    'Hungarian Rhapsody No. 2',
    'Impromptu Op. 90 No. 3',
    'Intermezzo Op. 118 No. 2',
    'Invention No. 1',
    'Liebestraum No. 3',
    'Lullaby',
    'Maple Leaf Rag',
    'Mazurka Op. 17 No. 4',
    'Minuet in G',
    'Moment Musical No. 3',
    'Moonlight Sonata',
    'Nocturne Op. 9 No. 2',
    'Ode to Joy',
    'Pathétique Sonata',
    'Pavane',
    'Polonaise in A',
    'Prelude in C',
    'Prelude in E minor',
    'Raindrop Prelude',
    'Rêverie',
    'Rondo alla Turca',
    'Sicilienne',
    'Solfeggietto',
    'Sonata in C',
    'Swan Lake Theme',
    'The Entertainer',
    'Träumerei',
    'Turkish March',
    'Waltz in A minor',
    'Waltz of the Flowers',
    'Wedding March',
  ];

  @override
  Future<List<SheetPdf>> fetchSheets() async {
    return [
      for (final (index, title) in _titles.indexed)
        SheetPdf(id: 'sample-$index', title: title),
    ];
  }
}
