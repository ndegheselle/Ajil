///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsFr = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$activities$fr activities = Translations$activities$fr.internal(_root);
	late final Translations$activityEditor$fr activityEditor = Translations$activityEditor$fr.internal(_root);
	late final Translations$app$fr app = Translations$app$fr.internal(_root);
	late final Translations$create$fr create = Translations$create$fr.internal(_root);
	late final Translations$followUp$fr followUp = Translations$followUp$fr.internal(_root);
	late final Translations$inventory$fr inventory = Translations$inventory$fr.internal(_root);
	late final Translations$notifications$fr notifications = Translations$notifications$fr.internal(_root);
	late final Translations$pedagogy$fr pedagogy = Translations$pedagogy$fr.internal(_root);
	late final Translations$planning$fr planning = Translations$planning$fr.internal(_root);
	late final Translations$resources$fr resources = Translations$resources$fr.internal(_root);
	late final Translations$reviews$fr reviews = Translations$reviews$fr.internal(_root);
	late final Translations$sharing$fr sharing = Translations$sharing$fr.internal(_root);
	late final Translations$structures$fr structures = Translations$structures$fr.internal(_root);
	late final Translations$tasks$fr tasks = Translations$tasks$fr.internal(_root);
	late final Translations$threads$fr threads = Translations$threads$fr.internal(_root);
	late final Translations$ui$fr ui = Translations$ui$fr.internal(_root);
	late final Translations$user$fr user = Translations$user$fr.internal(_root);
	late final Translations$validations$fr validations = Translations$validations$fr.internal(_root);
}

// Path: activities
class Translations$activities$fr {
	Translations$activities$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '{minutes} min'
	String minutes({required Object minutes}) => '${minutes} min';

	/// fr: 'Brouillon'
	String get draft => 'Brouillon';

	late final Translations$activities$catalogue$fr catalogue = Translations$activities$catalogue$fr.internal(_root);
	late final Translations$activities$filters$fr filters = Translations$activities$filters$fr.internal(_root);
	late final Translations$activities$fields$fr fields = Translations$activities$fields$fr.internal(_root);
	Map<String, String> get format => {
		'smallGame': 'Petit jeu',
		'bigGame': 'Grand jeu',
		'workshop': 'Atelier',
	};
	Map<String, String> get practice => {
		'manualCreation': 'Création manuelle',
		'expression': 'Expression',
		'cooking': 'Cuisine',
		'observation': 'Observation',
		'music': 'Musique',
		'experimentation': 'Expérimentation',
	};
	Map<String, String> get imaginaryRule => {
		'none': 'Aucun imaginaire nécessaire',
		'adaptable': 'Habillage adaptable',
		'required': 'Imaginaire imposé',
	};
	Map<String, String> get childrenPace => {
		'calm': 'Calme',
		'dynamic': 'Dynamique',
	};
	Map<String, String> get hostEffort => {
		'low': 'Faible',
		'medium': 'Moyenne',
		'high': 'Importante',
	};
	Map<String, String> get season => {
		'autumn': 'Automne',
		'winter': 'Hiver',
		'spring': 'Printemps',
		'summer': 'Été',
	};
	Map<String, String> get stepKind => {
		'prepare': 'Préparer le jeu',
		'custom': 'Étape libre',
		'conclusion': 'Conclusion',
	};
	late final Translations$activities$sheet$fr sheet = Translations$activities$sheet$fr.internal(_root);
	late final Translations$activities$actions$fr actions = Translations$activities$actions$fr.internal(_root);
	late final Translations$activities$favorites$fr favorites = Translations$activities$favorites$fr.internal(_root);
	late final Translations$activities$run$fr run = Translations$activities$run$fr.internal(_root);
	late final Translations$activities$feedback$fr feedback = Translations$activities$feedback$fr.internal(_root);
	late final Translations$activities$preparation$fr preparation = Translations$activities$preparation$fr.internal(_root);
	late final Translations$activities$screens$fr screens = Translations$activities$screens$fr.internal(_root);
}

// Path: activityEditor
class Translations$activityEditor$fr {
	Translations$activityEditor$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$activityEditor$screens$fr screens = Translations$activityEditor$screens$fr.internal(_root);
}

// Path: app
class Translations$app$fr {
	Translations$app$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$app$dock$fr dock = Translations$app$dock$fr.internal(_root);
}

// Path: create
class Translations$create$fr {
	Translations$create$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$create$screens$fr screens = Translations$create$screens$fr.internal(_root);
}

// Path: followUp
class Translations$followUp$fr {
	Translations$followUp$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$followUp$screens$fr screens = Translations$followUp$screens$fr.internal(_root);
	Map<String, String> get segments => {
		'toDo': 'À faire',
		'reviews': 'Bilans',
		'history': 'Historique',
	};
	late final Translations$followUp$history$fr history = Translations$followUp$history$fr.internal(_root);
}

// Path: inventory
class Translations$inventory$fr {
	Translations$inventory$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$inventory$screens$fr screens = Translations$inventory$screens$fr.internal(_root);
}

// Path: notifications
class Translations$notifications$fr {
	Translations$notifications$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$notifications$screens$fr screens = Translations$notifications$screens$fr.internal(_root);
}

// Path: pedagogy
class Translations$pedagogy$fr {
	Translations$pedagogy$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$pedagogy$screens$fr screens = Translations$pedagogy$screens$fr.internal(_root);
}

// Path: planning
class Translations$planning$fr {
	Translations$planning$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$planning$screens$fr screens = Translations$planning$screens$fr.internal(_root);
	Map<String, String> get modes => {
		'schedule': 'Planning',
		'day': 'Jour',
		'days': 'Plusieurs jours',
		'week': 'Semaine',
		'month': 'Mois',
	};

	/// fr: '(one) {{n} jour} (other) {{n} jours}'
	String dayCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} jour',
		other: '${n} jours',
	);

	/// fr: 'Affichage'
	String get view => 'Affichage';

	/// fr: 'Moins de jours'
	String get fewerDays => 'Moins de jours';

	/// fr: 'Plus de jours'
	String get moreDays => 'Plus de jours';

	/// fr: 'Choisir une date'
	String get pickDate => 'Choisir une date';

	/// fr: 'Ajouter'
	String get add => 'Ajouter';

	/// fr: 'Rien de prévu.'
	String get emptyMonth => 'Rien de prévu.';

	/// fr: '+{n}'
	String more({required Object n}) => '+${n}';

	late final Translations$planning$picking$fr picking = Translations$planning$picking$fr.internal(_root);
	late final Translations$planning$block$fr block = Translations$planning$block$fr.internal(_root);
	late final Translations$planning$preparation$fr preparation = Translations$planning$preparation$fr.internal(_root);
	Map<String, String> get status => {
		'draft': 'Brouillon',
		'preparing': 'Préparation en cours',
		'ready': 'Prêt',
	};
	late final Translations$planning$dates$fr dates = Translations$planning$dates$fr.internal(_root);
}

// Path: resources
class Translations$resources$fr {
	Translations$resources$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$resources$screens$fr screens = Translations$resources$screens$fr.internal(_root);
}

// Path: reviews
class Translations$reviews$fr {
	Translations$reviews$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$reviews$screens$fr screens = Translations$reviews$screens$fr.internal(_root);
}

// Path: sharing
class Translations$sharing$fr {
	Translations$sharing$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$sharing$screens$fr screens = Translations$sharing$screens$fr.internal(_root);
}

// Path: structures
class Translations$structures$fr {
	Translations$structures$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$structures$screens$fr screens = Translations$structures$screens$fr.internal(_root);
}

// Path: tasks
class Translations$tasks$fr {
	Translations$tasks$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$tasks$screens$fr screens = Translations$tasks$screens$fr.internal(_root);
}

// Path: threads
class Translations$threads$fr {
	Translations$threads$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$threads$screens$fr screens = Translations$threads$screens$fr.internal(_root);
}

// Path: ui
class Translations$ui$fr {
	Translations$ui$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$ui$actions$fr actions = Translations$ui$actions$fr.internal(_root);
	late final Translations$ui$comingSoon$fr comingSoon = Translations$ui$comingSoon$fr.internal(_root);
	late final Translations$ui$errors$fr errors = Translations$ui$errors$fr.internal(_root);

