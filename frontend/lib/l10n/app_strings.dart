import 'package:flutter/material.dart';
import 'locale_controller.dart';

/// Simple EN/ES strings for CattleGuard UI.
class S {
  S._(this._en);
  final bool _en;

  factory S.of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('en');
    return S._(locale.languageCode == 'en');
  }

  factory S.fromController(LocaleController c) => S._(c.isEnglish);

  String get appTagline => _en
      ? 'Early disease detection in cattle'
      : 'Detección temprana de enfermedades en ganado';

  String get landingHeadline => _en
      ? 'Early disease detection in cattle'
      : 'Detección temprana de enfermedades en ganado';

  String get landingSub => _en
      ? 'AI that analyzes cattle images and flags disease signs or wounds — with priority screening for screwworm (New World screwworm) indicators.'
      : 'IA que analiza imágenes de tu ganado y te alerta sobre signos de enfermedad o heridas. Prioridad: indicadores de gusano barrenador.';

  String get tryDemo => _en ? 'Try demo now' : 'Probar demo ahora';
  String get loadingDemo => _en ? 'Loading demo…' : 'Cargando demo…';
  String get enterApp => _en ? 'Enter the app' : 'Entrar a la app';
  String get tryInSeconds =>
      _en ? 'Try the analysis in seconds' : 'Prueba el análisis en segundos';
  String get demoError =>
      _en ? 'Could not load the demo' : 'Error al cargar el demo';

  String get whatWeDetect =>
      _en ? 'What we can detect' : 'Qué podemos detectar';
  String get whatWeDetectSub => _en
      ? 'Basic screening from RGB photos today. Results are decision support — not a veterinary diagnosis.'
      : 'Cribado básico a partir de fotos RGB. Es apoyo a la decisión, no un diagnóstico veterinario.';

  String get priorityFocus => _en ? 'Priority focus' : 'Enfoque prioritario';
  String get screwwormTitle => _en
      ? 'Screwworm (New World screwworm)'
      : 'Gusano barrenador';
  String get screwwormDesc => _en
      ? 'Wound and lesion screening that helps flag animals that may need urgent inspection for myiasis.'
      : 'Cribado de heridas y lesiones para marcar animales que pueden requerir inspección urgente por miasis.';

  String get diseasesTitle =>
      _en ? 'Disease / condition signs' : 'Signos de enfermedad / padecimiento';
  String get woundsTitle =>
      _en ? 'Wounds & lesions' : 'Heridas y lesiones';

  List<String> get diseaseItems => _en
      ? const [
          'Lumpy skin disease (lumpy)',
          'Skin abnormalities',
          'Dermatitis',
          'Contagious ecthyma (orf)',
          'Respiratory signs / BRD complex',
          'General contagious / disease indicators',
        ]
      : const [
          'Dermatosis nodular (Lumpy)',
          'Alteraciones cutáneas',
          'Dermatitis',
          'Ectima contagioso',
          'Signos respiratorios / complejo BRD',
          'Indicadores generales de enfermedad contagiosa',
        ];

  List<String> get woundItems => _en
      ? const [
          'Pressure wounds',
          'Ulcers',
          'Orthopaedic / limb-area lesions',
          'Cuts, burns, scratches',
          'General open wounds',
        ]
      : const [
          'Heridas por presión',
          'Úlceras',
          'Lesiones ortopédicas / en extremidades',
          'Cortes, quemaduras, rasguños',
          'Heridas abiertas en general',
        ];

  String get comingSoonThermal => _en
      ? 'Coming next: FLIR thermal in the diagnosis loop for field stations.'
      : 'Próximo: temperatura FLIR en el diagnóstico para estaciones de campo.';

  String get homeScanTitle =>
      _en ? 'Scan cattle with the camera' : 'Escanea ganado con la cámara';
  String get homeScanSub => _en
      ? 'Take a photo or upload an image to detect disease signs.'
      : 'Toma una foto o sube una imagen para detectar signos de enfermedad.';
  String get openCamera => _en ? 'Open camera' : 'Abrir cámara';
  String get viewDemo =>
      _en ? 'View demo with sample image' : 'Ver demo con imagen de ejemplo';
  String get scanWithCamera =>
      _en ? 'Scan with camera' : 'Escanear con cámara';
  String get retry => _en ? 'Retry' : 'Reintentar';
  String get loadScansError =>
      _en ? 'Could not load scans' : 'Error al cargar escaneos';
  String scanN(int n) => _en ? 'Scan $n' : 'Escaneo $n';

  String get loginSubtitle => _en
      ? 'Cattle disease detection'
      : 'Detección de enfermedades en ganado';
  String get email => 'Email';
  String get password => _en ? 'Password' : 'Contraseña';
  String get signIn => _en ? 'Sign in' : 'Iniciar sesión';
  String get createAccount => _en ? 'Create account' : 'Crear cuenta';
  String get loginError =>
      _en ? 'Could not sign in' : 'Error al iniciar sesión';
  String get emailHint =>
      _en ? 'you@email.com' : 'ejemplo@correo.com';

  String get registerTitle => _en ? 'Create account' : 'Crear cuenta';
  String get name => _en ? 'Name' : 'Nombre';
  String get phone => _en ? 'Phone' : 'Teléfono';
  String get register => _en ? 'Register' : 'Registrarse';
  String get haveAccount =>
      _en ? 'I already have an account' : 'Ya tengo cuenta';
  String get registerError =>
      _en ? 'Could not register' : 'Error al registrarse';

  String get analyzePhoto => _en ? 'Analyze photo' : 'Analizar foto';
  String get takePhoto =>
      _en ? 'Take photo with camera' : 'Tomar foto con cámara';
  String get uploadGallery =>
      _en ? 'Upload from gallery' : 'Subir desde galería';
  String get gallery => _en ? 'Gallery' : 'Galería';
  String get camera => _en ? 'Camera' : 'Cámara';
  String get uploadHint => _en
      ? 'Upload a cattle photo (RGB). Optional: thermal image.'
      : 'Sube una foto del ganado (RGB). Opcional: imagen térmica.';
  String get betterDetection =>
      _en ? 'Better detection' : 'Mejor detección';
  String get tipsBody => _en
      ? '• One cow per photo (max 2–3 if close).\n'
          '• Prefer a side (profile) view.\n'
          '• Fill the frame with the animal or area to check.'
      : '• Una vaca por foto (máx. 2–3 si están cerca).\n'
          '• Preferir vista de lado (perfil).\n'
          '• Acercar para que el animal o la zona a revisar ocupe bien el encuadre.';
  String get rgbRequired =>
      _en ? 'RGB image (required)' : 'Imagen RGB (requerida)';
  String get thermalOptional =>
      _en ? 'Thermal image (optional)' : 'Imagen térmica (opcional)';
  String get tapToSelect =>
      _en ? 'Tap to select' : 'Toca para seleccionar';
  String get analyzing => _en ? 'Analyzing…' : 'Analizando…';
  String get analyzeThis =>
      _en ? 'Analyze this photo' : 'Analizar esta foto';
  String get firstTimeDemo => _en
      ? 'First time? Try the full flow with a sample image.'
      : '¿Primera vez? Prueba el flujo completo con una imagen de ejemplo.';
  String get viewDemoShort => _en ? 'View demo' : 'Ver demo';

  String get resultTitle =>
      _en ? 'Analysis result' : 'Resultado del análisis';
  String get confidence => _en ? 'Confidence' : 'Confianza';
  String get modelsAgree =>
      _en ? 'Both models agree' : 'Los dos modelos coinciden';
  String get generalDiagnosis =>
      _en ? 'Overall assessment' : 'Diagnóstico general';
  String woundsCount(int n) =>
      _en ? '$n wound(s)' : '$n herida(s)';
  String findingsCount(int n) =>
      _en ? '$n finding(s)' : '$n hallazgo(s)';
  String get diagnosesPrecision =>
      _en ? 'Findings with precision' : 'Diagnósticos con precisión';
  String precision(int p) =>
      _en ? 'Precision: $p%' : 'Precisión: $p%';
  String get symptoms =>
      _en ? 'Symptoms / signs:' : 'Síntomas / signos:';
  String get recommendation =>
      _en ? 'Recommendation:' : 'Recomendación:';
  String get indicators => _en ? 'Indicators' : 'Indicadores';
  String get back => _en ? 'Back' : 'Volver';
  String get disclaimer => _en
      ? 'AI-assisted result. Does not replace a veterinarian. Consult a professional for a definitive diagnosis.'
      : 'Resultado asistido por IA. No sustituye el criterio de un veterinario. Consulte a un profesional para el diagnóstico definitivo.';

  // Resultado en lenguaje simple
  String get whatToDoNow => _en ? 'What to do now' : 'Qué hacer ahora';
  String get whatWeFound => _en ? 'What we found' : 'Lo que encontramos';
  String get whatWeSaw => _en ? 'What we saw' : 'Lo que vimos';
  String get whatToDo => _en ? 'What to do' : 'Qué hacer';
  String get technicalDetails =>
      _en ? 'Technical details' : 'Detalle técnico';
  String certainty(String level, int percent) {
    final word = switch (level) {
      'high' => _en ? 'High' : 'Alta',
      'medium' => _en ? 'Medium' : 'Media',
      _ => _en ? 'Low' : 'Baja',
    };
    return _en ? 'Certainty: $word ($percent%)' : 'Certeza: $word ($percent%)';
  }

  // Administración
  String get adminTitle => _en ? 'Administration' : 'Administración';
  String get adminTabSamples => _en ? 'Samples' : 'Muestras';
  String get adminTabReviewed => _en ? 'Reviewed' : 'Revisados';
  String get adminTabModel => _en ? 'Model' : 'Modelo';
  String get adminUploadTitle =>
      _en ? 'Add training samples' : 'Agregar muestras de entrenamiento';
  String get adminUploadHint => _en
      ? 'Upload photos or a short video of cattle. From videos we keep one sharp frame every few seconds.'
      : 'Sube fotos o un video corto del ganado. Del video guardamos un cuadro nítido cada pocos segundos.';
  String get adminLabel => _en ? 'What does it show?' : '¿Qué muestra?';
  String get adminRegion => _en ? 'Body area' : 'Zona del cuerpo';
  String get adminPickImages => _en ? 'Choose photos' : 'Elegir fotos';
  String get adminPickVideo => _en ? 'Choose video' : 'Elegir video';
  String adminImagesPicked(int n) =>
      _en ? '$n photo(s) selected' : '$n foto(s) seleccionada(s)';
  String adminFrameEvery(int s) =>
      _en ? 'One frame every $s s' : 'Un cuadro cada $s s';
  String get adminUpload => _en ? 'Save samples' : 'Guardar muestras';
  String adminUploaded(int n, int skipped) => _en
      ? '$n sample(s) saved${skipped > 0 ? ', $skipped blurry frame(s) skipped' : ''}'
      : '$n muestra(s) guardada(s)${skipped > 0 ? ', $skipped cuadro(s) borroso(s) descartado(s)' : ''}';
  String get adminNothingPicked =>
      _en ? 'Choose photos or a video first' : 'Primero elige fotos o un video';
  String adminSamplesTotal(int n) =>
      _en ? '$n samples in the dataset' : '$n muestras en el dataset';
  String get adminRecent => _en ? 'Recent samples' : 'Muestras recientes';
  String get adminDeleteSample => _en ? 'Delete sample' : 'Borrar muestra';
  String get adminNoReviewed => _en
      ? 'No reviewed scans yet. Reviews are made from each scan result.'
      : 'Aún no hay escaneos revisados. Las revisiones se hacen desde el resultado de cada escaneo.';
  String get adminSendToTraining =>
      _en ? 'Send to training' : 'Enviar a entrenamiento';
  String get adminInTraining => _en ? 'In training' : 'En entrenamiento';
  String get adminSend => _en ? 'Send' : 'Enviar';
  String get cancel => _en ? 'Cancel' : 'Cancelar';
  String get adminSaved => _en ? 'Saved' : 'Guardado';
  String get adminError => _en ? 'Something went wrong' : 'Algo salió mal';
  String get adminActiveModel =>
      _en ? 'Active lesion model' : 'Modelo de lesiones activo';
  String get adminDefaultModel => _en
      ? 'Generic wound model (Roboflow Universe). Its findings are never marked critical.'
      : 'Modelo genérico de heridas (Roboflow Universe). Sus hallazgos nunca se marcan como críticos.';
  String get adminModelField =>
      _en ? 'Trained model (project/version)' : 'Modelo entrenado (proyecto/versión)';
  String get adminActivate => _en ? 'Activate' : 'Activar';
  String get adminUseDefault =>
      _en ? 'Back to default model' : 'Volver al modelo por defecto';
  String get adminExport => _en ? 'Export dataset (CSV)' : 'Exportar dataset (CSV)';
  String get adminCopy => _en ? 'Copy' : 'Copiar';
  String get adminCopied => _en ? 'Copied' : 'Copiado';
  String adminSyncStatus(String? project) => project == null
      ? (_en
          ? 'Samples are stored in CattleGuard. Roboflow sync is off (no training project configured).'
          : 'Las muestras se guardan en CattleGuard. La sincronización con Roboflow está apagada (sin proyecto de entrenamiento).')
      : (_en
          ? 'Samples are also sent to Roboflow project: $project'
          : 'Las muestras también se envían al proyecto de Roboflow: $project');
  String get adminRetrainTitle =>
      _en ? 'How to retrain' : 'Cómo reentrenar';
  List<String> get adminRetrainSteps => _en
      ? [
          'Collect samples here: photos, videos and reviewed scans.',
          'Export the CSV (or use the Roboflow project if configured).',
          'Label the lesions in Roboflow Annotate (SAM 3 auto-label speeds this up).',
          'Train a new version (RF-DETR or YOLO26) in Roboflow.',
          'Paste the trained model as project/version here and activate it.',
        ]
      : [
          'Junta muestras aquí: fotos, videos y escaneos revisados.',
          'Exporta el CSV (o usa el proyecto de Roboflow si está configurado).',
          'Marca las lesiones en Roboflow Annotate (el auto-etiquetado SAM 3 lo acelera).',
          'Entrena una nueva versión (RF-DETR o YOLO26) en Roboflow.',
          'Pega aquí el modelo entrenado como proyecto/versión y actívalo.',
        ];

  String get adminAdminsTitle => _en ? 'Administrators' : 'Administradores';
  String get adminAdminsHint => _en
      ? 'Only you (system owner) can add or remove administrators. The person must register first.'
      : 'Solo tú (dueño del sistema) puedes agregar o quitar administradores. La persona debe registrarse primero.';
  String get adminAddAdmin => _en ? 'Make admin' : 'Hacer administrador';
  String get adminOwner => _en ? 'Owner' : 'Dueño';
  String get adminRemove => _en ? 'Remove admin' : 'Quitar administrador';

  String sampleLabel(String key) {
    const en = {
      'fresh_wound': 'Fresh open wound',
      'myiasis_suspect': 'Possible screwworm',
      'larvae_visible': 'Visible larvae',
      'healed_scar': 'Healed scar',
      'healthy_skin': 'Healthy skin',
      'lumpy_skin': 'Lumpy skin',
      'other': 'Other',
    };
    const es = {
      'fresh_wound': 'Herida abierta reciente',
      'myiasis_suspect': 'Posible gusano barrenador',
      'larvae_visible': 'Larvas visibles',
      'healed_scar': 'Cicatriz sanada',
      'healthy_skin': 'Piel sana',
      'lumpy_skin': 'Dermatosis nodular',
      'other': 'Otro',
    };
    return (_en ? en : es)[key] ?? key;
  }

  String regionLabel(String key) {
    const en = {
      'navel': 'Navel',
      'ear': 'Ear',
      'head': 'Head',
      'neck_back': 'Neck / back',
      'flank': 'Flank',
      'legs_hooves': 'Legs / hooves',
      'tail_genital': 'Tail / genital',
      'udder': 'Udder',
      'full_body': 'Full body',
      'other': 'Other',
    };
    const es = {
      'navel': 'Ombligo',
      'ear': 'Oreja',
      'head': 'Cabeza',
      'neck_back': 'Cuello / lomo',
      'flank': 'Costado',
      'legs_hooves': 'Patas / pezuñas',
      'tail_genital': 'Cola / genitales',
      'udder': 'Ubre',
      'full_body': 'Cuerpo completo',
      'other': 'Otra',
    };
    return (_en ? en : es)[key] ?? key;
  }

  String verdictLabel(String key) => switch (key) {
        'confirmed' => reviewConfirm,
        'rejected' => reviewReject,
        _ => reviewUnsure,
      };

  String get qualityTitle =>
      _en ? 'Photo check' : 'Revisión de la foto';
  String get qualityHint => _en
      ? 'Retake the photo for a more reliable result.'
      : 'Toma la foto de nuevo para un resultado más confiable.';
  String qualityIssue(String key) {
    const en = {
      'no_cattle': 'No cattle detected in the photo (fine for close-ups).',
      'blurry': 'The photo looks blurry.',
      'too_dark': 'The photo is too dark.',
      'overexposed': 'The photo is overexposed.',
      'low_resolution': 'Resolution is too low.',
    };
    const es = {
      'no_cattle': 'No se detectó ganado en la foto (normal en acercamientos).',
      'blurry': 'La foto se ve borrosa.',
      'too_dark': 'La foto está muy oscura.',
      'overexposed': 'La foto tiene demasiada luz.',
      'low_resolution': 'La resolución es muy baja.',
    };
    return (_en ? en : es)[key] ?? key;
  }

  String get reviewTitle =>
      _en ? 'Veterinary review' : 'Revisión veterinaria';
  String get reviewHint => _en
      ? 'Does this result match what you see on the animal? Your answer helps train the models.'
      : '¿El resultado coincide con lo que ves en el animal? Tu respuesta ayuda a entrenar los modelos.';
  String get reviewConfirm => _en ? 'Confirm' : 'Confirmar';
  String get reviewReject => _en ? 'Reject' : 'Descartar';
  String get reviewUnsure => _en ? 'Unsure' : 'No seguro';
  String get reviewNotes =>
      _en ? 'Notes (optional)' : 'Notas (opcional)';
  String get reviewSaved => _en ? 'Review saved' : 'Revisión guardada';
  String get reviewError =>
      _en ? 'Could not save the review' : 'No se pudo guardar la revisión';
  String reviewCurrent(String verdict) {
    final label = switch (verdict) {
      'confirmed' => reviewConfirm,
      'rejected' => reviewReject,
      _ => reviewUnsure,
    };
    return _en ? 'Current review: $label' : 'Revisión actual: $label';
  }

  String woundLabel(String key) {
    const es = {
      'pressure-wound': 'Posible herida',
      'wound-ulser': 'Posible llaga',
      'orthopaedic-wounds': 'Posible lesión en pata',
      'wound': 'Posible herida',
      'cut': 'Posible corte',
      'burn': 'Posible quemadura',
      'scratch': 'Posible rasguño',
    };
    const en = {
      'pressure-wound': 'Possible wound',
      'wound-ulser': 'Possible sore',
      'orthopaedic-wounds': 'Possible leg injury',
      'wound': 'Possible wound',
      'cut': 'Possible cut',
      'burn': 'Possible burn',
      'scratch': 'Possible scratch',
    };
    return (_en ? en : es)[key] ?? sampleLabel(key);
  }
}
