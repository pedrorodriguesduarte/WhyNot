import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:why_not/core/utils/labels.dart';

void main() {
  test('segue o idioma do aparelho nas labels da quest', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final pt = await AppLocalizations.delegate.load(const Locale('pt'));
    final es = await AppLocalizations.delegate.load(const Locale('es'));

    expect(en.difficultyLabel('EASY'), 'Easy');
    expect(pt.difficultyLabel('EASY'), 'Fácil');
    expect(es.difficultyLabel('EASY'), 'Fácil');
    expect(difficultyLabel('MEDIUM'), isNotEmpty);
    expect(sourceLabel('SYSTEM'), 'Quest');
    expect(sourceLabel('USER'), isNotEmpty);
    expect(pt.proofLabel('PHOTO_GPS'), 'Foto + GPS');
    expect(en.placeLabel('store'), 'Store');
    expect(pt.placeLabel('store'), 'Loja');
  });
}