	/// fr: 'Rechercher'
	String get search => 'Rechercher';

	late final Translations$ui$range$fr range = Translations$ui$range$fr.internal(_root);
}

// Path: user
class Translations$user$fr {
	Translations$user$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$user$login$fr login = Translations$user$login$fr.internal(_root);
	late final Translations$user$signUp$fr signUp = Translations$user$signUp$fr.internal(_root);
	late final Translations$user$onboarding$fr onboarding = Translations$user$onboarding$fr.internal(_root);
	late final Translations$user$filterDefaults$fr filterDefaults = Translations$user$filterDefaults$fr.internal(_root);
	Map<String, String> get location => {
		'park': 'Parc de jeux',
		'house': 'Maison',
		'balcony': 'Balcon',
		'car': 'Voiture',
		'city': 'Ville',
		'campaign': 'Campagne',
		'forest': 'Forêt',
		'mountain': 'Montagne',
		'pool': 'Piscine',
		'lake': 'Lac',
		'river': 'Rivière',
		'bath': 'Bain',
		'meal': 'Repas',
	};
	late final Translations$user$menu$fr menu = Translations$user$menu$fr.internal(_root);
	late final Translations$user$preferences$fr preferences = Translations$user$preferences$fr.internal(_root);
	late final Translations$user$account$fr account = Translations$user$account$fr.internal(_root);
	late final Translations$user$contents$fr contents = Translations$user$contents$fr.internal(_root);
}

// Path: validations
class Translations$validations$fr {
	Translations$validations$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$validations$screens$fr screens = Translations$validations$screens$fr.internal(_root);
}

// Path: activities.catalogue
class Translations$activities$catalogue$fr {
	Translations$activities$catalogue$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Catalogue'
	String get title => 'Catalogue';

	/// fr: 'Un jeu, une idée, un objectif…'
	String get searchHint => 'Un jeu, une idée, un objectif…';

	/// fr: 'Aucune activité ne correspond à votre recherche. Essayez d'élargir vos filtres.'
	String get empty => 'Aucune activité ne correspond à votre recherche. Essayez d\'élargir vos filtres.';

	/// fr: 'Aucune activité enregistrée pour l'instant. Touchez le cœur d'une activité pour la retrouver ici.'
	String get favoritesEmpty => 'Aucune activité enregistrée pour l\'instant. Touchez le cœur d\'une activité pour la retrouver ici.';

	Map<String, String> get segments => {
		'all': 'Toutes',
		'favorites': 'Favoris',
		'mine': 'Mes créations',
		'shared': 'Partagés avec moi',
	};
}

// Path: activities.filters
class Translations$activities$filters$fr {
	Translations$activities$filters$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Filtres'
	String get title => 'Filtres';

	/// fr: 'Filtrer les activités'
	String get open => 'Filtrer les activités';

	/// fr: '{count} lieux'
	String locations({required Object count}) => '${count} lieux';

	late final Translations$activities$filters$age$fr age = Translations$activities$filters$age$fr.internal(_root);
	late final Translations$activities$filters$participants$fr participants = Translations$activities$filters$participants$fr.internal(_root);
	late final Translations$activities$filters$profile$fr profile = Translations$activities$filters$profile$fr.internal(_root);
	Map<String, String> get quick => {
		'age': 'Âge',
		'participants': 'Enfants',
		'location': 'Lieu',
	};
}

// Path: activities.fields
class Translations$activities$fields$fr {
	Translations$activities$fields$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Format'
	String get format => 'Format';

	/// fr: 'Pratique (atelier)'
	String get practices => 'Pratique (atelier)';

	/// fr: 'Règle d'imaginaire'
	String get imaginaryRule => 'Règle d\'imaginaire';

	/// fr: 'Âge'
	String get age => 'Âge';

	/// fr: 'Effectif recommandé'
	String get participants => 'Effectif recommandé';

	/// fr: 'Rythme des enfants'
	String get childrenPace => 'Rythme des enfants';

	/// fr: 'Mobilisation de l'animateur'
	String get hostEffort => 'Mobilisation de l\'animateur';

	/// fr: 'Nombre d'animateurs requis'
	String get hosts => 'Nombre d\'animateurs requis';

	/// fr: 'Surveillance transversale des ateliers'
	String get crossSupervision => 'Surveillance transversale des ateliers';

	/// fr: 'Lieu'
	String get place => 'Lieu';

	/// fr: 'Intérieur'
	String get indoor => 'Intérieur';

	/// fr: 'Extérieur'
	String get outdoor => 'Extérieur';

	/// fr: 'Localisation détaillée'
	String get locations => 'Localisation détaillée';

	/// fr: 'Saisons'
	String get seasons => 'Saisons';

	/// fr: 'Consignes de sécurité'
	String get safetyInstructions => 'Consignes de sécurité';

	/// fr: 'Temps de préparation'
	String get preparationTime => 'Temps de préparation';

	/// fr: 'Temps de jeu'
	String get playTime => 'Temps de jeu';

	/// fr: 'Durée totale'
	String get totalTime => 'Durée totale';

	/// fr: 'Thème'
	String get themes => 'Thème';

	/// fr: 'Imaginaire'
	String get universes => 'Imaginaire';

	/// fr: 'Tags pédagogiques'
	String get goals => 'Tags pédagogiques';

	/// fr: 'Idéal pour…'
	String get idealFor => 'Idéal pour…';

	/// fr: 'Oui'
	String get yes => 'Oui';
}

// Path: activities.sheet
class Translations$activities$sheet$fr {
	Translations$activities$sheet$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '{count} joueurs'
	String participants({required Object count}) => '${count} joueurs';

	/// fr: '{min}–{max} joueurs'
	String participantsRange({required Object min, required Object max}) => '${min}–${max} joueurs';

	/// fr: '{count} animateur(s)'
	String hosts({required Object count}) => '${count} animateur(s)';

	/// fr: 'Préparation et matériel'
	String get preparation => 'Préparation et matériel';

	/// fr: 'Matériel, installation et ressources'
	String get preparationHint => 'Matériel, installation et ressources';

	/// fr: 'Caractéristiques'
	String get details => 'Caractéristiques';

	/// fr: 'Voir plus'
	String get more => 'Voir plus';

	/// fr: 'Voir moins'
	String get less => 'Voir moins';

	/// fr: 'Déroulé'
	String get steps => 'Déroulé';

	/// fr: 'Matériel et ressources'
	String get supplies => 'Matériel et ressources';

	/// fr: 'Ateliers'
	String get workshops => 'Ateliers';

	/// fr: '{count} adulte(s)'
	String adults({required Object count}) => '${count} adulte(s)';

	/// fr: 'Atelier {current} / {total}'
	String workshopIndex({required Object current, required Object total}) => 'Atelier ${current} / ${total}';

	/// fr: 'Matériel de l'atelier'
	String get workshopMaterials => 'Matériel de l\'atelier';

	/// fr: 'Quantité'
	String get quantity => 'Quantité';

	/// fr: 'Ouvrir la ressource'
	String get openResource => 'Ouvrir la ressource';
}

// Path: activities.actions
class Translations$activities$actions$fr {
	Translations$activities$actions$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Partager'
	String get share => 'Partager';

	/// fr: 'Modifier'
	String get edit => 'Modifier';

	/// fr: 'Enregistrée'
	String get saved => 'Enregistrée';

	/// fr: 'Mode guidé'
	String get guided => 'Mode guidé';

	/// fr: 'Mode rapide'
	String get quickMode => 'Mode rapide';
}

// Path: activities.favorites
class Translations$activities$favorites$fr {
	Translations$activities$favorites$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Activité enregistrée'
	String get added => 'Activité enregistrée';

	/// fr: 'Activité retirée des favoris'
	String get removed => 'Activité retirée des favoris';

	/// fr: 'Annuler'
	String get undo => 'Annuler';
}

// Path: activities.run
class Translations$activities$run$fr {
	Translations$activities$run$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Étape {current} / {total}'
	String step({required Object current, required Object total}) => 'Étape ${current} / ${total}';

	/// fr: 'Précédent'
	String get previous => 'Précédent';

	/// fr: 'Suivant'
	String get next => 'Suivant';

	/// fr: 'Terminer'
	String get finish => 'Terminer';

