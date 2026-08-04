/// Tipo de contenido de catálogo.
enum MediaType { movie, tv }

/// Referencia a una pieza de contenido para claves de Firestore.
///
/// Las películas usan el id directamente y las series el prefijo `tv_<id>`,
/// de modo que un id de TMDB no colisione entre tipos de contenido.
class MediaRef {
  const MediaRef(this.type, this.id);

  final MediaType type;
  final int id;

  String get key => type == MediaType.movie ? '$id' : 'tv_$id';

  bool get isTv => type == MediaType.tv;
}

MediaRef parseMediaKey(String key) {
  if (key.startsWith('tv_')) {
    return MediaRef(MediaType.tv, int.tryParse(key.substring(3)) ?? 0);
  }
  return MediaRef(MediaType.movie, int.tryParse(key) ?? 0);
}
