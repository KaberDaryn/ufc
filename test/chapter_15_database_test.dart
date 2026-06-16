import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/data/local/local_saved_repository.dart';
import 'package:ufc_app/data/local/ufc_database.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';

void main() {
  test(
    'Chapter 15 local database stores favorites and search history',
    () async {
      final database = UfcDatabase.memory();
      final repository = LocalSavedRepository(database);
      addTearDown(repository.close);

      final favorite = SavedItem(
        id: 'event:ufc-327',
        itemType: SavedItemType.event,
        slug: 'ufc-327',
        title: 'UFC 327',
        subtitle: 'Prochazka vs Ulberg',
        imageUrl: 'https://example.com/ufc-327.jpg',
        sourceUrl: 'https://www.ufc.com/event/ufc-327',
        createdAt: DateTime.utc(2026, 4, 1, 12),
      );

      await repository.saveFavorite(favorite);
      await repository.addSearchHistory('Makhachev', 'athletes');

      final favorites = await repository.loadFavorites();
      final searches = await repository.loadSearchHistory();

      expect(favorites.single.id, 'event:ufc-327');
      expect(searches.single.query, 'Makhachev');
      expect(searches.single.type, 'athletes');
    },
  );
}