	/// fr: 'Cette activité n'a pas encore d'étape.'
	String get empty => 'Cette activité n\'a pas encore d\'étape.';

	/// fr: 'Consignes'
	String get instructions => 'Consignes';

	/// fr: 'Conseils'
	String get tips => 'Conseils';

	/// fr: 'Pour cette activité'
	String get advice => 'Pour cette activité';

	/// fr: 'Actions'
	String get actions => 'Actions';

	/// fr: 'Matériel de l'étape'
	String get supplies => 'Matériel de l\'étape';

	/// fr: 'Ce passage n'a pas pu être enregistré dans l'historique.'
	String get historyRefused => 'Ce passage n\'a pas pu être enregistré dans l\'historique.';
}

// Path: activities.feedback
class Translations$activities$feedback$fr {
	Translations$activities$feedback$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Bravo !'
	String get bravo => 'Bravo !';

	/// fr: 'Vous avez terminé « {name} ».'
	String finished({required Object name}) => 'Vous avez terminé « ${name} ».';

	/// fr: 'J'aime cette activité'
	String get like => 'J\'aime cette activité';

	/// fr: 'Un commentaire ?'
	String get comment => 'Un commentaire ?';

	/// fr: 'Ce qui a plu, ce qui a coincé…'
	String get commentPlaceholder => 'Ce qui a plu, ce qui a coincé…';

	/// fr: 'Quitter'
	String get leave => 'Quitter';

	/// fr: 'Votre avis n'a pas pu être enregistré.'
	String get saveRefused => 'Votre avis n\'a pas pu être enregistré.';
}

// Path: activities.preparation
class Translations$activities$preparation$fr {
	Translations$activities$preparation$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Préparation'
	String get title => 'Préparation';

	Map<String, String> get tabs => {
		'materials': 'Matériel',
		'setup': 'Installation',
		'advice': 'Conseils',
	};

	/// fr: 'Atelier · {name}'
	String workshop({required Object name}) => 'Atelier · ${name}';

	/// fr: 'Ressources'
	String get resources => 'Ressources';

	/// fr: 'Installation · {minutes} min'
	String setupTotal({required Object minutes}) => 'Installation · ${minutes} min';

	/// fr: 'Sécurité'
	String get safety => 'Sécurité';

	/// fr: 'Conseils'
	String get tips => 'Conseils';

	/// fr: 'Cette activité ne demande pas de matériel.'
	String get noMaterials => 'Cette activité ne demande pas de matériel.';

	/// fr: 'Rien à installer avant le jeu.'
	String get noSetup => 'Rien à installer avant le jeu.';

	/// fr: 'Pas de conseil particulier pour cette activité.'
	String get noAdvice => 'Pas de conseil particulier pour cette activité.';

	/// fr: 'Pour acheter ou rassembler ce matériel, ajoutez une préparation au Planning et liez-y cette activité.'
	String get hint => 'Pour acheter ou rassembler ce matériel, ajoutez une préparation au Planning et liez-y cette activité.';

	/// fr: 'Retour à la fiche'
	String get back => 'Retour à la fiche';
}

// Path: activities.screens
class Translations$activities$screens$fr {
	Translations$activities$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mode rapide'
	String get quick => 'Mode rapide';
}

// Path: activityEditor.screens
class Translations$activityEditor$screens$fr {
	Translations$activityEditor$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Créer une activité'
	String get create => 'Créer une activité';

	/// fr: 'Modifier l'activité'
	String get edit => 'Modifier l\'activité';
}

// Path: app.dock
class Translations$app$dock$fr {
	Translations$app$dock$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Catalogue'
	String get catalogue => 'Catalogue';

	/// fr: 'Planning'
	String get planning => 'Planning';

	/// fr: 'Créer'
	String get create => 'Créer';

	/// fr: 'Suivi'
	String get followUp => 'Suivi';

	/// fr: 'Pédagogie'
	String get pedagogy => 'Pédagogie';
}

// Path: create.screens
class Translations$create$screens$fr {
	Translations$create$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Créer'
	String get tab => 'Créer';
}

// Path: followUp.screens
class Translations$followUp$screens$fr {
	Translations$followUp$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Suivi'
	String get tab => 'Suivi';
}

// Path: followUp.history
class Translations$followUp$history$fr {
	Translations$followUp$history$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Les activités lancées en mode guidé apparaîtront ici.'
	String get empty => 'Les activités lancées en mode guidé apparaîtront ici.';

	/// fr: 'Activité indisponible'
	String get unavailable => 'Activité indisponible';

	/// fr: 'Étape {step}'
	String resume({required Object step}) => 'Étape ${step}';

	Map<String, String> get state => {
		'started': 'Commencée',
		'finished': 'Terminée',
	};
}

// Path: inventory.screens
class Translations$inventory$screens$fr {
	Translations$inventory$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Inventaire'
	String get inventory => 'Inventaire';
}

// Path: notifications.screens
class Translations$notifications$screens$fr {
	Translations$notifications$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Notifications'
	String get preferences => 'Notifications';

	/// fr: 'Mes notifications'
	String get inbox => 'Mes notifications';
}

// Path: pedagogy.screens
class Translations$pedagogy$screens$fr {
	Translations$pedagogy$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Pédagogie'
	String get tab => 'Pédagogie';
}

// Path: planning.screens
class Translations$planning$screens$fr {
	Translations$planning$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Planning'
	String get tab => 'Planning';

	/// fr: 'Créer un événement'
	String get create => 'Créer un événement';

	/// fr: 'Événement'
	String get event => 'Événement';

	/// fr: 'Modifier l'événement'
	String get edit => 'Modifier l\'événement';

	/// fr: 'Paramétrer le temps'
	String get newBlock => 'Paramétrer le temps';

	/// fr: 'Coordination'
	String get coordination => 'Coordination';
}

// Path: planning.picking
class Translations$planning$picking$fr {
	Translations$planning$picking$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Choisissez une activité'
	String get title => 'Choisissez une activité';

	/// fr: 'Ajouter au planning'
	String get add => 'Ajouter au planning';

	/// fr: 'Choisir cette activité'
	String get choose => 'Choisir cette activité';
}

// Path: planning.block
class Translations$planning$block$fr {
	Translations$planning$block$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Nouveau bloc'
	String get newTitle => 'Nouveau bloc';

	/// fr: 'Nouvelle activité'
	String get newActivityTitle => 'Nouvelle activité';

	/// fr: 'Activité'
	String get activityTitle => 'Activité';

	/// fr: 'Nouvelle préparation'
	String get newPreparationTitle => 'Nouvelle préparation';

	/// fr: 'Ajouter au planning'
	String get addTitle => 'Ajouter au planning';

	/// fr: 'Une activité'
	String get addActivity => 'Une activité';

	/// fr: 'À choisir dans le catalogue'
	String get addActivityHint => 'À choisir dans le catalogue';

	/// fr: 'Un temps'
	String get addNamed => 'Un temps';

	/// fr: 'Repas, goûter, transition… à nommer'
	String get addNamedHint => 'Repas, goûter, transition… à nommer';

	/// fr: 'Une préparation'
	String get addPreparation => 'Une préparation';

	/// fr: 'Acheter, rassembler, imprimer… le matériel des activités à venir'
	String get addPreparationHint => 'Acheter, rassembler, imprimer… le matériel des activités à venir';

	/// fr: 'Nom'
	String get label => 'Nom';

	/// fr: 'Repas, goûter, transition…'
	String get labelHint => 'Repas, goûter, transition…';

	/// fr: 'Courses, rassembler le matériel, imprimer…'
	String get preparationLabelHint => 'Courses, rassembler le matériel, imprimer…';

	/// fr: 'Changer d'activité'
	String get change => 'Changer d\'activité';

	/// fr: 'Voir l'activité'
	String get open => 'Voir l\'activité';

	/// fr: 'Date'
	String get date => 'Date';

	/// fr: 'Début'
	String get start => 'Début';

	/// fr: 'Durée'
	String get length => 'Durée';

	/// fr: 'Retirer'
	String get remove => 'Retirer';

	/// fr: 'Ajouté au planning'
	String get saved => 'Ajouté au planning';

	/// fr: 'Le bloc n'a pas pu être enregistré.'
	String get saveFailed => 'Le bloc n\'a pas pu être enregistré.';

