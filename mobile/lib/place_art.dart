/// Cover photo and logo of a place, both bundled with the app.
class PlaceArt {
  const PlaceArt(this.cover, this.logo);

  final String cover;
  final String logo;
}

/// Invented places of the prototype. The backend has no image fields yet, so
/// the app finds the pictures by the name of the place.
const _art = {
  'Atelier Haarwerk': PlaceArt(
    'assets/places/cover_atelier.jpg',
    'assets/places/logo_atelier.jpg',
  ),
  'Salon Salbei': PlaceArt(
    'assets/places/cover_salbei.jpg',
    'assets/places/logo_salbei.jpg',
  ),
  'Barber & Schere': PlaceArt(
    'assets/places/cover_barber.jpg',
    'assets/places/logo_barber.jpg',
  ),
  'Trattoria Il Mattarello': PlaceArt(
    'assets/places/cover_mattarello.jpg',
    'assets/places/logo_mattarello.jpg',
  ),
  'Bowl & Soul': PlaceArt(
    'assets/places/cover_bowl.jpg',
    'assets/places/logo_bowl.jpg',
  ),
};

PlaceArt? placeArt(String name) => _art[name];
