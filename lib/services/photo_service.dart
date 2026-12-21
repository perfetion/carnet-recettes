import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// SERVICE : prend une photo avec la caméra.
/// La photo d'image_picker est dans un dossier TEMPORAIRE que le système peut
/// vider. On la copie donc dans le dossier privé de l'application, pour
/// qu'elle reste disponible après la fermeture de l'app.
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  /// Renvoie le chemin PERMANENT de la photo, ou null si l'utilisateur annule.
  /// En cas de problème (caméra indisponible, disque plein...), l'exception
  /// remonte : c'est le ViewModel qui l'attrape et affiche un message.
  Future<String?> takePhoto() async {
    final XFile? shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280, // réduit la taille du fichier
      imageQuality: 80,
    );
    if (shot == null) return null; // annulation : rien à faire

    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'plat_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(shot.path).copy(p.join(dir.path, fileName));
    return saved.path;
  }
}