	/// fr: 'Le bloc n'a pas pu être déplacé.'
	String get moveFailed => 'Le bloc n\'a pas pu être déplacé.';

	/// fr: 'Le bloc n'a pas pu être retiré.'
	String get removeFailed => 'Le bloc n\'a pas pu être retiré.';

	/// fr: 'Lancer le mode guidé'
	String get run => 'Lancer le mode guidé';

	/// fr: 'Reprendre à l'étape {step}'
	String resume({required Object step}) => 'Reprendre à l\'étape ${step}';

	/// fr: 'Relancer le mode guidé'
	String get runAgain => 'Relancer le mode guidé';

	/// fr: 'Activité terminée'
	String get finished => 'Activité terminée';
}

// Path: planning.preparation
class Translations$planning$preparation$fr {
	Translations$planning$preparation$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'À préparer'
	String get title => 'À préparer';

	/// fr: '{done} / {total}'
	String progress({required Object done, required Object total}) => '${done} / ${total}';

	/// fr: '{slot} · {name}'
	String blockHeading({required Object slot, required Object name}) => '${slot} · ${name}';

	/// fr: 'Rien à préparer pour l'instant : liez le matériel des activités à venir.'
	String get empty => 'Rien à préparer pour l\'instant : liez le matériel des activités à venir.';

	/// fr: 'Lier des activités'
	String get link => 'Lier des activités';

	/// fr: 'Commence avant cette préparation'
	String get late => 'Commence avant cette préparation';

	/// fr: 'Atelier · {name}'
	String workshop({required Object name}) => 'Atelier · ${name}';

	/// fr: 'L'élément n'a pas pu être enregistré.'
	String get toggleFailed => 'L\'élément n\'a pas pu être enregistré.';

	late final Translations$planning$preparation$upcoming$fr upcoming = Translations$planning$preparation$upcoming$fr.internal(_root);
}

// Path: planning.dates
class Translations$planning$dates$fr {
	Translations$planning$dates$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	List<String> get weekdays => [
		'Lundi',
		'Mardi',
		'Mercredi',
		'Jeudi',
		'Vendredi',
		'Samedi',
		'Dimanche',
	];
	List<String> get months => [
		'janvier',
		'février',
		'mars',
		'avril',
		'mai',
		'juin',
		'juillet',
		'août',
		'septembre',
		'octobre',
		'novembre',
		'décembre',
	];

	/// fr: '{day} {month}'
	String day({required Object day, required Object month}) => '${day} ${month}';

	/// fr: '{weekday} {day} {month}'
	String fullDay({required Object weekday, required Object day, required Object month}) => '${weekday} ${day} ${month}';

	/// fr: '{from}–{to} {month}'
	String dayRange({required Object from, required Object to, required Object month}) => '${from}–${to} ${month}';

	/// fr: '{from} – {to}'
	String range({required Object from, required Object to}) => '${from} – ${to}';

	/// fr: '{date} {year}'
	String withYear({required Object date, required Object year}) => '${date} ${year}';

	/// fr: '{hours}h'
	String hour({required Object hours}) => '${hours}h';

	/// fr: '{hours}h{minutes}'
	String time({required Object hours, required Object minutes}) => '${hours}h${minutes}';

	/// fr: '{from}–{to}'
	String times({required Object from, required Object to}) => '${from}–${to}';

	List<String> get weekdaysShort => [
		'lun.',
		'mar.',
		'mer.',
		'jeu.',
		'ven.',
		'sam.',
		'dim.',
	];

	/// fr: '{month} {year}'
	String monthYear({required Object month, required Object year}) => '${month} ${year}';

	/// fr: '{date}, {time}'
	String at({required Object date, required Object time}) => '${date}, ${time}';
}

// Path: resources.screens
class Translations$resources$screens$fr {
	Translations$resources$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Ressources'
	String get list => 'Ressources';

	/// fr: 'Ressource'
	String get resource => 'Ressource';
}

// Path: reviews.screens
class Translations$reviews$screens$fr {
	Translations$reviews$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Bilan pédagogique'
	String get review => 'Bilan pédagogique';

	/// fr: 'Rapport pédagogique'
	String get report => 'Rapport pédagogique';
}

// Path: sharing.screens
class Translations$sharing$screens$fr {
	Translations$sharing$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Contenu du dossier'
	String get dossier => 'Contenu du dossier';

	/// fr: 'Aperçu du dossier'
	String get preview => 'Aperçu du dossier';

	/// fr: 'Partager un lien'
	String get link => 'Partager un lien';
}

// Path: structures.screens
class Translations$structures$screens$fr {
	Translations$structures$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Paramètres'
	String get settings => 'Paramètres';

	/// fr: 'Structures'
	String get structures => 'Structures';

	/// fr: 'Autorisations'
	String get permissions => 'Autorisations';
}

// Path: tasks.screens
class Translations$tasks$screens$fr {
	Translations$tasks$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Préparation'
	String get preparation => 'Préparation';

	/// fr: 'Ma tâche'
	String get task => 'Ma tâche';
}

// Path: threads.screens
class Translations$threads$screens$fr {
	Translations$threads$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Fils conducteurs'
	String get list => 'Fils conducteurs';

	/// fr: 'Fil conducteur'
	String get thread => 'Fil conducteur';
}

// Path: ui.actions
class Translations$ui$actions$fr {
	Translations$ui$actions$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Enregistrer'
	String get save => 'Enregistrer';

	/// fr: 'Annuler'
	String get cancel => 'Annuler';

	/// fr: 'Retour'
	String get back => 'Retour';

	/// fr: 'Fermer'
	String get close => 'Fermer';

	/// fr: 'Réessayer'
	String get retry => 'Réessayer';

	/// fr: 'Appliquer'
	String get apply => 'Appliquer';

	/// fr: 'Réinitialiser'
	String get reset => 'Réinitialiser';

	/// fr: 'Valider'
	String get confirm => 'Valider';

	/// fr: 'Ajouter'
	String get add => 'Ajouter';

	/// fr: 'Remplacer'
	String get replace => 'Remplacer';

	late final Translations$ui$actions$results$fr results = Translations$ui$actions$results$fr.internal(_root);
}

// Path: ui.comingSoon
class Translations$ui$comingSoon$fr {
	Translations$ui$comingSoon$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Bientôt disponible'
	String get title => 'Bientôt disponible';

	/// fr: 'Cet écran n'est pas encore construit.'
	String get body => 'Cet écran n\'est pas encore construit.';

	/// fr: 'Maquette {id}'
	String wireframe({required Object id}) => 'Maquette ${id}';
}

// Path: ui.errors
class Translations$ui$errors$fr {
	Translations$ui$errors$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Une erreur est survenue.'
	String get generic => 'Une erreur est survenue.';
}

// Path: ui.range
class Translations$ui$range$fr {
	Translations$ui$range$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Tous'
	String get any => 'Tous';

	/// fr: '{min} et plus'
	String from({required Object min}) => '${min} et plus';

	/// fr: 'Jusqu'à {max}'
	String upTo({required Object max}) => 'Jusqu\'à ${max}';

	/// fr: 'De {min} à {max}'
	String between({required Object min, required Object max}) => 'De ${min} à ${max}';

	/// fr: '{min}'
	String exactly({required Object min}) => '${min}';
}

// Path: user.login
class Translations$user$login$fr {
	Translations$user$login$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Se connecter'
	String get title => 'Se connecter';

	/// fr: 'E-mail'
	String get email => 'E-mail';

	/// fr: 'Saisissez votre e-mail.'
	String get emailMissing => 'Saisissez votre e-mail.';

	/// fr: 'ou'
	String get or => 'ou';

	/// fr: 'Code de connexion'
	String get code => 'Code de connexion';

	/// fr: 'Recevoir un code par e-mail'
	String get sendCode => 'Recevoir un code par e-mail';

	/// fr: 'Un code de connexion a été envoyé à {email}. Il est valable 10 minutes.'
	String codeSentTo({required Object email}) => 'Un code de connexion a été envoyé à ${email}. Il est valable 10 minutes.';

	/// fr: 'Votre e-mail n'est pas encore vérifié. Saisissez le code pour le confirmer.'
	String get emailNotVerified => 'Votre e-mail n\'est pas encore vérifié. Saisissez le code pour le confirmer.';

