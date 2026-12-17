// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navBible => 'Biblia';

  @override
  String get navPrayers => 'Oraciones';

  @override
  String get navCircles => 'Círculos';

  @override
  String get navPoints => 'Puntos';

  @override
  String get regionSheetKicker => 'Se usa en toda la app';

  @override
  String get regionSheetTitle => 'País e idioma';

  @override
  String get countryGroupLabel => 'País o región';

  @override
  String get bibleLanguageGroupLabel => 'Idioma de la Biblia';

  @override
  String bibleSublabel(String translation) {
    return 'Biblia: $translation';
  }

  @override
  String get interfaceLanguageGroupLabel => 'Idioma de la app';

  @override
  String get regionNote =>
      'Tu país nunca cambia tu idioma. Alguien en Filipinas puede leer en coreano. El idioma también elige la traducción de la Biblia.';

  @override
  String get interfaceLanguageNote =>
      'Esto solo cambia las palabras que muestra la app. Nunca cambia el idioma de tu Biblia ni tu país.';

  @override
  String get doneButton => 'Listo';

  @override
  String get countrySearchHint => 'Buscar países';

  @override
  String get countrySearchEmpty => 'Ningún país coincide con tu búsqueda.';

  @override
  String get welcomeTitle => 'Leamos la Palabra juntos';

  @override
  String get welcomeSubtitle =>
      'Un versículo, una voz. Oración que se puede escuchar.';

  @override
  String get welcomeCreateAccount => 'Crear cuenta nueva';

  @override
  String get welcomeHaveAccount => 'Ya tengo una cuenta';

  @override
  String get welcomeSignUpWith => 'Registrarse con';

  @override
  String get welcomeContinueWithApple => 'Continuar con Apple';

  @override
  String get welcomeContinueWithGoogle => 'Continuar con Google';

  @override
  String get welcomeContinueWithFacebook => 'Continuar con Facebook';

  @override
  String get welcomeSocialUnavailable =>
      'El inicio de sesión social no está disponible todavía. Usa tu correo y contraseña.';

  @override
  String get giftAmountEmpty => 'Ingresa una cantidad.';

  @override
  String get giftAmountNotWhole => 'Ingresa un número entero de puntos.';

  @override
  String get giftAmountNotPositive => 'Ingresa una cantidad mayor que cero.';

  @override
  String get giftAmountOverBalance =>
      'Eso es más que tu saldo. Elige una cantidad menor.';

  @override
  String get youChip => 'Tú';

  @override
  String get loadFailedTitle => 'No se pudo cargar esta pantalla';

  @override
  String get loadFailedBody => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get loadFailedRetry => 'Reintentar';

  @override
  String get appName => 'BibleNPrayer';

  @override
  String get homeAdminReportQueue => 'Admin: cola de reportes';

  @override
  String get homeExampleDataNote =>
      'Prototipo con datos de ejemplo. En la app real, la cola de administración es un panel aparte. Los puntos y los pagos no son reales.';

  @override
  String get homeFeedTabAll => 'Todo';

  @override
  String get homeFeedTabForYou => 'Para ti';

  @override
  String get homeFeedTabPrayerRequests => 'Peticiones';

  @override
  String get homeFeedTabVoices => 'Voces';

  @override
  String get homeFeedCaughtUp => 'Estás al día';

  @override
  String get timeAgoNow => 'Ahora mismo';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count minutos',
      one: 'Hace 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count horas',
      one: 'Hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get feedPrayerRequestLabel => 'Petición de oración';

  @override
  String feedAskedForPrayer(String name) {
    return '$name pidió oración';
  }

  @override
  String feedReadAVerse(String name) {
    return '$name leyó un versículo';
  }

  @override
  String feedPrayedCount(int count) {
    return '$count de 100 oraron hoy';
  }

  @override
  String get feedTapToHear => 'Toca ▶ para escucharlo';

  @override
  String feedNewVoicesForRequest(int count, String title) {
    return '$count nuevas oraciones de voz para “$title”';
  }

  @override
  String get feedThankYouHeader => 'Un agradecimiento para ti';

  @override
  String feedLoveGiftPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Regalo de amor +$points puntos',
      one: 'Regalo de amor +1 punto',
    );
    return '$_temp0';
  }

  @override
  String get feedLevelUpHeader => 'Alcanzaste un nuevo nivel';

  @override
  String get feedOpenCircle => 'Abrir círculo';

  @override
  String feedCircleYourCircle(String name) {
    return '$name · tu círculo';
  }

  @override
  String get homeOpenVerseOfTheDay => 'Abrir el versículo del día';

  @override
  String get homePlayVerseOfTheDay => 'Reproducir el versículo del día';

  @override
  String get votdPill => 'Versículo del día';

  @override
  String get votdOpenForVoice => 'Disponible para una voz';

  @override
  String get votdListen => 'Escuchar';

  @override
  String votdReferenceWaiting(String reference) {
    return '$reference · Esperando una voz';
  }

  @override
  String votdReferenceReadBy(String reference, String name) {
    return '$reference · Leído por $name';
  }

  @override
  String get journeyTitle => 'Tu camino de hoy';

  @override
  String get journeyStepsCount => '3 pasos';

  @override
  String get journeyVoiceTitle => 'Lee un versículo';

  @override
  String get journeyVoiceAllDone => 'Has puesto tu voz en los 66 libros.';

  @override
  String journeyVoiceStart(String book) {
    return 'Empieza con $book: elige cualquier versículo disponible.';
  }

  @override
  String journeyVoiceProgress(String book, int voiced) {
    return '$book sigue para ti: $voiced de 66 libros con tu voz.';
  }

  @override
  String get journeyPrayTitle => 'Ora por alguien';

  @override
  String get journeyPrayBody =>
      'Envía una oración de voz de 20 segundos a un desconocido.';

  @override
  String journeyPrayOpenCount(int count) {
    return '$count abiertas';
  }

  @override
  String get journeyForYouTitle => 'Oraciones para ti';

  @override
  String journeyNewCount(int count) {
    return '$count nuevas';
  }

  @override
  String journeyNewVoices(int count, int myCount) {
    return '$count voces nuevas en tus $myCount solicitudes.';
  }

  @override
  String journeyListenToRequests(int count) {
    return 'Escucha a todos los que oran por tus $count solicitudes.';
  }

  @override
  String levelNumber(int number) {
    return 'Nivel $number';
  }

  @override
  String get levelName1 => 'Oyente';

  @override
  String get levelName2 => 'Lector';

  @override
  String get levelName3 => 'Lector fiel';

  @override
  String get levelName4 => 'Voz de la Palabra';

  @override
  String get levelName5 => 'Salmista';

  @override
  String get levelBooksVoiced => 'Libros con tu voz';

  @override
  String get levelToNext => 'Para el siguiente nivel';

  @override
  String get levelTopLevel => 'Nivel máximo';

  @override
  String levelBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '1 libro',
    );
    return '$_temp0';
  }

  @override
  String levelBooksOfTotal(int voiced, int total) {
    return '$voiced de $total';
  }

  @override
  String get languageRaceTitle => 'Carrera de idiomas';

  @override
  String get languageRaceBiblesFinished => 'Biblias terminadas';

  @override
  String languageRaceRound(String round, int percent) {
    return 'La ronda $round tiene $percent% de voces';
  }

  @override
  String get languageRaceNote =>
      'Cuando cada versículo tiene una voz, esa Biblia está terminada y empieza una nueva ronda desde Génesis 1:1.';

  @override
  String get churchRaceTitle => 'Carrera de iglesias';

  @override
  String get churchRaceThisMonth => 'Este mes';

  @override
  String get bibleScreenKicker => 'Un versículo, una voz';

  @override
  String get bibleScreenTitle => 'La Biblia, leída por todos nosotros';

  @override
  String bibleBooksLoadFailed(String language) {
    return 'No se pudieron cargar los libros en $language';
  }

  @override
  String get bibleOldTestament => 'Antiguo Testamento';

  @override
  String get bibleNewTestament => 'Nuevo Testamento';

  @override
  String booksCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '1 libro',
    );
    return '$_temp0';
  }

  @override
  String get tagRead => 'Leído';

  @override
  String get tagDownloaded => 'Descargado';

  @override
  String get tagOwned => 'Comprado';

  @override
  String bibleChaptersReadDetail(int read, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'capítulos',
      one: 'capítulo',
    );
    return '$read / $total $_temp0 leídos';
  }

  @override
  String bibleYouVoiced(String ref) {
    return 'Pusiste tu voz en $ref';
  }

  @override
  String bibleVerseInBookFallback(String book) {
    return 'un versículo en $book';
  }

  @override
  String get bibleOfflineKicker => 'Estás sin conexión';

  @override
  String get bibleOfflineTitle => 'Tus libros descargados';

  @override
  String get bibleOfflineKeepNote =>
      'Estos se leen sin internet. Las voces, la grabación y los demás libros vuelven cuando estés conectado.';

  @override
  String bibleOfflineSubtitle(String translation, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$translation · $_temp0';
  }

  @override
  String get bibleTryToConnect => 'Intentar conectar de nuevo';

  @override
  String get bibleLoadFailedTitle => 'La Biblia no se pudo cargar';

  @override
  String get bibleBackToBooks => 'Volver a los libros';

  @override
  String get bibleOneVersePerBook => 'Un versículo por libro';

  @override
  String get bibleEveryBookVoiced => 'Has puesto tu voz en cada libro.';

  @override
  String bibleNextBookIs(String name) {
    return '$name es tu siguiente libro.';
  }

  @override
  String bibleOneVerseYoursToVoice(String book) {
    return 'Un versículo en $book es tuyo para poner tu voz';
  }

  @override
  String get bibleChooseChapter =>
      'Elige un capítulo y luego un versículo disponible';

  @override
  String bibleChapterHeroLine(
    int chapters,
    int percentRead,
    int percentVoiced,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos',
      one: '1 capítulo',
    );
    return '$_temp0 · $percentRead% leído · $percentVoiced% con voz';
  }

  @override
  String bibleOfflineHeroLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0 · se lee sin conexión';
  }

  @override
  String get bibleOfflineReadingNote =>
      'Estás leyendo la copia guardada en este dispositivo. Las voces y la grabación necesitan conexión.';

  @override
  String get bibleChaptersHeader => 'Capítulos';

  @override
  String bibleChapterLabelReadVoiced(int n) {
    return 'Capítulo $n, leído y con voz';
  }

  @override
  String bibleChapterLabelRead(int n) {
    return 'Capítulo $n, leído';
  }

  @override
  String bibleChapterLabelVoiced(int n) {
    return 'Capítulo $n, con voz';
  }

  @override
  String bibleChapterLabelPlain(int n) {
    return 'Capítulo $n';
  }

  @override
  String get bibleBookNotAvailable => 'Este libro no está disponible';

  @override
  String get bibleConnectToRead =>
      'Conéctate a internet para leer este capítulo.';

  @override
  String get biblePlayChapter => 'Reproducir capítulo';

  @override
  String get bibleDownloadedChapterNote =>
      'Descargado: este capítulo se lee sin internet.';

  @override
  String get bibleOfflineVoicesNote =>
      'Estás sin conexión. Las voces y la grabación vuelven cuando estés conectado.';

  @override
  String get bibleVoiceServiceUnavailable =>
      'Las grabaciones de voz no están disponibles temporalmente.';

  @override
  String get bibleNoVoiceYet =>
      'Ningún versículo de este capítulo tiene voz todavía';

  @override
  String bibleBackToBook(String book) {
    return 'Volver a $book';
  }

  @override
  String bibleChapterOf(int n, int of) {
    return 'Capítulo $n de $of';
  }

  @override
  String get bibleVoicesUnavailableOffline =>
      'Las voces no están disponibles sin conexión';

  @override
  String get bibleNextInLine =>
      'Es el siguiente en la fila. Toca para poner tu voz.';

  @override
  String get bibleOpenWaitingForVoice => 'Disponible, esperando una voz';

  @override
  String get bibleUnderReviewSuffix => ' · en revisión';

  @override
  String get bibleMarkedAsRead => 'Marcado como leído';

  @override
  String get bibleMarkAsRead => 'Marcar como leído';

  @override
  String get bibleTapToUnmark => 'Toca de nuevo para quitar la marca.';

  @override
  String get bibleSavedOnDevice =>
      'Guardado en este dispositivo. Llegará a tu cuenta cuando vuelvas a estar en línea.';

  @override
  String get bibleSignInToTrackReading =>
      'Inicia sesión con tu correo para registrar tu lectura.';

  @override
  String get offlineConnectRetry =>
      'Estás sin conexión. Conéctate e inténtalo de nuevo.';

  @override
  String get bibleSignInToRecord =>
      'Inicia sesión con tu correo para grabar un versículo.';

  @override
  String get bibleSignInToReport =>
      'Inicia sesión con tu correo para reportar una voz.';

  @override
  String get bibleUploadedTitle => 'Subido';

  @override
  String bibleVoiceOfVerse(String ref) {
    return 'Eres la voz de $ref.';
  }

  @override
  String bibleOtherBooksLeft(int count) {
    return 'Puedes poner tu voz en un versículo de cada uno de los otros $count libros.';
  }

  @override
  String get bibleReportSentTitle => 'Reporte enviado';

  @override
  String bibleReportThankYou(String ref, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reportes',
      one: '1 reporte',
    );
    return 'Gracias. $ref ahora tiene $_temp0.';
  }

  @override
  String get bibleReportAwaitingReview =>
      'Un moderador la escuchará y decidirá; se mantiene visible hasta entonces.';

  @override
  String get bibleReportThreshold =>
      'Cuando seis personas reportan una voz, un moderador la escucha y decide.';

  @override
  String get bibleOfflineNoticeTitle => 'Estás sin conexión.';

  @override
  String get bibleBookTakenTitle => 'Ya pusiste tu voz en este libro.';

  @override
  String get bibleForSomeoneElse =>
      'Un versículo por libro, así que este es para otra persona.';

  @override
  String get bibleThisVerseYoursToVoice =>
      'Este versículo es tuyo para poner tu voz.';

  @override
  String get bibleRecordListenUpload =>
      'Grábalo, escúchalo y luego súbelo. Puedes poner tu voz en un versículo de cada libro, y nadie puede reemplazarlo.';

  @override
  String get bibleReadVerseAloud => 'Lee el versículo en voz alta';

  @override
  String get bibleUploading => 'Subiendo…';

  @override
  String get bibleUploadMyVerse => 'Subir mi versículo';

  @override
  String get bibleCouldNotPlayRetry =>
      'No se pudo reproducir. Toca para reintentar.';

  @override
  String get bibleLoadingRecording => 'Cargando grabación…';

  @override
  String get biblePlayingNow => 'Reproduciendo';

  @override
  String get bibleUnderReviewTag => 'En revisión';

  @override
  String get bibleActionPlay => 'Reproducir';

  @override
  String get bibleActionStop => 'Detener';

  @override
  String get bibleActionRetry => 'Reintentar';

  @override
  String biblePlayVerseLabel(String action, String ref, String name) {
    return '$action $ref, leído por $name';
  }

  @override
  String get bibleOneVoicePerVerseNote =>
      'Una voz por versículo, por orden de llegada. Todo acento y toda edad son bienvenidos, así que no hay votación de voces.';

  @override
  String get bibleAwaitingReviewNote =>
      'Algunos la reportaron y un moderador la está revisando. Se mantiene visible hasta la decisión.';

  @override
  String get bibleAlreadyReportedNote =>
      'Ya reportaste esta voz. Un moderador la revisará.';

  @override
  String get bibleThisIsYourVerse => 'Este es tu versículo';

  @override
  String get bibleReportVoiceOver => 'Reportar voz';

  @override
  String get bibleWhatIsWrong => '¿Qué está mal con esta voz?';

  @override
  String get bibleReportNoteHint =>
      'Dile a los moderadores qué está mal (opcional)';

  @override
  String get bibleReportReasonNote =>
      'El acento, la edad y la pronunciación nunca son motivo de reporte. Un moderador escucha y decide.';

  @override
  String get bibleSendingReport => 'Enviando…';

  @override
  String get bibleSendReport => 'Enviar reporte';

  @override
  String get genericBack => 'Atrás';

  @override
  String get reportReasonProfanity => 'Lenguaje vulgar u ofensivo';

  @override
  String get reportReasonUnclear => 'Grabación ininteligible o poco clara';

  @override
  String get reportReasonWrongVerse => 'Lectura incorrecta del versículo';

  @override
  String get reportReasonInappropriate => 'Contenido inapropiado o abusivo';

  @override
  String get reportReasonOther => 'Otro';

  @override
  String editionSummary(String language, String translation, String round) {
    return '$language · $translation · Ronda $round';
  }

  @override
  String editionPercentVoiced(int percent) {
    return '$percent% con voz';
  }

  @override
  String editionOfVerses(String total) {
    return 'de $total versículos';
  }

  @override
  String editionIntro(int voiced) {
    return 'Por orden de llegada: cada versículo tiene una voz. Puedes poner tu voz en un versículo de cada uno de los 66 libros, y todos son bienvenidos: niños, abuelos, todo acento. Has puesto tu voz en $voiced de 66.';
  }

  @override
  String get bibleThisChapterKicker => 'Este capítulo';

  @override
  String get bibleEveryVerseVoiced => 'Cada versículo tiene una voz';

  @override
  String get bibleNextOpenVerseKicker => 'Siguiente versículo disponible';

  @override
  String bibleVoiceVerseLabel(String book, int chapter, int verse) {
    return 'Poner voz a $book $chapter:$verse';
  }

  @override
  String get textSizeSmall => 'Pequeño';

  @override
  String get textSizeMedium => 'Mediano';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String textSizeSemantics(String label) {
    return 'Texto $label';
  }

  @override
  String get offlineReadOffline => 'Leer sin conexión';

  @override
  String get offlineLibraryLoadFailed => 'Tu biblioteca no se pudo cargar.';

  @override
  String get offlineSignInToBuy =>
      'Inicia sesión con tu correo para comprar libros y leerlos sin conexión.';

  @override
  String offlineDownloading(String book, String translation, int percent) {
    return 'Descargando $book ($translation)… $percent%';
  }

  @override
  String offlineOnDeviceNote(String book, String translation) {
    return '$book ($translation) está en este dispositivo y se lee sin internet.';
  }

  @override
  String get offlineRemoveFromDevice => 'Quitar de este dispositivo';

  @override
  String get offlineKeepForeverNote =>
      'Conservas el libro: descárgalo de nuevo cuando quieras, gratis.';

  @override
  String get offlineOwnNote =>
      'Eres propietario de este libro. Descárgalo en cualquier traducción, tantas veces como quieras, sin pagar de nuevo.';

  @override
  String offlineDownloadTranslation(String translation) {
    return 'Descargar $translation';
  }

  @override
  String get offlineNotAvailable =>
      'Este libro no está disponible para descargar todavía.';

  @override
  String offlineBuyOnceNote(String book) {
    return 'Compra $book una vez para leerlo sin conexión en cualquier traducción. Descargarlo de nuevo siempre es gratis.';
  }

  @override
  String offlineBuyFor(String price) {
    return 'Comprar por $price';
  }

  @override
  String offlineFinishBuying(String price) {
    return 'Terminar compra · $price';
  }

  @override
  String offlineSavedToast(String book) {
    return '$book guardado para leer sin conexión';
  }

  @override
  String get offlineDownloadOfflineRetry =>
      'Estás sin conexión. Intenta la descarga de nuevo cuando estés conectado.';

  @override
  String offlineRemovedToast(String book) {
    return '$book se quitó de este dispositivo. Sigues siendo su propietario.';
  }

  @override
  String get bibleVoicesFromDownloadNote => 'Estás sin conexión. Estas voces se reproducen desde tu descarga. La grabación vuelve cuando te conectes.';

  @override
  String get offlineStorageFull => 'No hay suficiente espacio en este dispositivo. Libera espacio e inténtalo de nuevo.';

  @override
  String get offlineVoicesTitle => 'Voces sin conexión';

  @override
  String offlineVoicesNote(String book) {
    return 'Descarga las voces de los lectores de $book para escuchar sin internet. Ocupan más espacio que el texto.';
  }

  @override
  String get offlineVoicesDownload => 'Descargar voces';

  @override
  String get offlineVoicesPreparing => 'Obteniendo la lista de voces…';

  @override
  String offlineVoicesDownloading(int done, int total) {
    return 'Descargando voces… $done de $total';
  }

  @override
  String get offlineVoicesCancel => 'Detener descarga';

  @override
  String offlineVoicesOnDevice(String book) {
    return 'Las voces de $book están en este dispositivo y se reproducen sin internet.';
  }

  @override
  String get offlineVoicesRemove => 'Quitar solo las voces';

  @override
  String offlineVoicesSavedToast(String book) {
    return 'Voces de $book guardadas para escuchar sin conexión';
  }

  @override
  String offlineVoicesRemovedToast(String book) {
    return 'Voces de $book quitadas de este dispositivo';
  }

  @override
  String get offlineVoicesStoppedToast => 'Descarga detenida. Las voces ya guardadas se quedan y la próxima descarga sigue desde ahí.';

  @override
  String get offlineVoicesNoneYet => 'Todavía no hay voces listas para descargar en este libro.';

  @override
  String purchaseSandboxSaveNote(String book, String translation) {
    return 'Guarda $book ($translation) en este dispositivo usando el sandbox local.';
  }

  @override
  String get purchaseSavingBook => 'Guardando el libro…';

  @override
  String get purchaseTestDownload => 'Descarga de prueba (sin cargo)';

  @override
  String get purchasePriceLabel => 'Precio';

  @override
  String get purchaseTranslationsLabel => 'Traducciones';

  @override
  String get purchaseTranslationsValue => 'Todas, ahora y después';

  @override
  String get purchaseDownloadsLabel => 'Descargas';

  @override
  String get purchaseDownloadsValue => 'Gratis, en cualquier momento';

  @override
  String get purchasePayOnceNote =>
      'Pagas una sola vez. Reinstalar la app o iniciar sesión en otro teléfono mantiene el libro contigo.';

  @override
  String get purchaseStarting => 'Iniciando…';

  @override
  String get purchaseContinueToPayment => 'Continuar al pago';

  @override
  String get purchaseSandboxNote =>
      'Pago de prueba (sandbox): no se mueve dinero real. Los pagos reales usarán App Store o Google Play.';

  @override
  String purchasePayFor(String price, String book) {
    return '¿Pagar $price por $book?';
  }

  @override
  String purchasePay(String price) {
    return 'Pagar $price';
  }

  @override
  String get purchaseCardDeclined => 'Tarjeta rechazada';

  @override
  String get purchaseCancel => 'Cancelar';

  @override
  String get purchaseConfirming => 'Confirmando el pago con el proveedor…';

  @override
  String get purchaseAlreadyOwnTitle => 'Ya lo tienes';

  @override
  String get purchaseDownloadFromBookPage =>
      'Descárgalo desde la página del libro.';

  @override
  String purchaseCompleteTitle(String book) {
    return '$book ya es tuyo';
  }

  @override
  String purchaseCompleteBody(String price) {
    return 'Pagaste $price. Descárgalo ahora para leerlo sin internet; descargarlo de nuevo siempre es gratis.';
  }

  @override
  String get purchasePendingNote =>
      'El pago todavía se está procesando. Tu libro aparecerá aquí en cuanto el proveedor lo confirme.';

  @override
  String get purchaseCheckAgain => 'Revisar de nuevo';

  @override
  String get purchaseDeclinedNote =>
      'El pago fue rechazado, no se cobró nada y el libro aún no es tuyo.';

  @override
  String get purchaseCancelledNote => 'Cancelaste el pago. No se cobró nada.';

  @override
  String get purchaseRefundNote =>
      'Este pago será reembolsado: ya tienes este libro.';

  @override
  String get purchasePaymentsUnavailable =>
      'Los pagos no están disponibles en este dispositivo todavía.';

  @override
  String get purchaseSignInToBuy =>
      'Inicia sesión con tu correo para comprar libros.';

  @override
  String get purchaseCouldNotSave =>
      'No se pudo guardar este libro. Inténtalo de nuevo.';

  @override
  String get loadingEllipsis => 'Cargando…';

  @override
  String get genericOpen => 'Abrir';

  @override
  String get genericOk => 'Aceptar';

  @override
  String get genericClear => 'Borrar';

  @override
  String get prayerWallKicker => 'Muro de oración';

  @override
  String get askForPrayerKicker => 'Pedir oración';

  @override
  String wallOpenRequestsKicker(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes abiertas',
      one: '1 solicitud abierta',
    );
    return '$_temp0';
  }

  @override
  String get wallNeedsVoiceTitle => 'Alguien necesita tu voz';

  @override
  String mineOpenRequestsKicker(int count, int max) {
    return '$count de $max solicitudes abiertas';
  }

  @override
  String get minePrayerRequestsTitle => 'Tus solicitudes de oración';

  @override
  String get historyPastRequestsKicker => 'Tus solicitudes pasadas';

  @override
  String get historyTitle => 'Historial de oración';

  @override
  String get wallLoadMoreRequests => 'Cargar más solicitudes';

  @override
  String get askForPrayerButton => 'Pedir oración';

  @override
  String get prayerSearchHint => 'Buscar solicitudes';

  @override
  String get wallSortNewest => 'Más recientes';

  @override
  String get wallSortEndingSoon => 'Por terminar';

  @override
  String get wallFilterSaved => 'Guardadas';

  @override
  String get wallFilterNotPrayedToday => 'No oradas hoy';

  @override
  String filtersButtonActive(int count) {
    return 'Filtros $count';
  }

  @override
  String get filtersButtonLabel => 'Filtros';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String get genericCategory => 'Categoría';

  @override
  String get categoryAllOption => 'Todas';

  @override
  String get filterPrayerCountLabel => 'Número de oraciones';

  @override
  String get filterLanguageLabel => 'Idioma';

  @override
  String get languageNameEnglish => 'Inglés';

  @override
  String get filterShowRequests => 'Mostrar solicitudes';

  @override
  String get wallEmptyFilteredTitle =>
      'Ninguna solicitud coincide con estos filtros';

  @override
  String get wallEmptyTitle => 'Todavía no hay solicitudes de oración abiertas';

  @override
  String get wallEmptyFilteredBody => 'Prueba otra búsqueda o quita un filtro.';

  @override
  String get wallEmptyBody =>
      'Toca Pedir oración para compartir una solicitud.';

  @override
  String get prayerTabWall => 'Muro';

  @override
  String get prayerTabForMe => 'Para mí';

  @override
  String get prayerTabHistory => 'Historial';

  @override
  String get prayerCategoryHealth => 'Salud';

  @override
  String get prayerCategoryFamily => 'Familia';

  @override
  String get prayerCategoryWork => 'Trabajo';

  @override
  String get prayerCategoryExams => 'Exámenes';

  @override
  String get prayerCategoryFaith => 'Fe';

  @override
  String get prayerCategoryOther => 'Otro';

  @override
  String get prayerCategoryDefault => 'Oración';

  @override
  String get requestRemoveFromSaved => 'Quitar de guardados';

  @override
  String get requestSaveRequest => 'Guardar solicitud';

  @override
  String get requestSavedUpdateFailed =>
      'No se pudieron actualizar las solicitudes guardadas. Inténtalo de nuevo.';

  @override
  String requestDayPill(int day) {
    return 'Día $day';
  }

  @override
  String get requestWhoPrayedToday => 'Quién oró hoy';

  @override
  String get requestNoOnePrayedYet =>
      'Nadie ha orado todavía. Sé la primera voz.';

  @override
  String morePrayersLinkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count oraciones más',
      one: '+ 1 oración más',
    );
    return '$_temp0';
  }

  @override
  String get requestFullListen => 'Lleno · escuchar';

  @override
  String get requestPrayButton => 'Orar';

  @override
  String get requestYouPrayedTag => 'Ya oraste';

  @override
  String requestVoiceDuration(String duration) {
    return 'Voz · $duration';
  }

  @override
  String get requestPlayYourRequest => 'Reproducir tu solicitud';

  @override
  String get requestPlayTheirRequest => 'Reproducir su solicitud';

  @override
  String get requestRetryYourRequestRecording =>
      'Reintentar tu grabación de la solicitud';

  @override
  String get requestRetryTheirRequestRecording =>
      'Reintentar su grabación de la solicitud';

  @override
  String get requestStopYourRequest => 'Detener tu solicitud';

  @override
  String get requestStopTheirRequest => 'Detener su solicitud';

  @override
  String get writtenRequestLabel => 'Solicitud escrita';

  @override
  String get yourRequestLabel => 'Tu solicitud';

  @override
  String get theirRequestLabel => 'Su solicitud';

  @override
  String get requestRecordingUnavailable =>
      'Grabación de la solicitud no disponible o vencida';

  @override
  String get voicesLoadAllFailed =>
      'No se pudieron cargar todas las oraciones. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get voicesNoneForRequest =>
      'No hay grabaciones de oración disponibles para esta solicitud.';

  @override
  String playPrayerFromName(String name) {
    return 'Reproducir oración de $name';
  }

  @override
  String retryPrayerFromName(String name) {
    return 'Reintentar oración de $name';
  }

  @override
  String stopPrayerFromName(String name) {
    return 'Detener oración de $name';
  }

  @override
  String get prayerRecordingUnavailable =>
      'Grabación de oración no disponible o vencida';

  @override
  String get locationNotShared => 'Ubicación no compartida';

  @override
  String requestLocationDuration(String location, String duration) {
    return '$location · $duration';
  }

  @override
  String get myRequestsAcrossKicker => 'En todas tus solicitudes';

  @override
  String myRequestsPlayNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reproducir $count oraciones nuevas',
      one: 'Reproducir 1 oración nueva',
    );
    return '$_temp0';
  }

  @override
  String myRequestsLimitNote(int max) {
    return 'Puedes tener hasta $max solicitudes abiertas a la vez';
  }

  @override
  String get myRequestsAtLimitSuffix =>
      '. Llegaste al límite, así que puedes publicar una nueva cuando una termine';

  @override
  String get myRequestsHistoryDeletedNote =>
      'Cuando terminan las 24 horas de una solicitud, se eliminan sus voces y pasa al Historial con los nombres de todos los que oraron.';

  @override
  String get myRequestsHistoryRetainedNote =>
      'Cuando terminan las 24 horas de una solicitud, se eliminan sus grabaciones y se conservan su estado y los nombres de quienes oraron.';

  @override
  String myRequestOpenSemantics(String title) {
    return 'Abrir $title';
  }

  @override
  String get requestKindText => 'Texto';

  @override
  String get requestKindVoice => 'Voz';

  @override
  String get requestAnonymousLabel => 'Anónimo';

  @override
  String get requestYourNameLabel => 'Tu nombre';

  @override
  String myRequestsPrayedCountChip(int count, int max) {
    return '$count / $max oradas';
  }

  @override
  String myRequestsNewBadge(int count) {
    return '$count nuevas';
  }

  @override
  String get myRequestsPlayNew => 'Reproducir nuevas';

  @override
  String get myRequestsPlayAll => 'Reproducir todas';

  @override
  String get myRequestCancelButton => 'Cancelar solicitud';

  @override
  String get myRequestCancellingEllipsis => 'Cancelando…';

  @override
  String get myRequestCancelConfirmTitle => '¿Cancelar la solicitud?';

  @override
  String get myRequestCancelConfirmBody =>
      'Esto la quita de tus solicitudes de oración activas. No se puede reabrir; después puedes publicar una nueva solicitud.';

  @override
  String get myRequestCancelledToast => 'Solicitud cancelada.';

  @override
  String get myRequestBackSemantics => 'Volver a tus solicitudes';

  @override
  String hoursLeftChip(int hours) {
    return '${hours}h restantes';
  }

  @override
  String get postedAnonymously => 'Publicado de forma anónima';

  @override
  String get postedWithName => 'Publicado con tu nombre';

  @override
  String get godAnsweredLabel => 'Dios respondió';

  @override
  String prayersCountChip(int count, int max) {
    return '$count / $max oraciones';
  }

  @override
  String get peoplePrayedForYou => 'personas oraron por ti';

  @override
  String get yourWrittenRequestLabel => 'Tu solicitud escrita';

  @override
  String get giftSentLabel => 'Regalo enviado';

  @override
  String get loveGiftLabel => 'Regalo de amor';

  @override
  String get markingLabel => 'Marcando';

  @override
  String historyDeletedKeepNote(int hours) {
    return 'Las voces se conservan por $hours horas más y luego se eliminan para ahorrar espacio. El texto de tu solicitud y los nombres de todos los que oraron permanecen en el Historial, para que puedas orar de nuevo o agradecerles después.';
  }

  @override
  String historyRetainedKeepNote(int hours) {
    return 'Las voces se conservan por $hours horas más y luego se eliminan. El estado de la solicitud y los nombres de quienes oraron se conservan.';
  }

  @override
  String get noPrayersYetFinePrint =>
      'Todavía no hay oraciones. Tu solicitud ya está en el muro.';

  @override
  String get voiceNewBadge => 'nueva';

  @override
  String get myRequestMarkedAnsweredToast =>
      'Solicitud marcada como respondida. Tus respuestas están en el Historial.';

  @override
  String get requestUpdateFailedToast =>
      'No se pudo actualizar esta solicitud. Inténtalo de nuevo.';

  @override
  String get historyApiUnavailableNote =>
      'La API de Oración solo ofrece solicitudes activas por ahora. Las solicitudes anteriores y las rondas vencidas no están disponibles aquí todavía.';

  @override
  String get historyUnavailableTitle =>
      'El Historial no está disponible todavía';

  @override
  String get historyUnavailableBody =>
      'Tus solicitudes anteriores y sus rondas de oración aparecerán aquí cuando la API admita el Historial.';

  @override
  String get historyActiveKeepNote =>
      'Las oraciones de voz se eliminan después de 24 horas. Aquí se conserva el texto, su estado y los nombres de todos los que oraron, en cada ronda.';

  @override
  String get historyLoadMoreButton => 'Cargar más historial';

  @override
  String get historyEmptyTitle => 'Todavía no hay solicitudes pasadas';

  @override
  String get historyEmptyBody =>
      'Las solicitudes que crees aparecerán aquí cuando termine su primera ronda.';

  @override
  String get historyMarkedAnsweredToast =>
      '¡Alabado sea Dios! Ahora puedes enviar un regalo de amor.';

  @override
  String get historyRoundEndedStatus => 'Ronda terminada';

  @override
  String get historyStillPrayingStatus => 'Todavía orando';

  @override
  String get voiceRequestLabel => 'Solicitud de voz';

  @override
  String get historyPeoplePrayedSuffix => ' personas oraron';

  @override
  String historyRoundLabel(int round) {
    return 'Ronda $round';
  }

  @override
  String historySinceLabel(String since) {
    return 'Desde $since';
  }

  @override
  String get historyOnWallNow => 'En el muro ahora';

  @override
  String historyLastPosted(String date) {
    return 'Última publicación $date';
  }

  @override
  String get prayAgainButton => 'Orar de nuevo';

  @override
  String get historyPostedTodayButton => 'Publicada hoy';

  @override
  String get historyRoundOpenStatus => 'Abierta';

  @override
  String get historyRoundExpiredStatus => 'Vencida';

  @override
  String get historyRoundCancelledStatus => 'Cancelada';

  @override
  String get historyRequestCancelledStatus => 'Cancelada';

  @override
  String historyRoundSubtitle(String status, int count) {
    return '$status · $count oraciones';
  }

  @override
  String get noRecordingsForRound =>
      'No hay grabaciones de oración disponibles para esta ronda.';

  @override
  String get recordingExpiredLabel => 'Grabación vencida';

  @override
  String get recordingUnavailableLabel => 'Grabación no disponible';

  @override
  String historyPrayerLocationStatus(String location, String status) {
    return '$location · $status';
  }

  @override
  String get whatCanWePrayForTitle => '¿Por qué podemos orar?';

  @override
  String get titleFieldHint => 'Título breve, p. ej. Sanidad para mi madre';

  @override
  String get howToShareLabel => '¿Cómo quieres compartirlo?';

  @override
  String get tellUsInYourVoiceLabel => 'Cuéntanoslo con tu propia voz';

  @override
  String get writeRequestBodyHint =>
      'Escribe lo que quieres que la gente ore. Desconocidos responderán con su voz.';

  @override
  String get writeRequestLabel => 'Escribe tu petición';

  @override
  String get addVoiceLabel => 'Añade tu voz';

  @override
  String get writeOrVoiceRequiredError =>
      'Escribe una petición o graba tu voz.';

  @override
  String charCountLabel(int count, int max) {
    return '$count / $max';
  }

  @override
  String get postAnonymouslyLabel => 'Publicar de forma anónima';

  @override
  String get onlyCityShownSubtitle => 'Solo se muestra tu ciudad';

  @override
  String get newRequestRetentionNote =>
      'Tu solicitud permanece abierta por 24 horas y recibe hasta 100 oraciones de voz. Cuando termina el día, se eliminan tanto la solicitud como las grabaciones de oración; los detalles de la solicitud y los nombres de quienes oraron se conservan.';

  @override
  String get openRequestLimitError => 'Ya tienes tres solicitudes abiertas.';

  @override
  String get postRequestFailedError =>
      'No se pudo publicar tu solicitud. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get postingEllipsis => 'Publicando…';

  @override
  String get postRequestButton => 'Publicar solicitud';

  @override
  String get requestPostedTitle => 'Solicitud publicada';

  @override
  String get requestPostedBody =>
      'La gente puede orar por ti durante las próximas 24 horas. Las oraciones de hoy aparecen en \"Para mí\".';

  @override
  String requestLimitTitle(int max) {
    return 'Tienes $max solicitudes abiertas';
  }

  @override
  String requestLimitBody(int max) {
    return 'Para mantener el muro justo, cada persona puede tener hasta $max solicitudes abiertas a la vez. Puedes publicar una nueva en cuanto termine una de las tuyas.';
  }

  @override
  String get prayAgainPostFailedError =>
      'No se pudo publicar esta ronda. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String prayAgainPostedTitle(int round) {
    return 'La ronda $round está en el muro';
  }

  @override
  String prayAgainPostedBody(String title, String count) {
    return '\"$title\" está abierta por otras 24 horas. Las $count personas que oraron antes siguen en tu lista.';
  }

  @override
  String prayAgainKicker(int round) {
    return 'Orar de nuevo · ronda $round';
  }

  @override
  String get prayAgainPostItTitle => 'Publícala por otras 24 horas';

  @override
  String get prayAgainVoiceExpiredNote =>
      'Tu grabación venció. Esta ronda comparte el título de tu solicitud como texto.';

  @override
  String get prayAgainTextSharedNote =>
      'Tu solicitud original se compartirá de nuevo. Las rondas anteriores y quienes oraron permanecen en el Historial.';

  @override
  String get prayedSoFarLabel => 'Oradas hasta ahora';

  @override
  String peopleCountValue(String count) {
    return '$count personas';
  }

  @override
  String get thisRoundLabel => 'Esta ronda';

  @override
  String thisRoundValue(int max) {
    return '24 horas · hasta $max oraciones';
  }

  @override
  String get limitLabel => 'Límite';

  @override
  String get oneActiveRoundValue => 'Una ronda activa a la vez';

  @override
  String get postAgainButton => 'Publicar de nuevo';

  @override
  String get waitThenSendAgainError =>
      'Espera un momento y luego toca Enviar de nuevo.';

  @override
  String get recordingStillHereError =>
      'Tu grabación sigue aquí. Puedes enviar la misma toma de nuevo.';

  @override
  String get alreadyPrayedTodayError => 'Ya oraste por esta solicitud hoy.';

  @override
  String get requestReachedMaxPrayersError =>
      'Esta solicitud llegó a 100 oraciones. Todavía puedes escucharlas.';

  @override
  String get requestExpiredError => 'Esta solicitud ha terminado.';

  @override
  String get sendPrayerFailedError =>
      'No se pudo enviar tu oración. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get prayerSentTitle => 'Oración enviada';

  @override
  String get prayerSentBody =>
      'Tu voz estará disponible para ellos hasta que termine este día de solicitud, luego la grabación se elimina.';

  @override
  String get requestEndedTitle => 'Esta solicitud ha terminado';

  @override
  String get requestEndedBody =>
      'El día de oración de 24 horas terminó. Sus grabaciones ya no están disponibles.';

  @override
  String requestSheetKicker(int hours, String author, String place) {
    return '$hours horas restantes · $author, $place';
  }

  @override
  String get voicePrayersHeader => 'Oraciones de voz';

  @override
  String get youPrayedBody =>
      'Tu oración de 20 segundos fue entregada. Ellos escucharán tu voz.';

  @override
  String get prayForThemTitle => 'Ora por ellos';

  @override
  String get cannotPrayOwnRequestNote =>
      'No puedes orar por tu propia petición. Compártela y otros lo harán.';

  @override
  String get speakShortPrayerLabel => 'Di una oración corta';

  @override
  String get prayerPlaybackSampleText =>
      'Señor, por favor acompáñalos hoy. Amén.';

  @override
  String get sendingEllipsis => 'Enviando…';

  @override
  String sendInCountdown(String clock) {
    return 'Enviar en $clock';
  }

  @override
  String get sendMyPrayerButton => 'Enviar mi oración';

  @override
  String get requestFullBold => 'Esta solicitud está llena.';

  @override
  String requestFullRest(int max) {
    return ' $max personas ya oraron, así que la grabación está cerrada. Todavía puedes escuchar cada oración.';
  }

  @override
  String get thankYouSentTitle => 'Agradecimiento enviado';

  @override
  String thankYouSentBody(String people, String share, String title) {
    return '$people personas acaban de recibir $share puntos cada una, con una nota de que su oración por \"$title\" fue respondida.';
  }

  @override
  String loveGiftKicker(String title) {
    return 'Regalo de amor · $title';
  }

  @override
  String thankPeopleWhoPrayedTitle(String people) {
    return 'Agradece a las $people personas que oraron';
  }

  @override
  String get customAmountHint => 'Cantidad personalizada';

  @override
  String get pointsSuffix => 'puntos';

  @override
  String sharePerPersonValue(String amount) {
    return '$amount puntos';
  }

  @override
  String get youGiveLabel => 'Tú das';

  @override
  String get splitEvenlyLabel => 'Repartido en partes iguales, cada uno recibe';

  @override
  String get balanceAfterLabel => 'Tu saldo después';

  @override
  String get loveGiftKeepNotePrefix => 'Todos los que oraron';

  @override
  String loveGiftKeepNoteRoundsClause(int rounds) {
    return ', en las $rounds rondas,';
  }

  @override
  String get loveGiftKeepNoteSuffix =>
      ' reciben la misma parte. Sus voces se eliminaron después de 24 horas, pero se conservaron sus nombres para poder agradecerles, con una nota de que esta oración fue respondida.';

  @override
  String sendAmountPointsButton(String amount) {
    return 'Enviar $amount puntos';
  }

  @override
  String get sendPointsButton => 'Enviar puntos';

  @override
  String get genericClose => 'Cerrar';

  @override
  String get genericCancel => 'Cancelar';

  @override
  String get genericSave => 'Guardar';

  @override
  String get genericLoadMore => 'Cargar más';

  @override
  String get circlesKicker => 'Iglesias, grupos, amigos';

  @override
  String get circlesTitle => 'Tus círculos';

  @override
  String get circlesIntro =>
      'Cualquier grupo puede crear un círculo: una iglesia, un estudio bíblico o un grupo de amigos. Cada uno lee su propia Biblia y ora en comunidad, sin límites dentro.';

  @override
  String get circlesCreateButton => 'Crear';

  @override
  String get circlesFindPublicButton => 'Buscar públicos';

  @override
  String get circlesCodeButton => 'Código';

  @override
  String get circlesLoadFailed => 'No se pudieron cargar tus círculos.';

  @override
  String get circlesEmptyNote =>
      'Todavía no te has unido a ningún círculo. Crea uno, busca un círculo público o únete con un código.';

  @override
  String get circlesMemberCountNote =>
      'Nunca se muestra el número de miembros, así que una iglesia grande y un grupo pequeño son iguales. Los círculos se comparan por cuántas veces han terminado la Biblia.';

  @override
  String get circlesDemoNote =>
      'Estos círculos son datos de ejemplo para la demo. Nada aquí se guarda ni se comparte.';

  @override
  String get circleProgressNotTrackedShort => 'Progreso aún no registrado';

  @override
  String get circleProgressNotTrackedNote =>
      'El progreso bíblico del círculo todavía no se registra.';

  @override
  String get circleVisibilityPublic => 'Público';

  @override
  String get circleVisibilityPrivate => 'Privado';

  @override
  String get circleRoleOwnerSuffix => 'propietario';

  @override
  String get circleRoleAdminSuffix => 'admin';

  @override
  String get circleCreateFailedError =>
      'No se pudo crear tu círculo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get circleCreatedTitle => 'Círculo creado';

  @override
  String circleCreatedPublicBody(String name) {
    return '$name es público: cualquiera puede encontrarlo y unirse.';
  }

  @override
  String circleCreatedPrivateBody(String name) {
    return '$name es privado: comparte un código de invitación para que otros puedan unirse.';
  }

  @override
  String get circlesCreateHeaderTitle => 'Crear un círculo';

  @override
  String get circleNameHint => 'Nombre del círculo';

  @override
  String get circleDescriptionHintOptional =>
      '¿Para qué es este círculo? (opcional)';

  @override
  String get circleWhoCanFindLabel => '¿Quién puede encontrar este círculo?';

  @override
  String get circlePublicNote =>
      'Cualquiera puede encontrar y unirse a un círculo público.';

  @override
  String get circlePrivateNote =>
      'A un círculo privado solo se puede unir con un código de invitación.';

  @override
  String get circleLanguageHintOptional => 'Idioma (opcional)';

  @override
  String get circleCountryHintOptional => 'País (opcional)';

  @override
  String get circleCreatingEllipsis => 'Creando…';

  @override
  String get circleCreateSubmitButton => 'Crear círculo';

  @override
  String get circlesFindHeaderTitle => 'Buscar un círculo público';

  @override
  String get circleSearchByNameHint => 'Buscar por nombre';

  @override
  String get circleJoinFailedError =>
      'No se pudo unir. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get circleNoPublicCirclesYet => 'Todavía no hay círculos públicos.';

  @override
  String circleNoPublicCirclesMatch(String query) {
    return 'Ningún círculo público coincide con \"$query\".';
  }

  @override
  String get circleJoinedButton => 'Unido';

  @override
  String get circleJoiningEllipsis => 'Uniéndose…';

  @override
  String get circleJoinButton => 'Unirse';

  @override
  String get circleCodeInvalidError =>
      'Este código no es válido o ya no está disponible.';

  @override
  String get circleJoinedTitle => 'Unido';

  @override
  String circleJoinedBody(String name) {
    return 'Ahora eres parte de $name.';
  }

  @override
  String get circleJoinWithCodeTitle => 'Unirse con un código';

  @override
  String get circleJoinCodeInstructions =>
      'Pide al círculo su código de invitación y luego ingrésalo abajo.';

  @override
  String get circleInvitationCodeHint => 'Código de invitación';

  @override
  String get circleJoinCircleButton => 'Unirse al círculo';

  @override
  String get circleSettingsUpdatedToast =>
      'Configuración del círculo actualizada.';

  @override
  String get circleSaveFailedError =>
      'No se pudo guardar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get circleCreateInviteFailedError =>
      'No se pudo crear una invitación. Inténtalo de nuevo.';

  @override
  String get circleInviteRevokedToast => 'Invitación revocada.';

  @override
  String get circleRevokeInviteFailedError =>
      'No se pudo revocar la invitación.';

  @override
  String get circleInviteCodeCopiedToast => 'Código de invitación copiado.';

  @override
  String get circleCopyCodeFailedError => 'No se pudo copiar el código.';

  @override
  String circleLeftToast(String name) {
    return 'Saliste de $name.';
  }

  @override
  String get circleTransferOwnershipError =>
      'Transfiere la propiedad antes de salir de este círculo.';

  @override
  String get circleLeaveFailedError =>
      'No se pudo salir. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get circleUpdatesLoadFailedError =>
      'No se pudo cargar la actividad de este círculo.';

  @override
  String get circleProgressLoadFailedError =>
      'No se pudo cargar el progreso bíblico de este círculo.';

  @override
  String get circlePrayersLoadFailedError =>
      'No se pudieron cargar las peticiones de oración de este círculo.';

  @override
  String get circleMembersLoadFailedError =>
      'No se pudieron cargar los miembros de este círculo.';

  @override
  String get circleRemoveOwnerError =>
      'No se puede quitar a la persona propietaria del círculo.';

  @override
  String get circleRemoveForbiddenError =>
      'No tienes permiso para quitar miembros de este círculo.';

  @override
  String circleRemoveAlreadyGoneError(String name) {
    return '$name ya no es miembro de este círculo.';
  }

  @override
  String get circleRemoveFailedError =>
      'No se pudo quitar a este miembro. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get circlePrayerSignInError =>
      'Vuelve a iniciar sesión para actualizar esta petición de oración.';

  @override
  String get circlePrayerMarkAnswered => 'Marcar como respondida';

  @override
  String get circlePrayerNotAuthorError =>
      'Solo el autor puede marcar esta petición como respondida.';

  @override
  String get circlePrayerAccessError =>
      'Ya no puedes acceder a esta petición de oración.';

  @override
  String get circlePrayerPostFailedError =>
      'No se pudo publicar tu petición. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get circlePrayerPostForbiddenError =>
      'Ya no eres miembro de este círculo.';

  @override
  String get circleUnavailableError =>
      'Este círculo está archivado, así que su muro de oración es solo de lectura.';

  @override
  String get circleDetailTitle => 'Círculo';

  @override
  String get circleLoadFailedError => 'No se pudo cargar este círculo.';

  @override
  String get circleSettingsHeader => 'Configuración del círculo';

  @override
  String get circleEditSettingsButton => 'Editar configuración';

  @override
  String get circleLeavingEllipsis => 'Saliendo…';

  @override
  String get circleLeaveCircleButton => 'Salir del círculo';

  @override
  String get circleEditCircleTitle => 'Editar círculo';

  @override
  String get circleDescriptionHintPlainOptional => 'Descripción (opcional)';

  @override
  String get circleLanguageHintPlain => 'Idioma';

  @override
  String get circleCountryHintPlain => 'País';

  @override
  String get circleSavingEllipsis => 'Guardando…';

  @override
  String get circleMembersHeader => 'Miembros';

  @override
  String circleJoinedOnLabel(String date) {
    return 'Se unió el $date';
  }

  @override
  String get circleRoleOwnerBadge => 'Propietario';

  @override
  String get circleRoleAdminBadge => 'Admin';

  @override
  String get circleRoleMemberBadge => 'Miembro';

  @override
  String get circleInvitationsHeader => 'Invitaciones';

  @override
  String get circleCopyInviteCodeSemantics => 'Copiar código de invitación';

  @override
  String get circleRevokeInviteSemantics => 'Revocar invitación';

  @override
  String get circleCreateInviteCodeButton => 'Crear código de invitación';

  @override
  String get circleTabUpdates => 'Novedades';

  @override
  String get circleTabBible => 'Biblia';

  @override
  String get circleTabPrayers => 'Oraciones';

  @override
  String get circleTabMembers => 'Miembros';

  @override
  String get circleInviteButton => 'Invitar';

  @override
  String get circleListenButton => 'Escuchar';

  @override
  String get circleBackToCirclesSemantics => 'Volver a los círculos';

  @override
  String get circleYouAreOwnerSuffix => 'eres el propietario';

  @override
  String get circleYouAreAdminSuffix => 'eres administrador';

  @override
  String get circleStatBibleFinished => 'Biblia terminada';

  @override
  String circleStatRoundLabel(int round) {
    return 'ronda $round';
  }

  @override
  String get circleStatPrayersThisWeek => 'oraciones esta semana';

  @override
  String get circleReadingTitle => 'Lectura bíblica compartida';

  @override
  String get circleReadingRefresh => 'Actualizar la lectura compartida';

  @override
  String get circleReadingEmpty => 'Aún no se ha elegido un capítulo.';

  @override
  String get circleReadingChoose => 'Elegir un capítulo';

  @override
  String get circleReadingOpen => 'Leer capítulo';

  @override
  String circleReadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros han leído este capítulo',
      one: '1 miembro ha leído este capítulo',
    );
    return '$_temp0';
  }

  @override
  String circleReadingSetBy(String name, String time) {
    return 'Selección de $name · $time';
  }

  @override
  String get circleReadingReadOnly =>
      'No puedes cambiar la lectura de este círculo.';

  @override
  String get circleReadingInvalid =>
      'Elige una traducción, un libro y un capítulo válidos.';

  @override
  String get circleUpdatesRefresh => 'Actualizar actividad';

  @override
  String get circleUpdatesHeader => 'Lo último';

  @override
  String get circleUpdatesDashboardLabel => 'Panel';

  @override
  String get circleUpdatesEmptyNote => 'Aún no hay actividad en este círculo.';

  @override
  String circleUpdateAskedLabel(String name, String title) {
    return '$name pidió oración: “$title”';
  }

  @override
  String circleUpdatePrayedLabel(String name, String message) {
    return '$name oró por $message';
  }

  @override
  String circleUpdateRequestAnsweredLabel(String name, String message) {
    return '$name marcó “$message” como respondida';
  }

  @override
  String circleUpdateReadingChangedLabel(String name, String message) {
    return '$name cambió la lectura del círculo a $message';
  }

  @override
  String circleBibleOverlineLabel(String language, int round) {
    return 'Nuestra Biblia · $language · Ronda $round';
  }

  @override
  String circleBibleFinishedBadge(int times) {
    return 'Terminada $times×';
  }

  @override
  String circleBibleVersesCounter(String read, String total) {
    return '$read de $total versículos';
  }

  @override
  String get circleBibleRoundNote =>
      'Solo los miembros escuchan estas voces. Lee los versículos que quieras, en cualquier libro. Cuando se lea cada versículo, el círculo empieza la siguiente ronda.';

  @override
  String get circleBooksHeader => 'Libros';

  @override
  String get circleBooksAllLabel => 'Los 66';

  @override
  String circleBookVersesLabel(String read, String total) {
    return '$read / $total versículos';
  }

  @override
  String circlePrayersNote(String circleName) {
    return 'Solo los miembros de $circleName ven esto. El mismo muro, Para mí e Historial que la pestaña Oraciones. Las peticiones del círculo no tienen límite diario.';
  }

  @override
  String get circlePrayerTabWall => 'Muro';

  @override
  String get circlePrayerTabForMe => 'Para mí';

  @override
  String get circlePrayerTabHistory => 'Historial';

  @override
  String get circlePrayerSearchHint => 'Buscar peticiones';

  @override
  String get circlePrayerSortNewest => 'Recientes';

  @override
  String get circlePrayerSortEndingSoon => 'Por vencer';

  @override
  String get circlePrayerFilterSaved => 'Guardadas';

  @override
  String get circlePrayerFilterNotPrayedToday => 'Sin orar hoy';

  @override
  String get circlePrayerAskButton => 'Pedir oración';

  @override
  String get circlePrayerEmptyNote => 'Aún no hay peticiones de oración.';

  @override
  String get circlePrayerForMeEmptyNote =>
      'Aún no hay nuevas oraciones de voz para tus peticiones.';

  @override
  String get circlePrayerHistoryEmptyNote => 'Aún no hay peticiones pasadas.';

  @override
  String get circlePrayerComposeTitle => 'Pedir oración';

  @override
  String get circleAskForPrayerHint => '¿Qué tienes en el corazón?';

  @override
  String get circlePrayerPostButton => 'Publicar';

  @override
  String get circlePrayerPostingEllipsis => 'Publicando…';

  @override
  String circleMembersVersesReadLabel(int count) {
    return '$count versículos leídos';
  }

  @override
  String get circleRemoveMemberButton => 'Quitar';

  @override
  String circleMemberRemovedToast(String name) {
    return '$name fue eliminado.';
  }

  @override
  String get circleInvitePeopleButton => 'Invitar personas';

  @override
  String get pointsBalancePill => 'Tu saldo';

  @override
  String pointsPerDollarPill(int count) {
    return '$count pts = \$1';
  }

  @override
  String get pointsStayInsideAppNote => 'Los puntos se quedan dentro de la app';

  @override
  String get pointsAddPointsTitle => 'Agregar puntos';

  @override
  String get pointsDemoPackNote =>
      'Solo demo: tocar un paquete agrega puntos sin cobrar nada. La app real usaría la compra dentro de la app de App Store / Google Play.';

  @override
  String get pointsActivityTitle => 'Actividad';

  @override
  String pointsPackPurchaseToast(String points) {
    return '+$points puntos (demo)';
  }

  @override
  String pointsActivityBoughtTitle(String points) {
    return 'Compraste $points puntos';
  }

  @override
  String get pointsActivityDemoPurchaseSubtitle =>
      'Compra de prueba, sin cargo';

  @override
  String get pointsActivityLoveGiftSentTitle => 'Regalo de amor enviado';

  @override
  String pointsActivitySplitEvenlySubtitle(int recipients) {
    return 'Repartido en partes iguales entre $recipients personas que oraron';
  }

  @override
  String get pointsOfflineBooksHeader => 'Tus libros sin conexión';

  @override
  String pointsOwnedCountSuffix(int count) {
    return '$count comprados';
  }

  @override
  String get pointsSignInForOfflineNote =>
      'Inicia sesión con tu correo para comprar libros y leerlos sin conexión.';

  @override
  String get pointsBuyBookNote =>
      'Compra un libro desde su página en la pestaña Biblia para leerlo sin internet.';

  @override
  String pointsBookDetailLabel(int chapters, String translation) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos',
      one: '1 capítulo',
    );
    return '$_temp0 · $translation';
  }

  @override
  String get pointsBoughtOnceNote =>
      'Comprado una vez, es tuyo en todos los dispositivos. Descargarlo de nuevo siempre es gratis.';

  @override
  String get adminBackToHomeSemantics => 'Volver a Inicio';

  @override
  String get adminModeratorsOnlyTitle => 'Solo moderadores';

  @override
  String get adminModeratorsOnlyBody =>
      'La cola de reportes es para moderadores y administradores.';

  @override
  String get adminReportQueueTitle => 'Cola de reportes';

  @override
  String get adminTagLabel => 'ADMIN';

  @override
  String get adminStatToReview => 'por revisar';

  @override
  String get adminStatTotalReports => 'reportes en total';

  @override
  String get adminStatRemovedThisWeek => 'eliminados esta semana';

  @override
  String get adminQueueExplainer =>
      'Una voz llega aquí cuando seis personas la reportan. Nada se oculta hasta que un moderador decide: mantenerla, o eliminarla y reabrir el versículo para el siguiente lector.';

  @override
  String get adminQueueEmptyNote => 'Nada que revisar. ¡Gracias!';

  @override
  String adminReportCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'REPORTES',
      one: 'REPORTE',
    );
    return '$_temp0';
  }

  @override
  String adminReadByDetailLabel(String name, String detail) {
    return 'Leído por $name · $detail';
  }

  @override
  String get reportStatusReported => 'Reportado';

  @override
  String get reportStatusFlagged => 'Marcado para revisión';

  @override
  String get reportStatusKept => 'Conservado';

  @override
  String get reportStatusRemoved => 'Eliminado · versículo reabierto';

  @override
  String adminReasonCountLabel(String reason, int count) {
    return '$reason ×$count';
  }

  @override
  String get adminPlayReportedRecordingSemantics =>
      'Reproducir grabación reportada';

  @override
  String get adminStartReviewButton => 'Iniciar revisión';

  @override
  String get adminRemoveReopenButton => 'Eliminar, reabrir versículo';

  @override
  String get adminKeepButton => 'Conservar';

  @override
  String adminRemovedToast(String reference) {
    return '$reference eliminado. El versículo está abierto de nuevo.';
  }

  @override
  String adminKeptToast(String reference) {
    return '$reference conservado';
  }

  @override
  String adminUnderReviewToast(String reference) {
    return '$reference está en revisión';
  }

  @override
  String get adminOfflineRetryError =>
      'Estás sin conexión. Intenta de nuevo cuando estés conectado.';

  @override
  String get accountKicker => 'Tu cuenta';

  @override
  String get accountExampleAccountLabel => 'Cuenta de ejemplo';

  @override
  String get accountEditProfileButton => 'Editar perfil';

  @override
  String get accountSignOutButton => 'Cerrar sesión';

  @override
  String get accountSigningOutEllipsis => 'Cerrando sesión…';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get editProfileNameHint => 'Nombre';

  @override
  String get editProfileCityHint => 'Ciudad';

  @override
  String get editProfileCountryHint => 'País';

  @override
  String get editProfileChurchHint => 'Iglesia';

  @override
  String get editProfileNameTooLongError =>
      'Mantén tu nombre en menos de 100 caracteres.';

  @override
  String get editProfileCityTooLongError =>
      'Mantén tu ciudad en menos de 100 caracteres.';

  @override
  String get editProfileCountryTooLongError =>
      'Mantén tu país en menos de 100 caracteres.';

  @override
  String get editProfileChurchTooLongError =>
      'Mantén tu iglesia en menos de 150 caracteres.';

  @override
  String get editProfileFillOneFieldError => 'Completa al menos un campo.';

  @override
  String get editProfileUpdatedToast => 'Perfil actualizado.';

  @override
  String get editProfileBadRequestError =>
      'Revisa tus datos e inténtalo de nuevo.';

  @override
  String get editProfileUnauthorizedError =>
      'Inicia sesión de nuevo para actualizar tu perfil.';

  @override
  String authNetworkError(String appName) {
    return 'No se puede conectar con $appName. Revisa tu conexión.';
  }

  @override
  String get genericSomethingWentWrongError =>
      'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get authCreateAccountTitle => 'Crea tu cuenta';

  @override
  String get authWelcomeBackTitle => 'Bienvenido de nuevo';

  @override
  String get authNameOptionalHint => 'Nombre (opcional)';

  @override
  String get authEmailHint => 'Correo';

  @override
  String get authPasswordWithMinHint => 'Contraseña (mínimo 8 caracteres)';

  @override
  String get authPasswordHint => 'Contraseña';

  @override
  String get authNameTooLongError =>
      'Mantén tu nombre en menos de 100 caracteres.';

  @override
  String get authEnterEmailError => 'Ingresa tu correo.';

  @override
  String get authInvalidEmailError => 'Eso no parece un correo.';

  @override
  String get authEnterPasswordError => 'Ingresa tu contraseña.';

  @override
  String get authPasswordTooShortError => 'Usa al menos 8 caracteres.';

  @override
  String get authBadRequestError => 'Revisa tu correo y contraseña.';

  @override
  String get authUnauthorizedError => 'Correo o contraseña incorrectos.';

  @override
  String get authConflictError => 'Ese correo ya tiene una cuenta.';

  @override
  String get authPleaseWaitEllipsis => 'Espera un momento…';

  @override
  String get authCreateAccountButton => 'Crear cuenta';

  @override
  String get authSignInButton => 'Iniciar sesión';

  @override
  String get authSignInInsteadButton => 'Iniciar sesión en su lugar';

  @override
  String get authSwitchToSignInLink => '¿Tienes una cuenta? Inicia sesión';

  @override
  String get authSwitchToCreateLink => '¿Nuevo aquí? Crea una cuenta';

  @override
  String get accountDiagnosticsButton => 'Diagnóstico';

  @override
  String get recorderYourRecordingLabel => 'Tu grabación';

  @override
  String get recorderListenBeforeUploadSubtitle => 'Escucha antes de subir';

  @override
  String get recorderSimulatedTakeNothingToPlayToast =>
      'Toma simulada: no hay nada que reproducir';

  @override
  String get recorderSimulatedPlaybackSubtitle => 'Reproducción simulada';

  @override
  String recorderIdleNote(String label, int maxSeconds) {
    return '$label · hasta $maxSeconds segundos';
  }

  @override
  String get recorderRecordingNote => 'Grabando… toca para detener';

  @override
  String get recorderSimulatedDoneNote =>
      'Toma simulada (sin micrófono todavía). Escúchala y luego súbela.';

  @override
  String get recorderDoneNote => 'Escúchala y luego súbela.';

  @override
  String get recorderPauseButton => 'Pausar';

  @override
  String get recorderResumeButton => 'Reanudar';

  @override
  String get recorderListenBackButton => 'Escuchar de nuevo';

  @override
  String get recorderStopButton => 'Detener';

  @override
  String get recorderRecordAgainButton => 'Grabar de nuevo';

  @override
  String get recorderStopRecordingSemantics => 'Detener grabación';

  @override
  String countdownHoursLeftSemantics(int hours) {
    return '$hours horas restantes';
  }

  @override
  String get voiceRowStopPlaybackSemantics => 'Detener reproducción';

  @override
  String get microphoneDeniedError =>
      'Permite el micrófono para grabar. Puedes cambiarlo en la configuración de tu dispositivo.';

  @override
  String get microphoneStartFailedError =>
      'El micrófono no pudo iniciarse. Inténtalo de nuevo.';

  @override
  String get topBarAccountSemantics => 'Tu cuenta';

  @override
  String topBarRegionSemanticsWithCode(String country, String code) {
    return 'País e idioma: $country, $code';
  }

  @override
  String topBarRegionSemanticsNoCode(String country) {
    return 'País e idioma: $country';
  }

  @override
  String nowPlayingPositionSuffix(int index, int count) {
    return ' · $index de $count';
  }

  @override
  String get nowPlayingErrorSubtitle =>
      'No se pudo reproducir. Toca la grabación para reintentar.';

  @override
  String get nowPlayingLoadingSubtitle => 'Cargando grabación...';

  @override
  String get nowPlayingStopSemantics => 'Detener';
}