	/// fr: 'Changer d'e-mail'
	String get changeEmail => 'Changer d\'e-mail';

	/// fr: 'Le code n'a pas pu être envoyé.'
	String get codeNotSent => 'Le code n\'a pas pu être envoyé.';

	/// fr: 'Code invalide ou expiré.'
	String get codeRejected => 'Code invalide ou expiré.';

	/// fr: 'Mot de passe'
	String get password => 'Mot de passe';

	/// fr: 'E-mail ou mot de passe incorrect.'
	String get passwordRejected => 'E-mail ou mot de passe incorrect.';

	/// fr: 'Mot de passe oublié ?'
	String get forgotPassword => 'Mot de passe oublié ?';

	/// fr: 'Si un compte existe pour cet e-mail, un lien pour choisir un nouveau mot de passe vient d'y être envoyé.'
	String get resetSent => 'Si un compte existe pour cet e-mail, un lien pour choisir un nouveau mot de passe vient d\'y être envoyé.';

	/// fr: 'Le lien n'a pas pu être envoyé.'
	String get resetNotSent => 'Le lien n\'a pas pu être envoyé.';

	/// fr: 'Pas encore de compte ? En créer un'
	String get toSignUp => 'Pas encore de compte ? En créer un';
}

// Path: user.signUp
class Translations$user$signUp$fr {
	Translations$user$signUp$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Créer un compte'
	String get title => 'Créer un compte';

	/// fr: 'Nom'
	String get name => 'Nom';

	/// fr: 'Mot de passe'
	String get password => 'Mot de passe';

	/// fr: 'Confirmer le mot de passe'
	String get passwordConfirm => 'Confirmer le mot de passe';

	/// fr: 'Au moins 8 caractères.'
	String get passwordTooShort => 'Au moins 8 caractères.';

	/// fr: 'Les mots de passe ne correspondent pas.'
	String get passwordsDiffer => 'Les mots de passe ne correspondent pas.';

	/// fr: 'Créer mon compte'
	String get submit => 'Créer mon compte';

	/// fr: 'Le compte n'a pas pu être créé. Vérifiez l'e-mail.'
	String get accountNotCreated => 'Le compte n\'a pas pu être créé. Vérifiez l\'e-mail.';

	/// fr: 'J'ai déjà un compte'
	String get toLogin => 'J\'ai déjà un compte';
}

// Path: user.onboarding
class Translations$user$onboarding$fr {
	Translations$user$onboarding$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Bienvenue !'
	String get title => 'Bienvenue !';

	/// fr: 'Choisissez les filtres par défaut du catalogue. Vous pourrez les changer à tout moment dans vos préférences.'
	String get intro => 'Choisissez les filtres par défaut du catalogue. Vous pourrez les changer à tout moment dans vos préférences.';

	/// fr: 'Plus tard'
	String get later => 'Plus tard';
}

// Path: user.filterDefaults
class Translations$user$filterDefaults$fr {
	Translations$user$filterDefaults$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Filtres par défaut'
	String get title => 'Filtres par défaut';

	/// fr: 'Ce que le catalogue filtre en premier.'
	String get help => 'Ce que le catalogue filtre en premier.';

	/// fr: 'Âge (ans)'
	String get age => 'Âge (ans)';

	/// fr: 'Nombre d'enfants'
	String get participants => 'Nombre d\'enfants';

	/// fr: 'Lieux'
	String get locations => 'Lieux';
}

// Path: user.menu
class Translations$user$menu$fr {
	Translations$user$menu$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mon espace'
	String get title => 'Mon espace';

	/// fr: 'Mes contenus'
	String get contents => 'Mes contenus';

	/// fr: 'Mes préférences'
	String get preferences => 'Mes préférences';

	/// fr: 'Mon compte'
	String get account => 'Mon compte';

	/// fr: 'Paramètres'
	String get settings => 'Paramètres';

	/// fr: 'Notifications'
	String get notifications => 'Notifications';

	/// fr: 'Ouvrir mon espace'
	String get open => 'Ouvrir mon espace';
}

// Path: user.preferences
class Translations$user$preferences$fr {
	Translations$user$preferences$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mes préférences'
	String get title => 'Mes préférences';

	/// fr: 'Langue'
	String get language => 'Langue';

	/// fr: 'Thème'
	String get theme => 'Thème';

	/// fr: 'Préférences enregistrées'
	String get saved => 'Préférences enregistrées';

	Map<String, String> get languages => {
		'device': 'Langue de l\'appareil',
		'fr': 'Français',
		'en': 'English',
	};
	Map<String, String> get themes => {
		'auto': 'Automatique',
		'light': 'Clair',
		'dark': 'Sombre',
	};
}

// Path: user.account
class Translations$user$account$fr {
	Translations$user$account$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mon compte'
	String get title => 'Mon compte';

	/// fr: 'Nom'
	String get name => 'Nom';

	/// fr: 'Adresse e-mail'
	String get email => 'Adresse e-mail';

	/// fr: 'Se déconnecter'
	String get logout => 'Se déconnecter';

	/// fr: 'Voulez-vous vraiment vous déconnecter ?'
	String get logoutConfirm => 'Voulez-vous vraiment vous déconnecter ?';
}

// Path: user.contents
class Translations$user$contents$fr {
	Translations$user$contents$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mes contenus'
	String get title => 'Mes contenus';
}

// Path: validations.screens
class Translations$validations$screens$fr {
	Translations$validations$screens$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Valider l'événement'
	String get event => 'Valider l\'événement';

	/// fr: 'Demander un ajustement'
	String get adjust => 'Demander un ajustement';
}

// Path: activities.filters.age
class Translations$activities$filters$age$fr {
	Translations$activities$filters$age$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '{min} ans et +'
	String from({required Object min}) => '${min} ans et +';

	/// fr: 'Jusqu'à {max} ans'
	String upTo({required Object max}) => 'Jusqu\'à ${max} ans';

	/// fr: '{min}–{max} ans'
	String between({required Object min, required Object max}) => '${min}–${max} ans';

	/// fr: '{min} ans'
	String exactly({required Object min}) => '${min} ans';
}

// Path: activities.filters.participants
class Translations$activities$filters$participants$fr {
	Translations$activities$filters$participants$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '{min} enfants et +'
	String from({required Object min}) => '${min} enfants et +';

	/// fr: 'Jusqu'à {max} enfants'
	String upTo({required Object max}) => 'Jusqu\'à ${max} enfants';

	/// fr: '{min}–{max} enfants'
	String between({required Object min, required Object max}) => '${min}–${max} enfants';

	/// fr: '{min} enfants'
	String exactly({required Object min}) => '${min} enfants';
}

// Path: activities.filters.profile
class Translations$activities$filters$profile$fr {
	Translations$activities$filters$profile$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Appliquer mon profil'
	String get title => 'Appliquer mon profil';

	/// fr: 'L'âge, le nombre d'enfants et les lieux de vos préférences.'
	String get help => 'L\'âge, le nombre d\'enfants et les lieux de vos préférences.';

	/// fr: 'Vos préférences n'ont pas encore de filtres par défaut.'
	String get empty => 'Vos préférences n\'ont pas encore de filtres par défaut.';
}

// Path: planning.preparation.upcoming
class Translations$planning$preparation$upcoming$fr {
	Translations$planning$preparation$upcoming$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Activités à venir'
	String get title => 'Activités à venir';

	/// fr: 'Les {days} jours après le {date}'
	String window({required Object days, required Object date}) => 'Les ${days} jours après le ${date}';

	/// fr: 'Aucune activité prévue dans les {days} jours après cette préparation.'
	String none({required Object days}) => 'Aucune activité prévue dans les ${days} jours après cette préparation.';

	/// fr: '{selected} / {total} à préparer'
	String selected({required Object selected, required Object total}) => '${selected} / ${total} à préparer';

	/// fr: '(one) {{n} déjà prévu ailleurs} (other) {{n} déjà prévus ailleurs}'
	String elsewhere({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} déjà prévu ailleurs',
		other: '${n} déjà prévus ailleurs',
	);

	/// fr: 'Aussi dans : {names}'
	String alsoIn({required Object names}) => 'Aussi dans : ${names}';

	/// fr: 'Pas de matériel'
	String get noMaterial => 'Pas de matériel';

	/// fr: 'Voir le matériel'
	String get showLines => 'Voir le matériel';

	/// fr: 'Masquer le matériel'
	String get hideLines => 'Masquer le matériel';

	/// fr: 'Enregistrer'
	String get save => 'Enregistrer';

	/// fr: 'La préparation n'a pas pu être enregistrée.'
	String get saveFailed => 'La préparation n\'a pas pu être enregistrée.';
}

// Path: ui.actions.results
class Translations$ui$actions$results$fr {
	Translations$ui$actions$results$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Enregistré'
	String get saved => 'Enregistré';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'activities.minutes' => ({required Object minutes}) => '${minutes} min',
			'activities.draft' => 'Brouillon',
			'activities.catalogue.title' => 'Catalogue',
			'activities.catalogue.searchHint' => 'Un jeu, une idée, un objectif…',
			'activities.catalogue.empty' => 'Aucune activité ne correspond à votre recherche. Essayez d\'élargir vos filtres.',
			'activities.catalogue.favoritesEmpty' => 'Aucune activité enregistrée pour l\'instant. Touchez le cœur d\'une activité pour la retrouver ici.',
			'activities.catalogue.segments.all' => 'Toutes',
			'activities.catalogue.segments.favorites' => 'Favoris',
			'activities.catalogue.segments.mine' => 'Mes créations',
			'activities.catalogue.segments.shared' => 'Partagés avec moi',
			'activities.filters.title' => 'Filtres',
			'activities.filters.open' => 'Filtrer les activités',
			'activities.filters.locations' => ({required Object count}) => '${count} lieux',
			'activities.filters.age.from' => ({required Object min}) => '${min} ans et +',
			'activities.filters.age.upTo' => ({required Object max}) => 'Jusqu\'à ${max} ans',
			'activities.filters.age.between' => ({required Object min, required Object max}) => '${min}–${max} ans',
			'activities.filters.age.exactly' => ({required Object min}) => '${min} ans',
			'activities.filters.participants.from' => ({required Object min}) => '${min} enfants et +',
			'activities.filters.participants.upTo' => ({required Object max}) => 'Jusqu\'à ${max} enfants',
			'activities.filters.participants.between' => ({required Object min, required Object max}) => '${min}–${max} enfants',
			'activities.filters.participants.exactly' => ({required Object min}) => '${min} enfants',
			'activities.filters.profile.title' => 'Appliquer mon profil',
			'activities.filters.profile.help' => 'L\'âge, le nombre d\'enfants et les lieux de vos préférences.',
			'activities.filters.profile.empty' => 'Vos préférences n\'ont pas encore de filtres par défaut.',
			'activities.filters.quick.age' => 'Âge',
			'activities.filters.quick.participants' => 'Enfants',
			'activities.filters.quick.location' => 'Lieu',
			'activities.fields.format' => 'Format',
			'activities.fields.practices' => 'Pratique (atelier)',
			'activities.fields.imaginaryRule' => 'Règle d\'imaginaire',
			'activities.fields.age' => 'Âge',
			'activities.fields.participants' => 'Effectif recommandé',
			'activities.fields.childrenPace' => 'Rythme des enfants',
			'activities.fields.hostEffort' => 'Mobilisation de l\'animateur',
			'activities.fields.hosts' => 'Nombre d\'animateurs requis',
			'activities.fields.crossSupervision' => 'Surveillance transversale des ateliers',
			'activities.fields.place' => 'Lieu',
			'activities.fields.indoor' => 'Intérieur',
			'activities.fields.outdoor' => 'Extérieur',
			'activities.fields.locations' => 'Localisation détaillée',
			'activities.fields.seasons' => 'Saisons',
			'activities.fields.safetyInstructions' => 'Consignes de sécurité',
			'activities.fields.preparationTime' => 'Temps de préparation',
			'activities.fields.playTime' => 'Temps de jeu',
			'activities.fields.totalTime' => 'Durée totale',
			'activities.fields.themes' => 'Thème',
			'activities.fields.universes' => 'Imaginaire',
			'activities.fields.goals' => 'Tags pédagogiques',
			'activities.fields.idealFor' => 'Idéal pour…',
			'activities.fields.yes' => 'Oui',
			'activities.format.smallGame' => 'Petit jeu',
			'activities.format.bigGame' => 'Grand jeu',
			'activities.format.workshop' => 'Atelier',
			'activities.practice.manualCreation' => 'Création manuelle',
			'activities.practice.expression' => 'Expression',
			'activities.practice.cooking' => 'Cuisine',
			'activities.practice.observation' => 'Observation',
			'activities.practice.music' => 'Musique',
			'activities.practice.experimentation' => 'Expérimentation',
			'activities.imaginaryRule.none' => 'Aucun imaginaire nécessaire',
			'activities.imaginaryRule.adaptable' => 'Habillage adaptable',
			'activities.imaginaryRule.required' => 'Imaginaire imposé',
			'activities.childrenPace.calm' => 'Calme',
			'activities.childrenPace.dynamic' => 'Dynamique',
			'activities.hostEffort.low' => 'Faible',
			'activities.hostEffort.medium' => 'Moyenne',
			'activities.hostEffort.high' => 'Importante',
			'activities.season.autumn' => 'Automne',
			'activities.season.winter' => 'Hiver',
			'activities.season.spring' => 'Printemps',
			'activities.season.summer' => 'Été',
			'activities.stepKind.prepare' => 'Préparer le jeu',
			'activities.stepKind.custom' => 'Étape libre',
			'activities.stepKind.conclusion' => 'Conclusion',
			'activities.sheet.participants' => ({required Object count}) => '${count} joueurs',
			'activities.sheet.participantsRange' => ({required Object min, required Object max}) => '${min}–${max} joueurs',
			'activities.sheet.hosts' => ({required Object count}) => '${count} animateur(s)',
			'activities.sheet.preparation' => 'Préparation et matériel',
			'activities.sheet.preparationHint' => 'Matériel, installation et ressources',
			'activities.sheet.details' => 'Caractéristiques',
			'activities.sheet.more' => 'Voir plus',
			'activities.sheet.less' => 'Voir moins',
			'activities.sheet.steps' => 'Déroulé',
			'activities.sheet.supplies' => 'Matériel et ressources',
			'activities.sheet.workshops' => 'Ateliers',
			'activities.sheet.adults' => ({required Object count}) => '${count} adulte(s)',
			'activities.sheet.workshopIndex' => ({required Object current, required Object total}) => 'Atelier ${current} / ${total}',
			'activities.sheet.workshopMaterials' => 'Matériel de l\'atelier',
			'activities.sheet.quantity' => 'Quantité',
			'activities.sheet.openResource' => 'Ouvrir la ressource',
			'activities.actions.share' => 'Partager',
			'activities.actions.edit' => 'Modifier',
			'activities.actions.saved' => 'Enregistrée',
			'activities.actions.guided' => 'Mode guidé',
			'activities.actions.quickMode' => 'Mode rapide',
			'activities.favorites.added' => 'Activité enregistrée',
			'activities.favorites.removed' => 'Activité retirée des favoris',
			'activities.favorites.undo' => 'Annuler',
			'activities.run.step' => ({required Object current, required Object total}) => 'Étape ${current} / ${total}',
			'activities.run.previous' => 'Précédent',
			'activities.run.next' => 'Suivant',
			'activities.run.finish' => 'Terminer',
			'activities.run.empty' => 'Cette activité n\'a pas encore d\'étape.',
			'activities.run.instructions' => 'Consignes',
			'activities.run.tips' => 'Conseils',
			'activities.run.advice' => 'Pour cette activité',
			'activities.run.actions' => 'Actions',
			'activities.run.supplies' => 'Matériel de l\'étape',
			'activities.run.historyRefused' => 'Ce passage n\'a pas pu être enregistré dans l\'historique.',
			'activities.feedback.bravo' => 'Bravo !',
			'activities.feedback.finished' => ({required Object name}) => 'Vous avez terminé « ${name} ».',
			'activities.feedback.like' => 'J\'aime cette activité',
			'activities.feedback.comment' => 'Un commentaire ?',
			'activities.feedback.commentPlaceholder' => 'Ce qui a plu, ce qui a coincé…',
			'activities.feedback.leave' => 'Quitter',
			'activities.feedback.saveRefused' => 'Votre avis n\'a pas pu être enregistré.',
			'activities.preparation.title' => 'Préparation',
			'activities.preparation.tabs.materials' => 'Matériel',
			'activities.preparation.tabs.setup' => 'Installation',
			'activities.preparation.tabs.advice' => 'Conseils',
			'activities.preparation.workshop' => ({required Object name}) => 'Atelier · ${name}',
			'activities.preparation.resources' => 'Ressources',
			'activities.preparation.setupTotal' => ({required Object minutes}) => 'Installation · ${minutes} min',
			'activities.preparation.safety' => 'Sécurité',
			'activities.preparation.tips' => 'Conseils',
			'activities.preparation.noMaterials' => 'Cette activité ne demande pas de matériel.',
			'activities.preparation.noSetup' => 'Rien à installer avant le jeu.',
			'activities.preparation.noAdvice' => 'Pas de conseil particulier pour cette activité.',
			'activities.preparation.hint' => 'Pour acheter ou rassembler ce matériel, ajoutez une préparation au Planning et liez-y cette activité.',
			'activities.preparation.back' => 'Retour à la fiche',
			'activities.screens.quick' => 'Mode rapide',
			'activityEditor.screens.create' => 'Créer une activité',
			'activityEditor.screens.edit' => 'Modifier l\'activité',
			'app.dock.catalogue' => 'Catalogue',
			'app.dock.planning' => 'Planning',
			'app.dock.create' => 'Créer',
			'app.dock.followUp' => 'Suivi',
			'app.dock.pedagogy' => 'Pédagogie',
			'create.screens.tab' => 'Créer',
			'followUp.screens.tab' => 'Suivi',
			'followUp.segments.toDo' => 'À faire',
			'followUp.segments.reviews' => 'Bilans',
			'followUp.segments.history' => 'Historique',
			'followUp.history.empty' => 'Les activités lancées en mode guidé apparaîtront ici.',
			'followUp.history.unavailable' => 'Activité indisponible',
			'followUp.history.resume' => ({required Object step}) => 'Étape ${step}',
			'followUp.history.state.started' => 'Commencée',
			'followUp.history.state.finished' => 'Terminée',
			'inventory.screens.inventory' => 'Inventaire',
			'notifications.screens.preferences' => 'Notifications',
			'notifications.screens.inbox' => 'Mes notifications',
			'pedagogy.screens.tab' => 'Pédagogie',
			'planning.screens.tab' => 'Planning',
			'planning.screens.create' => 'Créer un événement',
			'planning.screens.event' => 'Événement',
			'planning.screens.edit' => 'Modifier l\'événement',
			'planning.screens.newBlock' => 'Paramétrer le temps',
			'planning.screens.coordination' => 'Coordination',
			'planning.modes.schedule' => 'Planning',
			'planning.modes.day' => 'Jour',
			'planning.modes.days' => 'Plusieurs jours',
			'planning.modes.week' => 'Semaine',
			'planning.modes.month' => 'Mois',
			'planning.dayCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} jour', other: '${n} jours', ), 
			'planning.view' => 'Affichage',
			'planning.fewerDays' => 'Moins de jours',
			'planning.moreDays' => 'Plus de jours',
			'planning.pickDate' => 'Choisir une date',
			'planning.add' => 'Ajouter',
			'planning.emptyMonth' => 'Rien de prévu.',
			'planning.more' => ({required Object n}) => '+${n}',
			'planning.picking.title' => 'Choisissez une activité',
			'planning.picking.add' => 'Ajouter au planning',
			'planning.picking.choose' => 'Choisir cette activité',
			'planning.block.newTitle' => 'Nouveau bloc',
			'planning.block.newActivityTitle' => 'Nouvelle activité',
			'planning.block.activityTitle' => 'Activité',
			'planning.block.newPreparationTitle' => 'Nouvelle préparation',
			'planning.block.addTitle' => 'Ajouter au planning',
			'planning.block.addActivity' => 'Une activité',
			'planning.block.addActivityHint' => 'À choisir dans le catalogue',
			'planning.block.addNamed' => 'Un temps',
			'planning.block.addNamedHint' => 'Repas, goûter, transition… à nommer',
			'planning.block.addPreparation' => 'Une préparation',
			'planning.block.addPreparationHint' => 'Acheter, rassembler, imprimer… le matériel des activités à venir',
			'planning.block.label' => 'Nom',
			'planning.block.labelHint' => 'Repas, goûter, transition…',
			'planning.block.preparationLabelHint' => 'Courses, rassembler le matériel, imprimer…',
			'planning.block.change' => 'Changer d\'activité',
			'planning.block.open' => 'Voir l\'activité',
			'planning.block.date' => 'Date',
			'planning.block.start' => 'Début',
			'planning.block.length' => 'Durée',
			'planning.block.remove' => 'Retirer',
			'planning.block.saved' => 'Ajouté au planning',
			'planning.block.saveFailed' => 'Le bloc n\'a pas pu être enregistré.',
			'planning.block.moveFailed' => 'Le bloc n\'a pas pu être déplacé.',
			'planning.block.removeFailed' => 'Le bloc n\'a pas pu être retiré.',
			'planning.block.run' => 'Lancer le mode guidé',
			'planning.block.resume' => ({required Object step}) => 'Reprendre à l\'étape ${step}',
			'planning.block.runAgain' => 'Relancer le mode guidé',
			'planning.block.finished' => 'Activité terminée',
			'planning.preparation.title' => 'À préparer',
			'planning.preparation.progress' => ({required Object done, required Object total}) => '${done} / ${total}',
			'planning.preparation.blockHeading' => ({required Object slot, required Object name}) => '${slot} · ${name}',
			'planning.preparation.empty' => 'Rien à préparer pour l\'instant : liez le matériel des activités à venir.',
			'planning.preparation.link' => 'Lier des activités',
			'planning.preparation.late' => 'Commence avant cette préparation',
			'planning.preparation.workshop' => ({required Object name}) => 'Atelier · ${name}',
			'planning.preparation.toggleFailed' => 'L\'élément n\'a pas pu être enregistré.',
			'planning.preparation.upcoming.title' => 'Activités à venir',
			'planning.preparation.upcoming.window' => ({required Object days, required Object date}) => 'Les ${days} jours après le ${date}',
			'planning.preparation.upcoming.none' => ({required Object days}) => 'Aucune activité prévue dans les ${days} jours après cette préparation.',
			'planning.preparation.upcoming.selected' => ({required Object selected, required Object total}) => '${selected} / ${total} à préparer',
			'planning.preparation.upcoming.elsewhere' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} déjà prévu ailleurs', other: '${n} déjà prévus ailleurs', ), 
			'planning.preparation.upcoming.alsoIn' => ({required Object names}) => 'Aussi dans : ${names}',
			'planning.preparation.upcoming.noMaterial' => 'Pas de matériel',
			'planning.preparation.upcoming.showLines' => 'Voir le matériel',
			'planning.preparation.upcoming.hideLines' => 'Masquer le matériel',
			'planning.preparation.upcoming.save' => 'Enregistrer',
			'planning.preparation.upcoming.saveFailed' => 'La préparation n\'a pas pu être enregistrée.',
			'planning.status.draft' => 'Brouillon',
			'planning.status.preparing' => 'Préparation en cours',
			'planning.status.ready' => 'Prêt',
			'planning.dates.weekdays.0' => 'Lundi',
			'planning.dates.weekdays.1' => 'Mardi',
			'planning.dates.weekdays.2' => 'Mercredi',
			'planning.dates.weekdays.3' => 'Jeudi',
			'planning.dates.weekdays.4' => 'Vendredi',
			'planning.dates.weekdays.5' => 'Samedi',
			'planning.dates.weekdays.6' => 'Dimanche',
			'planning.dates.months.0' => 'janvier',
			'planning.dates.months.1' => 'février',
			'planning.dates.months.2' => 'mars',
			'planning.dates.months.3' => 'avril',
			'planning.dates.months.4' => 'mai',
			'planning.dates.months.5' => 'juin',
			'planning.dates.months.6' => 'juillet',
			'planning.dates.months.7' => 'août',
			'planning.dates.months.8' => 'septembre',
			'planning.dates.months.9' => 'octobre',
			'planning.dates.months.10' => 'novembre',
			'planning.dates.months.11' => 'décembre',
			'planning.dates.day' => ({required Object day, required Object month}) => '${day} ${month}',
			'planning.dates.fullDay' => ({required Object weekday, required Object day, required Object month}) => '${weekday} ${day} ${month}',
			'planning.dates.dayRange' => ({required Object from, required Object to, required Object month}) => '${from}–${to} ${month}',
			'planning.dates.range' => ({required Object from, required Object to}) => '${from} – ${to}',
			'planning.dates.withYear' => ({required Object date, required Object year}) => '${date} ${year}',
			'planning.dates.hour' => ({required Object hours}) => '${hours}h',
			'planning.dates.time' => ({required Object hours, required Object minutes}) => '${hours}h${minutes}',
			'planning.dates.times' => ({required Object from, required Object to}) => '${from}–${to}',
			'planning.dates.weekdaysShort.0' => 'lun.',
			'planning.dates.weekdaysShort.1' => 'mar.',
			'planning.dates.weekdaysShort.2' => 'mer.',
			'planning.dates.weekdaysShort.3' => 'jeu.',
			'planning.dates.weekdaysShort.4' => 'ven.',
			'planning.dates.weekdaysShort.5' => 'sam.',
			'planning.dates.weekdaysShort.6' => 'dim.',
			'planning.dates.monthYear' => ({required Object month, required Object year}) => '${month} ${year}',
			'planning.dates.at' => ({required Object date, required Object time}) => '${date}, ${time}',
			'resources.screens.list' => 'Ressources',
			'resources.screens.resource' => 'Ressource',
			'reviews.screens.review' => 'Bilan pédagogique',
			'reviews.screens.report' => 'Rapport pédagogique',
			'sharing.screens.dossier' => 'Contenu du dossier',
			'sharing.screens.preview' => 'Aperçu du dossier',
			'sharing.screens.link' => 'Partager un lien',
			'structures.screens.settings' => 'Paramètres',
			'structures.screens.structures' => 'Structures',
			'structures.screens.permissions' => 'Autorisations',
			'tasks.screens.preparation' => 'Préparation',
			'tasks.screens.task' => 'Ma tâche',
			'threads.screens.list' => 'Fils conducteurs',
			'threads.screens.thread' => 'Fil conducteur',
			'ui.actions.save' => 'Enregistrer',
			'ui.actions.cancel' => 'Annuler',
			'ui.actions.back' => 'Retour',
			'ui.actions.close' => 'Fermer',
			'ui.actions.retry' => 'Réessayer',
			'ui.actions.apply' => 'Appliquer',
			'ui.actions.reset' => 'Réinitialiser',
			'ui.actions.confirm' => 'Valider',
			'ui.actions.add' => 'Ajouter',
			'ui.actions.replace' => 'Remplacer',
			'ui.actions.results.saved' => 'Enregistré',
			'ui.comingSoon.title' => 'Bientôt disponible',
			'ui.comingSoon.body' => 'Cet écran n\'est pas encore construit.',
			'ui.comingSoon.wireframe' => ({required Object id}) => 'Maquette ${id}',
			'ui.errors.generic' => 'Une erreur est survenue.',
			'ui.search' => 'Rechercher',
			'ui.range.any' => 'Tous',
			'ui.range.from' => ({required Object min}) => '${min} et plus',
			'ui.range.upTo' => ({required Object max}) => 'Jusqu\'à ${max}',
			'ui.range.between' => ({required Object min, required Object max}) => 'De ${min} à ${max}',
			'ui.range.exactly' => ({required Object min}) => '${min}',
			'user.login.title' => 'Se connecter',
			'user.login.email' => 'E-mail',
			'user.login.emailMissing' => 'Saisissez votre e-mail.',
			'user.login.or' => 'ou',
			'user.login.code' => 'Code de connexion',
			'user.login.sendCode' => 'Recevoir un code par e-mail',
			'user.login.codeSentTo' => ({required Object email}) => 'Un code de connexion a été envoyé à ${email}. Il est valable 10 minutes.',
			'user.login.emailNotVerified' => 'Votre e-mail n\'est pas encore vérifié. Saisissez le code pour le confirmer.',
			'user.login.changeEmail' => 'Changer d\'e-mail',
			'user.login.codeNotSent' => 'Le code n\'a pas pu être envoyé.',
			'user.login.codeRejected' => 'Code invalide ou expiré.',
			'user.login.password' => 'Mot de passe',
			'user.login.passwordRejected' => 'E-mail ou mot de passe incorrect.',
			'user.login.forgotPassword' => 'Mot de passe oublié ?',
			'user.login.resetSent' => 'Si un compte existe pour cet e-mail, un lien pour choisir un nouveau mot de passe vient d\'y être envoyé.',
			'user.login.resetNotSent' => 'Le lien n\'a pas pu être envoyé.',
			'user.login.toSignUp' => 'Pas encore de compte ? En créer un',
			'user.signUp.title' => 'Créer un compte',
			'user.signUp.name' => 'Nom',
			'user.signUp.password' => 'Mot de passe',
			'user.signUp.passwordConfirm' => 'Confirmer le mot de passe',
			'user.signUp.passwordTooShort' => 'Au moins 8 caractères.',
			'user.signUp.passwordsDiffer' => 'Les mots de passe ne correspondent pas.',
			'user.signUp.submit' => 'Créer mon compte',
			'user.signUp.accountNotCreated' => 'Le compte n\'a pas pu être créé. Vérifiez l\'e-mail.',
			'user.signUp.toLogin' => 'J\'ai déjà un compte',
			'user.onboarding.title' => 'Bienvenue !',
			'user.onboarding.intro' => 'Choisissez les filtres par défaut du catalogue. Vous pourrez les changer à tout moment dans vos préférences.',
			'user.onboarding.later' => 'Plus tard',
			'user.filterDefaults.title' => 'Filtres par défaut',
			'user.filterDefaults.help' => 'Ce que le catalogue filtre en premier.',
			'user.filterDefaults.age' => 'Âge (ans)',
			'user.filterDefaults.participants' => 'Nombre d\'enfants',
			'user.filterDefaults.locations' => 'Lieux',
			'user.location.park' => 'Parc de jeux',
			'user.location.house' => 'Maison',
			'user.location.balcony' => 'Balcon',
			'user.location.car' => 'Voiture',
			'user.location.city' => 'Ville',
			'user.location.campaign' => 'Campagne',
			'user.location.forest' => 'Forêt',
			'user.location.mountain' => 'Montagne',
			'user.location.pool' => 'Piscine',
			'user.location.lake' => 'Lac',
			'user.location.river' => 'Rivière',
			'user.location.bath' => 'Bain',
			'user.location.meal' => 'Repas',
			'user.menu.title' => 'Mon espace',
			'user.menu.contents' => 'Mes contenus',
			'user.menu.preferences' => 'Mes préférences',
			'user.menu.account' => 'Mon compte',
			'user.menu.settings' => 'Paramètres',
			'user.menu.notifications' => 'Notifications',
			'user.menu.open' => 'Ouvrir mon espace',
			'user.preferences.title' => 'Mes préférences',
			'user.preferences.language' => 'Langue',
			'user.preferences.theme' => 'Thème',
			'user.preferences.saved' => 'Préférences enregistrées',
			'user.preferences.languages.device' => 'Langue de l\'appareil',
			'user.preferences.languages.fr' => 'Français',
			'user.preferences.languages.en' => 'English',
			'user.preferences.themes.auto' => 'Automatique',
			'user.preferences.themes.light' => 'Clair',
			'user.preferences.themes.dark' => 'Sombre',
			'user.account.title' => 'Mon compte',
			'user.account.name' => 'Nom',
			'user.account.email' => 'Adresse e-mail',
			'user.account.logout' => 'Se déconnecter',
			'user.account.logoutConfirm' => 'Voulez-vous vraiment vous déconnecter ?',
			'user.contents.title' => 'Mes contenus',
			'validations.screens.event' => 'Valider l\'événement',
			'validations.screens.adjust' => 'Demander un ajustement',
			_ => null,
		};
	}
}
