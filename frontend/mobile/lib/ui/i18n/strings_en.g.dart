///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$activities$en activities = _Translations$activities$en._(_root);
	@override late final _Translations$activityEditor$en activityEditor = _Translations$activityEditor$en._(_root);
	@override late final _Translations$app$en app = _Translations$app$en._(_root);
	@override late final _Translations$create$en create = _Translations$create$en._(_root);
	@override late final _Translations$followUp$en followUp = _Translations$followUp$en._(_root);
	@override late final _Translations$inventory$en inventory = _Translations$inventory$en._(_root);
	@override late final _Translations$notifications$en notifications = _Translations$notifications$en._(_root);
	@override late final _Translations$pedagogy$en pedagogy = _Translations$pedagogy$en._(_root);
	@override late final _Translations$planning$en planning = _Translations$planning$en._(_root);
	@override late final _Translations$resources$en resources = _Translations$resources$en._(_root);
	@override late final _Translations$reviews$en reviews = _Translations$reviews$en._(_root);
	@override late final _Translations$sharing$en sharing = _Translations$sharing$en._(_root);
	@override late final _Translations$structures$en structures = _Translations$structures$en._(_root);
	@override late final _Translations$tasks$en tasks = _Translations$tasks$en._(_root);
	@override late final _Translations$threads$en threads = _Translations$threads$en._(_root);
	@override late final _Translations$ui$en ui = _Translations$ui$en._(_root);
	@override late final _Translations$user$en user = _Translations$user$en._(_root);
	@override late final _Translations$validations$en validations = _Translations$validations$en._(_root);
}

// Path: activities
class _Translations$activities$en extends Translations$activities$fr {
	_Translations$activities$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String minutes({required Object minutes}) => '${minutes} min';
	@override String get draft => 'Draft';
	@override late final _Translations$activities$catalogue$en catalogue = _Translations$activities$catalogue$en._(_root);
	@override late final _Translations$activities$filters$en filters = _Translations$activities$filters$en._(_root);
	@override late final _Translations$activities$fields$en fields = _Translations$activities$fields$en._(_root);
	@override Map<String, String> get format => {
		'smallGame': 'Small game',
		'bigGame': 'Big game',
		'workshop': 'Workshop',
	};
	@override Map<String, String> get practice => {
		'manualCreation': 'Crafts',
		'expression': 'Expression',
		'cooking': 'Cooking',
		'observation': 'Observation',
		'music': 'Music',
		'experimentation': 'Experimentation',
	};
	@override Map<String, String> get imaginaryRule => {
		'none': 'No imaginary needed',
		'adaptable': 'Adaptable setting',
		'required': 'Imaginary required',
	};
	@override Map<String, String> get childrenPace => {
		'calm': 'Calm',
		'dynamic': 'Lively',
	};
	@override Map<String, String> get hostEffort => {
		'low': 'Low',
		'medium': 'Medium',
		'high': 'High',
	};
	@override Map<String, String> get season => {
		'autumn': 'Autumn',
		'winter': 'Winter',
		'spring': 'Spring',
		'summer': 'Summer',
	};
	@override Map<String, String> get stepKind => {
		'prepare': 'Set up the game',
		'custom': 'Free step',
		'conclusion': 'Conclusion',
	};
	@override late final _Translations$activities$sheet$en sheet = _Translations$activities$sheet$en._(_root);
	@override late final _Translations$activities$actions$en actions = _Translations$activities$actions$en._(_root);
	@override late final _Translations$activities$favorites$en favorites = _Translations$activities$favorites$en._(_root);
	@override late final _Translations$activities$run$en run = _Translations$activities$run$en._(_root);
	@override late final _Translations$activities$feedback$en feedback = _Translations$activities$feedback$en._(_root);
	@override late final _Translations$activities$preparation$en preparation = _Translations$activities$preparation$en._(_root);
	@override late final _Translations$activities$screens$en screens = _Translations$activities$screens$en._(_root);
}

// Path: activityEditor
class _Translations$activityEditor$en extends Translations$activityEditor$fr {
	_Translations$activityEditor$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$activityEditor$screens$en screens = _Translations$activityEditor$screens$en._(_root);
}

// Path: app
class _Translations$app$en extends Translations$app$fr {
	_Translations$app$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$app$dock$en dock = _Translations$app$dock$en._(_root);
}

// Path: create
class _Translations$create$en extends Translations$create$fr {
	_Translations$create$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$create$screens$en screens = _Translations$create$screens$en._(_root);
}

// Path: followUp
class _Translations$followUp$en extends Translations$followUp$fr {
	_Translations$followUp$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$followUp$screens$en screens = _Translations$followUp$screens$en._(_root);
	@override Map<String, String> get segments => {
		'toDo': 'To do',
		'reviews': 'Reviews',
		'history': 'History',
	};
	@override late final _Translations$followUp$history$en history = _Translations$followUp$history$en._(_root);
}

// Path: inventory
class _Translations$inventory$en extends Translations$inventory$fr {
	_Translations$inventory$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$inventory$screens$en screens = _Translations$inventory$screens$en._(_root);
}

// Path: notifications
class _Translations$notifications$en extends Translations$notifications$fr {
	_Translations$notifications$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$notifications$screens$en screens = _Translations$notifications$screens$en._(_root);
}

// Path: pedagogy
class _Translations$pedagogy$en extends Translations$pedagogy$fr {
	_Translations$pedagogy$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$pedagogy$screens$en screens = _Translations$pedagogy$screens$en._(_root);
}

// Path: planning
class _Translations$planning$en extends Translations$planning$fr {
	_Translations$planning$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$planning$screens$en screens = _Translations$planning$screens$en._(_root);
	@override Map<String, String> get modes => {
		'schedule': 'Schedule',
		'day': 'Day',
		'days': 'Several days',
		'week': 'Week',
		'month': 'Month',
	};
	@override String dayCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day',
		other: '${n} days',
	);
	@override String get view => 'View';
	@override String get fewerDays => 'Fewer days';
	@override String get moreDays => 'More days';
	@override String get pickDate => 'Pick a date';
	@override String get add => 'Add';
	@override String get emptyMonth => 'Nothing planned.';
	@override String more({required Object n}) => '+${n}';
	@override late final _Translations$planning$picking$en picking = _Translations$planning$picking$en._(_root);
	@override late final _Translations$planning$block$en block = _Translations$planning$block$en._(_root);
	@override late final _Translations$planning$preparation$en preparation = _Translations$planning$preparation$en._(_root);
	@override Map<String, String> get status => {
		'draft': 'Draft',
		'preparing': 'Being prepared',
		'ready': 'Ready',
	};
	@override late final _Translations$planning$dates$en dates = _Translations$planning$dates$en._(_root);
}

// Path: resources
class _Translations$resources$en extends Translations$resources$fr {
	_Translations$resources$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$resources$screens$en screens = _Translations$resources$screens$en._(_root);
}

// Path: reviews
class _Translations$reviews$en extends Translations$reviews$fr {
	_Translations$reviews$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$reviews$screens$en screens = _Translations$reviews$screens$en._(_root);
}

// Path: sharing
class _Translations$sharing$en extends Translations$sharing$fr {
	_Translations$sharing$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$sharing$screens$en screens = _Translations$sharing$screens$en._(_root);
}

// Path: structures
class _Translations$structures$en extends Translations$structures$fr {
	_Translations$structures$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$structures$screens$en screens = _Translations$structures$screens$en._(_root);
}

// Path: tasks
class _Translations$tasks$en extends Translations$tasks$fr {
	_Translations$tasks$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$tasks$screens$en screens = _Translations$tasks$screens$en._(_root);
}

// Path: threads
class _Translations$threads$en extends Translations$threads$fr {
	_Translations$threads$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$threads$screens$en screens = _Translations$threads$screens$en._(_root);
}

// Path: ui
class _Translations$ui$en extends Translations$ui$fr {
	_Translations$ui$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$ui$actions$en actions = _Translations$ui$actions$en._(_root);
	@override late final _Translations$ui$comingSoon$en comingSoon = _Translations$ui$comingSoon$en._(_root);
	@override late final _Translations$ui$errors$en errors = _Translations$ui$errors$en._(_root);
	@override String get search => 'Search';
	@override late final _Translations$ui$range$en range = _Translations$ui$range$en._(_root);
}

// Path: user
class _Translations$user$en extends Translations$user$fr {
	_Translations$user$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$user$login$en login = _Translations$user$login$en._(_root);
	@override late final _Translations$user$signUp$en signUp = _Translations$user$signUp$en._(_root);
	@override late final _Translations$user$onboarding$en onboarding = _Translations$user$onboarding$en._(_root);
	@override late final _Translations$user$filterDefaults$en filterDefaults = _Translations$user$filterDefaults$en._(_root);
	@override Map<String, String> get location => {
		'park': 'Playground',
		'house': 'House',
		'balcony': 'Balcony',
		'car': 'Car',
		'city': 'City',
		'campaign': 'Countryside',
		'forest': 'Forest',
		'mountain': 'Mountain',
		'pool': 'Swimming pool',
		'lake': 'Lake',
		'river': 'River',
		'bath': 'Bath',
		'meal': 'Meal',
	};
	@override late final _Translations$user$menu$en menu = _Translations$user$menu$en._(_root);
	@override late final _Translations$user$preferences$en preferences = _Translations$user$preferences$en._(_root);
	@override late final _Translations$user$account$en account = _Translations$user$account$en._(_root);
	@override late final _Translations$user$contents$en contents = _Translations$user$contents$en._(_root);
}

// Path: validations
class _Translations$validations$en extends Translations$validations$fr {
	_Translations$validations$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$validations$screens$en screens = _Translations$validations$screens$en._(_root);
}

// Path: activities.catalogue
class _Translations$activities$catalogue$en extends Translations$activities$catalogue$fr {
	_Translations$activities$catalogue$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Catalogue';
	@override String get searchHint => 'A game, an idea, a goal…';
	@override String get empty => 'No activity matches your search. Try widening your filters.';
	@override String get favoritesEmpty => 'No saved activity yet. Tap an activity\'s heart to find it here.';
	@override Map<String, String> get segments => {
		'all': 'All',
		'favorites': 'Favorites',
		'mine': 'My creations',
		'shared': 'Shared with me',
	};
}

// Path: activities.filters
class _Translations$activities$filters$en extends Translations$activities$filters$fr {
	_Translations$activities$filters$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Filters';
	@override String get open => 'Filter activities';
	@override String locations({required Object count}) => '${count} places';
	@override late final _Translations$activities$filters$age$en age = _Translations$activities$filters$age$en._(_root);
	@override late final _Translations$activities$filters$participants$en participants = _Translations$activities$filters$participants$en._(_root);
	@override late final _Translations$activities$filters$profile$en profile = _Translations$activities$filters$profile$en._(_root);
	@override Map<String, String> get quick => {
		'age': 'Age',
		'participants': 'Children',
		'location': 'Place',
	};
}

// Path: activities.fields
class _Translations$activities$fields$en extends Translations$activities$fields$fr {
	_Translations$activities$fields$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get format => 'Format';
	@override String get practices => 'Practice (workshop)';
	@override String get imaginaryRule => 'Imaginary rule';
	@override String get age => 'Age';
	@override String get participants => 'Recommended group size';
	@override String get childrenPace => 'Children\'s pace';
	@override String get hostEffort => 'Leader involvement';
	@override String get hosts => 'Leaders required';
	@override String get crossSupervision => 'Supervision across workshops';
	@override String get place => 'Place';
	@override String get indoor => 'Indoor';
	@override String get outdoor => 'Outdoor';
	@override String get locations => 'Detailed location';
	@override String get seasons => 'Seasons';
	@override String get safetyInstructions => 'Safety instructions';
	@override String get preparationTime => 'Preparation time';
	@override String get playTime => 'Play time';
	@override String get totalTime => 'Total time';
	@override String get themes => 'Theme';
	@override String get universes => 'Imaginary';
	@override String get goals => 'Pedagogical tags';
	@override String get idealFor => 'Ideal for…';
	@override String get yes => 'Yes';
}

// Path: activities.sheet
class _Translations$activities$sheet$en extends Translations$activities$sheet$fr {
	_Translations$activities$sheet$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String participants({required Object count}) => '${count} players';
	@override String participantsRange({required Object min, required Object max}) => '${min}–${max} players';
	@override String hosts({required Object count}) => '${count} leader(s)';
	@override String get preparation => 'Preparation and materials';
	@override String get preparationHint => 'Materials, set-up and resources';
	@override String get details => 'Details';
	@override String get more => 'Show more';
	@override String get less => 'Show less';
	@override String get steps => 'Steps';
	@override String get supplies => 'Materials and resources';
	@override String get workshops => 'Workshops';
	@override String adults({required Object count}) => '${count} adult(s)';
	@override String workshopIndex({required Object current, required Object total}) => 'Workshop ${current} / ${total}';
	@override String get workshopMaterials => 'Workshop materials';
	@override String get quantity => 'Quantity';
	@override String get openResource => 'Open the resource';
}

// Path: activities.actions
class _Translations$activities$actions$en extends Translations$activities$actions$fr {
	_Translations$activities$actions$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get share => 'Share';
	@override String get edit => 'Edit';
	@override String get saved => 'Saved';
	@override String get guided => 'Guided mode';
	@override String get quickMode => 'Quick mode';
}

// Path: activities.favorites
class _Translations$activities$favorites$en extends Translations$activities$favorites$fr {
	_Translations$activities$favorites$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get added => 'Activity saved';
	@override String get removed => 'Activity removed from favorites';
	@override String get undo => 'Undo';
}

// Path: activities.run
class _Translations$activities$run$en extends Translations$activities$run$fr {
	_Translations$activities$run$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String step({required Object current, required Object total}) => 'Step ${current} / ${total}';
	@override String get previous => 'Previous';
	@override String get next => 'Next';
	@override String get finish => 'Finish';
	@override String get empty => 'This activity has no step yet.';
	@override String get instructions => 'Instructions';
	@override String get tips => 'Tips';
	@override String get advice => 'For this activity';
	@override String get actions => 'Actions';
	@override String get supplies => 'Materials for this step';
	@override String get historyRefused => 'This run could not be saved to the history.';
}

// Path: activities.feedback
class _Translations$activities$feedback$en extends Translations$activities$feedback$fr {
	_Translations$activities$feedback$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get bravo => 'Well done!';
	@override String finished({required Object name}) => 'You finished “${name}”.';
	@override String get like => 'I like this activity';
	@override String get comment => 'Any comment?';
	@override String get commentPlaceholder => 'What worked, what didn\'t…';
	@override String get leave => 'Leave';
	@override String get saveRefused => 'Your feedback could not be saved.';
}

// Path: activities.preparation
class _Translations$activities$preparation$en extends Translations$activities$preparation$fr {
	_Translations$activities$preparation$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Preparation';
	@override Map<String, String> get tabs => {
		'materials': 'Materials',
		'setup': 'Set-up',
		'advice': 'Advice',
	};
	@override String workshop({required Object name}) => 'Workshop · ${name}';
	@override String get resources => 'Resources';
	@override String setupTotal({required Object minutes}) => 'Set-up · ${minutes} min';
	@override String get safety => 'Safety';
	@override String get tips => 'Tips';
	@override String get noMaterials => 'This activity needs no materials.';
	@override String get noSetup => 'Nothing to set up before the game.';
	@override String get noAdvice => 'No particular advice for this activity.';
	@override String get hint => 'To buy or gather this material, add a preparation to the planning and link this activity to it.';
	@override String get back => 'Back to the sheet';
}

// Path: activities.screens
class _Translations$activities$screens$en extends Translations$activities$screens$fr {
	_Translations$activities$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get quick => 'Quick mode';
}

// Path: activityEditor.screens
class _Translations$activityEditor$screens$en extends Translations$activityEditor$screens$fr {
	_Translations$activityEditor$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get create => 'New activity';
	@override String get edit => 'Edit the activity';
}

// Path: app.dock
class _Translations$app$dock$en extends Translations$app$dock$fr {
	_Translations$app$dock$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get catalogue => 'Catalogue';
	@override String get planning => 'Planning';
	@override String get create => 'Create';
	@override String get followUp => 'Follow-up';
	@override String get pedagogy => 'Pedagogy';
}

// Path: create.screens
class _Translations$create$screens$en extends Translations$create$screens$fr {
	_Translations$create$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Create';
}

// Path: followUp.screens
class _Translations$followUp$screens$en extends Translations$followUp$screens$fr {
	_Translations$followUp$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Follow-up';
}

// Path: followUp.history
class _Translations$followUp$history$en extends Translations$followUp$history$fr {
	_Translations$followUp$history$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get empty => 'Activities run in guided mode will show here.';
	@override String get unavailable => 'Activity unavailable';
	@override String resume({required Object step}) => 'Step ${step}';
	@override Map<String, String> get state => {
		'started': 'Started',
		'finished': 'Finished',
	};
}

// Path: inventory.screens
class _Translations$inventory$screens$en extends Translations$inventory$screens$fr {
	_Translations$inventory$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get inventory => 'Inventory';
}

// Path: notifications.screens
class _Translations$notifications$screens$en extends Translations$notifications$screens$fr {
	_Translations$notifications$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get preferences => 'Notifications';
	@override String get inbox => 'My notifications';
}

// Path: pedagogy.screens
class _Translations$pedagogy$screens$en extends Translations$pedagogy$screens$fr {
	_Translations$pedagogy$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Pedagogy';
}

// Path: planning.screens
class _Translations$planning$screens$en extends Translations$planning$screens$fr {
	_Translations$planning$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Planning';
	@override String get create => 'New event';
	@override String get event => 'Event';
	@override String get edit => 'Edit the event';
	@override String get newBlock => 'Set up the time';
	@override String get coordination => 'Coordination';
}

// Path: planning.picking
class _Translations$planning$picking$en extends Translations$planning$picking$fr {
	_Translations$planning$picking$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Pick an activity';
	@override String get add => 'Add to the planning';
	@override String get choose => 'Pick this activity';
}

// Path: planning.block
class _Translations$planning$block$en extends Translations$planning$block$fr {
	_Translations$planning$block$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New block';
	@override String get newActivityTitle => 'New activity';
	@override String get activityTitle => 'Activity';
	@override String get newPreparationTitle => 'New preparation';
	@override String get addTitle => 'Add to the planning';
	@override String get addActivity => 'An activity';
	@override String get addActivityHint => 'Picked from the catalogue';
	@override String get addNamed => 'A time';
	@override String get addNamedHint => 'Meal, snack, transition… to name';
	@override String get addPreparation => 'A preparation';
	@override String get addPreparationHint => 'Buy, gather, print… the material of the activities ahead';
	@override String get label => 'Name';
	@override String get labelHint => 'Meal, snack, transition…';
	@override String get preparationLabelHint => 'Shopping, gather the material, print…';
	@override String get change => 'Replace the activity';
	@override String get open => 'Open the activity';
	@override String get date => 'Date';
	@override String get start => 'Start';
	@override String get length => 'Length';
	@override String get remove => 'Remove';
	@override String get saved => 'Added to the planning';
	@override String get saveFailed => 'The block could not be saved.';
	@override String get moveFailed => 'The block could not be moved.';
	@override String get removeFailed => 'The block could not be removed.';
	@override String get run => 'Start the guided mode';
	@override String resume({required Object step}) => 'Resume at step ${step}';
	@override String get runAgain => 'Run the guided mode again';
	@override String get finished => 'Activity finished';
}

// Path: planning.preparation
class _Translations$planning$preparation$en extends Translations$planning$preparation$fr {
	_Translations$planning$preparation$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'To prepare';
	@override String progress({required Object done, required Object total}) => '${done} / ${total}';
	@override String blockHeading({required Object slot, required Object name}) => '${slot} · ${name}';
	@override String get empty => 'Nothing to prepare yet: link the material of the activities ahead.';
	@override String get link => 'Link activities';
	@override String get late => 'Starts before this preparation';
	@override String workshop({required Object name}) => 'Workshop · ${name}';
	@override String get toggleFailed => 'The item could not be saved.';
	@override late final _Translations$planning$preparation$upcoming$en upcoming = _Translations$planning$preparation$upcoming$en._(_root);
}

// Path: planning.dates
class _Translations$planning$dates$en extends Translations$planning$dates$fr {
	_Translations$planning$dates$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override List<String> get weekdays => [
		'Monday',
		'Tuesday',
		'Wednesday',
		'Thursday',
		'Friday',
		'Saturday',
		'Sunday',
	];
	@override List<String> get months => [
		'January',
		'February',
		'March',
		'April',
		'May',
		'June',
		'July',
		'August',
		'September',
		'October',
		'November',
		'December',
	];
	@override String day({required Object month, required Object day}) => '${month} ${day}';
	@override String fullDay({required Object weekday, required Object month, required Object day}) => '${weekday}, ${month} ${day}';
	@override String dayRange({required Object month, required Object from, required Object to}) => '${month} ${from}–${to}';
	@override String range({required Object from, required Object to}) => '${from} – ${to}';
	@override String withYear({required Object date, required Object year}) => '${date}, ${year}';
	@override String hour({required Object hours}) => '${hours}:00';
	@override String time({required Object hours, required Object minutes}) => '${hours}:${minutes}';
	@override String times({required Object from, required Object to}) => '${from}–${to}';
	@override List<String> get weekdaysShort => [
		'Mon',
		'Tue',
		'Wed',
		'Thu',
		'Fri',
		'Sat',
		'Sun',
	];
	@override String monthYear({required Object month, required Object year}) => '${month} ${year}';
	@override String at({required Object date, required Object time}) => '${date}, ${time}';
}

// Path: resources.screens
class _Translations$resources$screens$en extends Translations$resources$screens$fr {
	_Translations$resources$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get list => 'Resources';
	@override String get resource => 'Resource';
}

// Path: reviews.screens
class _Translations$reviews$screens$en extends Translations$reviews$screens$fr {
	_Translations$reviews$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get review => 'Review';
	@override String get report => 'Report';
}

// Path: sharing.screens
class _Translations$sharing$screens$en extends Translations$sharing$screens$fr {
	_Translations$sharing$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get dossier => 'Dossier contents';
	@override String get preview => 'Dossier preview';
	@override String get link => 'Share a link';
}

// Path: structures.screens
class _Translations$structures$screens$en extends Translations$structures$screens$fr {
	_Translations$structures$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get settings => 'Settings';
	@override String get structures => 'Structures';
	@override String get permissions => 'Permissions';
}

// Path: tasks.screens
class _Translations$tasks$screens$en extends Translations$tasks$screens$fr {
	_Translations$tasks$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get preparation => 'Preparation';
	@override String get task => 'My task';
}

// Path: threads.screens
class _Translations$threads$screens$en extends Translations$threads$screens$fr {
	_Translations$threads$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get list => 'Guiding threads';
	@override String get thread => 'Guiding thread';
}

// Path: ui.actions
class _Translations$ui$actions$en extends Translations$ui$actions$fr {
	_Translations$ui$actions$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get save => 'Save';
	@override String get cancel => 'Cancel';
	@override String get back => 'Back';
	@override String get close => 'Close';
	@override String get retry => 'Try again';
	@override String get apply => 'Apply';
	@override String get reset => 'Reset';
	@override String get confirm => 'Confirm';
	@override String get add => 'Add';
	@override String get replace => 'Replace';
	@override late final _Translations$ui$actions$results$en results = _Translations$ui$actions$results$en._(_root);
}

// Path: ui.comingSoon
class _Translations$ui$comingSoon$en extends Translations$ui$comingSoon$fr {
	_Translations$ui$comingSoon$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Coming soon';
	@override String get body => 'This screen is not built yet.';
	@override String wireframe({required Object id}) => 'Wireframe ${id}';
}

// Path: ui.errors
class _Translations$ui$errors$en extends Translations$ui$errors$fr {
	_Translations$ui$errors$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get generic => 'Something went wrong.';
}

// Path: ui.range
class _Translations$ui$range$en extends Translations$ui$range$fr {
	_Translations$ui$range$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get any => 'Any';
	@override String from({required Object min}) => '${min} and more';
	@override String upTo({required Object max}) => 'Up to ${max}';
	@override String between({required Object min, required Object max}) => 'From ${min} to ${max}';
	@override String exactly({required Object min}) => '${min}';
}

// Path: user.login
class _Translations$user$login$en extends Translations$user$login$fr {
	_Translations$user$login$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sign in';
	@override String get email => 'Email';
	@override String get emailMissing => 'Enter your email.';
	@override String get or => 'or';
	@override String get code => 'Sign-in code';
	@override String get sendCode => 'Send me a code by email';
	@override String codeSentTo({required Object email}) => 'A sign-in code was sent to ${email}. It is valid for 10 minutes.';
	@override String get emailNotVerified => 'Your email is not verified yet. Type the code to confirm it.';
	@override String get changeEmail => 'Change email';
	@override String get codeNotSent => 'The code could not be sent.';
	@override String get codeRejected => 'Invalid or expired code.';
	@override String get password => 'Password';
	@override String get passwordRejected => 'Wrong email or password.';
	@override String get forgotPassword => 'Forgot your password?';
	@override String get resetSent => 'If an account exists for this email, a link to choose a new password was just sent to it.';
	@override String get resetNotSent => 'The link could not be sent.';
	@override String get toSignUp => 'No account yet? Create one';
}

// Path: user.signUp
class _Translations$user$signUp$en extends Translations$user$signUp$fr {
	_Translations$user$signUp$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Create an account';
	@override String get name => 'Name';
	@override String get password => 'Password';
	@override String get passwordConfirm => 'Confirm the password';
	@override String get passwordTooShort => 'At least 8 characters.';
	@override String get passwordsDiffer => 'The passwords do not match.';
	@override String get submit => 'Create my account';
	@override String get accountNotCreated => 'The account could not be created. Check the email.';
	@override String get toLogin => 'I already have an account';
}

// Path: user.onboarding
class _Translations$user$onboarding$en extends Translations$user$onboarding$fr {
	_Translations$user$onboarding$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Welcome!';
	@override String get intro => 'Pick the catalogue\'s default filters. You can change them at any time in your preferences.';
	@override String get later => 'Later';
}

// Path: user.filterDefaults
class _Translations$user$filterDefaults$en extends Translations$user$filterDefaults$fr {
	_Translations$user$filterDefaults$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Default filters';
	@override String get help => 'What the catalogue filters on first.';
	@override String get age => 'Age (years)';
	@override String get participants => 'Number of children';
	@override String get locations => 'Places';
}

// Path: user.menu
class _Translations$user$menu$en extends Translations$user$menu$fr {
	_Translations$user$menu$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'My space';
	@override String get contents => 'My content';
	@override String get preferences => 'My preferences';
	@override String get account => 'My account';
	@override String get settings => 'Settings';
	@override String get notifications => 'Notifications';
	@override String get open => 'Open my space';
}

// Path: user.preferences
class _Translations$user$preferences$en extends Translations$user$preferences$fr {
	_Translations$user$preferences$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'My preferences';
	@override String get language => 'Language';
	@override String get theme => 'Theme';
	@override String get saved => 'Preferences saved';
	@override Map<String, String> get languages => {
		'device': 'Device language',
		'fr': 'Français',
		'en': 'English',
	};
	@override Map<String, String> get themes => {
		'auto': 'Automatic',
		'light': 'Light',
		'dark': 'Dark',
	};
}

// Path: user.account
class _Translations$user$account$en extends Translations$user$account$fr {
	_Translations$user$account$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'My account';
	@override String get name => 'Name';
	@override String get email => 'Email address';
	@override String get logout => 'Sign out';
	@override String get logoutConfirm => 'Do you really want to sign out?';
}

// Path: user.contents
class _Translations$user$contents$en extends Translations$user$contents$fr {
	_Translations$user$contents$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'My content';
}

// Path: validations.screens
class _Translations$validations$screens$en extends Translations$validations$screens$fr {
	_Translations$validations$screens$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get event => 'Validate the event';
	@override String get adjust => 'Ask for a change';
}

// Path: activities.filters.age
class _Translations$activities$filters$age$en extends Translations$activities$filters$age$fr {
	_Translations$activities$filters$age$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String from({required Object min}) => '${min} years and up';
	@override String upTo({required Object max}) => 'Up to ${max} years';
	@override String between({required Object min, required Object max}) => '${min}–${max} years';
	@override String exactly({required Object min}) => '${min} years';
}

// Path: activities.filters.participants
class _Translations$activities$filters$participants$en extends Translations$activities$filters$participants$fr {
	_Translations$activities$filters$participants$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String from({required Object min}) => '${min} children and up';
	@override String upTo({required Object max}) => 'Up to ${max} children';
	@override String between({required Object min, required Object max}) => '${min}–${max} children';
	@override String exactly({required Object min}) => '${min} children';
}

// Path: activities.filters.profile
class _Translations$activities$filters$profile$en extends Translations$activities$filters$profile$fr {
	_Translations$activities$filters$profile$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Apply my profile';
	@override String get help => 'The age, number of children and places from your preferences.';
	@override String get empty => 'Your preferences have no default filters yet.';
}

// Path: planning.preparation.upcoming
class _Translations$planning$preparation$upcoming$en extends Translations$planning$preparation$upcoming$fr {
	_Translations$planning$preparation$upcoming$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Activities ahead';
	@override String window({required Object days, required Object date}) => 'The ${days} days after ${date}';
	@override String none({required Object days}) => 'No activity planned in the ${days} days after this preparation.';
	@override String selected({required Object selected, required Object total}) => '${selected} / ${total} to prepare';
	@override String elsewhere({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} already planned elsewhere',
		other: '${n} already planned elsewhere',
	);
	@override String alsoIn({required Object names}) => 'Also in: ${names}';
	@override String get noMaterial => 'No material';
	@override String get showLines => 'Show the material';
	@override String get hideLines => 'Hide the material';
	@override String get save => 'Save';
	@override String get saveFailed => 'The preparation could not be saved.';
}

// Path: ui.actions.results
class _Translations$ui$actions$results$en extends Translations$ui$actions$results$fr {
	_Translations$ui$actions$results$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get saved => 'Saved';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'activities.minutes' => ({required Object minutes}) => '${minutes} min',
			'activities.draft' => 'Draft',
			'activities.catalogue.title' => 'Catalogue',
			'activities.catalogue.searchHint' => 'A game, an idea, a goal…',
			'activities.catalogue.empty' => 'No activity matches your search. Try widening your filters.',
			'activities.catalogue.favoritesEmpty' => 'No saved activity yet. Tap an activity\'s heart to find it here.',
			'activities.catalogue.segments.all' => 'All',
			'activities.catalogue.segments.favorites' => 'Favorites',
			'activities.catalogue.segments.mine' => 'My creations',
			'activities.catalogue.segments.shared' => 'Shared with me',
			'activities.filters.title' => 'Filters',
			'activities.filters.open' => 'Filter activities',
			'activities.filters.locations' => ({required Object count}) => '${count} places',
			'activities.filters.age.from' => ({required Object min}) => '${min} years and up',
			'activities.filters.age.upTo' => ({required Object max}) => 'Up to ${max} years',
			'activities.filters.age.between' => ({required Object min, required Object max}) => '${min}–${max} years',
			'activities.filters.age.exactly' => ({required Object min}) => '${min} years',
			'activities.filters.participants.from' => ({required Object min}) => '${min} children and up',
			'activities.filters.participants.upTo' => ({required Object max}) => 'Up to ${max} children',
			'activities.filters.participants.between' => ({required Object min, required Object max}) => '${min}–${max} children',
			'activities.filters.participants.exactly' => ({required Object min}) => '${min} children',
			'activities.filters.profile.title' => 'Apply my profile',
			'activities.filters.profile.help' => 'The age, number of children and places from your preferences.',
			'activities.filters.profile.empty' => 'Your preferences have no default filters yet.',
			'activities.filters.quick.age' => 'Age',
			'activities.filters.quick.participants' => 'Children',
			'activities.filters.quick.location' => 'Place',
			'activities.fields.format' => 'Format',
			'activities.fields.practices' => 'Practice (workshop)',
			'activities.fields.imaginaryRule' => 'Imaginary rule',
			'activities.fields.age' => 'Age',
			'activities.fields.participants' => 'Recommended group size',
			'activities.fields.childrenPace' => 'Children\'s pace',
			'activities.fields.hostEffort' => 'Leader involvement',
			'activities.fields.hosts' => 'Leaders required',
			'activities.fields.crossSupervision' => 'Supervision across workshops',
			'activities.fields.place' => 'Place',
			'activities.fields.indoor' => 'Indoor',
			'activities.fields.outdoor' => 'Outdoor',
			'activities.fields.locations' => 'Detailed location',
			'activities.fields.seasons' => 'Seasons',
			'activities.fields.safetyInstructions' => 'Safety instructions',
			'activities.fields.preparationTime' => 'Preparation time',
			'activities.fields.playTime' => 'Play time',
			'activities.fields.totalTime' => 'Total time',
			'activities.fields.themes' => 'Theme',
			'activities.fields.universes' => 'Imaginary',
			'activities.fields.goals' => 'Pedagogical tags',
			'activities.fields.idealFor' => 'Ideal for…',
			'activities.fields.yes' => 'Yes',
			'activities.format.smallGame' => 'Small game',
			'activities.format.bigGame' => 'Big game',
			'activities.format.workshop' => 'Workshop',
			'activities.practice.manualCreation' => 'Crafts',
			'activities.practice.expression' => 'Expression',
			'activities.practice.cooking' => 'Cooking',
			'activities.practice.observation' => 'Observation',
			'activities.practice.music' => 'Music',
			'activities.practice.experimentation' => 'Experimentation',
			'activities.imaginaryRule.none' => 'No imaginary needed',
			'activities.imaginaryRule.adaptable' => 'Adaptable setting',
			'activities.imaginaryRule.required' => 'Imaginary required',
			'activities.childrenPace.calm' => 'Calm',
			'activities.childrenPace.dynamic' => 'Lively',
			'activities.hostEffort.low' => 'Low',
			'activities.hostEffort.medium' => 'Medium',
			'activities.hostEffort.high' => 'High',
			'activities.season.autumn' => 'Autumn',
			'activities.season.winter' => 'Winter',
			'activities.season.spring' => 'Spring',
			'activities.season.summer' => 'Summer',
			'activities.stepKind.prepare' => 'Set up the game',
			'activities.stepKind.custom' => 'Free step',
			'activities.stepKind.conclusion' => 'Conclusion',
			'activities.sheet.participants' => ({required Object count}) => '${count} players',
			'activities.sheet.participantsRange' => ({required Object min, required Object max}) => '${min}–${max} players',
			'activities.sheet.hosts' => ({required Object count}) => '${count} leader(s)',
			'activities.sheet.preparation' => 'Preparation and materials',
			'activities.sheet.preparationHint' => 'Materials, set-up and resources',
			'activities.sheet.details' => 'Details',
			'activities.sheet.more' => 'Show more',
			'activities.sheet.less' => 'Show less',
			'activities.sheet.steps' => 'Steps',
			'activities.sheet.supplies' => 'Materials and resources',
			'activities.sheet.workshops' => 'Workshops',
			'activities.sheet.adults' => ({required Object count}) => '${count} adult(s)',
			'activities.sheet.workshopIndex' => ({required Object current, required Object total}) => 'Workshop ${current} / ${total}',
			'activities.sheet.workshopMaterials' => 'Workshop materials',
			'activities.sheet.quantity' => 'Quantity',
			'activities.sheet.openResource' => 'Open the resource',
			'activities.actions.share' => 'Share',
			'activities.actions.edit' => 'Edit',
			'activities.actions.saved' => 'Saved',
			'activities.actions.guided' => 'Guided mode',
			'activities.actions.quickMode' => 'Quick mode',
			'activities.favorites.added' => 'Activity saved',
			'activities.favorites.removed' => 'Activity removed from favorites',
			'activities.favorites.undo' => 'Undo',
			'activities.run.step' => ({required Object current, required Object total}) => 'Step ${current} / ${total}',
			'activities.run.previous' => 'Previous',
			'activities.run.next' => 'Next',
			'activities.run.finish' => 'Finish',
			'activities.run.empty' => 'This activity has no step yet.',
			'activities.run.instructions' => 'Instructions',
			'activities.run.tips' => 'Tips',
			'activities.run.advice' => 'For this activity',
			'activities.run.actions' => 'Actions',
			'activities.run.supplies' => 'Materials for this step',
			'activities.run.historyRefused' => 'This run could not be saved to the history.',
			'activities.feedback.bravo' => 'Well done!',
			'activities.feedback.finished' => ({required Object name}) => 'You finished “${name}”.',
			'activities.feedback.like' => 'I like this activity',
			'activities.feedback.comment' => 'Any comment?',
			'activities.feedback.commentPlaceholder' => 'What worked, what didn\'t…',
			'activities.feedback.leave' => 'Leave',
			'activities.feedback.saveRefused' => 'Your feedback could not be saved.',
			'activities.preparation.title' => 'Preparation',
			'activities.preparation.tabs.materials' => 'Materials',
			'activities.preparation.tabs.setup' => 'Set-up',
			'activities.preparation.tabs.advice' => 'Advice',
			'activities.preparation.workshop' => ({required Object name}) => 'Workshop · ${name}',
			'activities.preparation.resources' => 'Resources',
			'activities.preparation.setupTotal' => ({required Object minutes}) => 'Set-up · ${minutes} min',
			'activities.preparation.safety' => 'Safety',
			'activities.preparation.tips' => 'Tips',
			'activities.preparation.noMaterials' => 'This activity needs no materials.',
			'activities.preparation.noSetup' => 'Nothing to set up before the game.',
			'activities.preparation.noAdvice' => 'No particular advice for this activity.',
			'activities.preparation.hint' => 'To buy or gather this material, add a preparation to the planning and link this activity to it.',
			'activities.preparation.back' => 'Back to the sheet',
			'activities.screens.quick' => 'Quick mode',
			'activityEditor.screens.create' => 'New activity',
			'activityEditor.screens.edit' => 'Edit the activity',
			'app.dock.catalogue' => 'Catalogue',
			'app.dock.planning' => 'Planning',
			'app.dock.create' => 'Create',
			'app.dock.followUp' => 'Follow-up',
			'app.dock.pedagogy' => 'Pedagogy',
			'create.screens.tab' => 'Create',
			'followUp.screens.tab' => 'Follow-up',
			'followUp.segments.toDo' => 'To do',
			'followUp.segments.reviews' => 'Reviews',
			'followUp.segments.history' => 'History',
			'followUp.history.empty' => 'Activities run in guided mode will show here.',
			'followUp.history.unavailable' => 'Activity unavailable',
			'followUp.history.resume' => ({required Object step}) => 'Step ${step}',
			'followUp.history.state.started' => 'Started',
			'followUp.history.state.finished' => 'Finished',
			'inventory.screens.inventory' => 'Inventory',
			'notifications.screens.preferences' => 'Notifications',
			'notifications.screens.inbox' => 'My notifications',
			'pedagogy.screens.tab' => 'Pedagogy',
			'planning.screens.tab' => 'Planning',
			'planning.screens.create' => 'New event',
			'planning.screens.event' => 'Event',
			'planning.screens.edit' => 'Edit the event',
			'planning.screens.newBlock' => 'Set up the time',
			'planning.screens.coordination' => 'Coordination',
			'planning.modes.schedule' => 'Schedule',
			'planning.modes.day' => 'Day',
			'planning.modes.days' => 'Several days',
			'planning.modes.week' => 'Week',
			'planning.modes.month' => 'Month',
			'planning.dayCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day', other: '${n} days', ), 
			'planning.view' => 'View',
			'planning.fewerDays' => 'Fewer days',
			'planning.moreDays' => 'More days',
			'planning.pickDate' => 'Pick a date',
			'planning.add' => 'Add',
			'planning.emptyMonth' => 'Nothing planned.',
			'planning.more' => ({required Object n}) => '+${n}',
			'planning.picking.title' => 'Pick an activity',
			'planning.picking.add' => 'Add to the planning',
			'planning.picking.choose' => 'Pick this activity',
			'planning.block.newTitle' => 'New block',
			'planning.block.newActivityTitle' => 'New activity',
			'planning.block.activityTitle' => 'Activity',
			'planning.block.newPreparationTitle' => 'New preparation',
			'planning.block.addTitle' => 'Add to the planning',
			'planning.block.addActivity' => 'An activity',
			'planning.block.addActivityHint' => 'Picked from the catalogue',
			'planning.block.addNamed' => 'A time',
			'planning.block.addNamedHint' => 'Meal, snack, transition… to name',
			'planning.block.addPreparation' => 'A preparation',
			'planning.block.addPreparationHint' => 'Buy, gather, print… the material of the activities ahead',
			'planning.block.label' => 'Name',
			'planning.block.labelHint' => 'Meal, snack, transition…',
			'planning.block.preparationLabelHint' => 'Shopping, gather the material, print…',
			'planning.block.change' => 'Replace the activity',
			'planning.block.open' => 'Open the activity',
			'planning.block.date' => 'Date',
			'planning.block.start' => 'Start',
			'planning.block.length' => 'Length',
			'planning.block.remove' => 'Remove',
			'planning.block.saved' => 'Added to the planning',
			'planning.block.saveFailed' => 'The block could not be saved.',
			'planning.block.moveFailed' => 'The block could not be moved.',
			'planning.block.removeFailed' => 'The block could not be removed.',
			'planning.block.run' => 'Start the guided mode',
			'planning.block.resume' => ({required Object step}) => 'Resume at step ${step}',
			'planning.block.runAgain' => 'Run the guided mode again',
			'planning.block.finished' => 'Activity finished',
			'planning.preparation.title' => 'To prepare',
			'planning.preparation.progress' => ({required Object done, required Object total}) => '${done} / ${total}',
			'planning.preparation.blockHeading' => ({required Object slot, required Object name}) => '${slot} · ${name}',
			'planning.preparation.empty' => 'Nothing to prepare yet: link the material of the activities ahead.',
			'planning.preparation.link' => 'Link activities',
			'planning.preparation.late' => 'Starts before this preparation',
			'planning.preparation.workshop' => ({required Object name}) => 'Workshop · ${name}',
			'planning.preparation.toggleFailed' => 'The item could not be saved.',
			'planning.preparation.upcoming.title' => 'Activities ahead',
			'planning.preparation.upcoming.window' => ({required Object days, required Object date}) => 'The ${days} days after ${date}',
			'planning.preparation.upcoming.none' => ({required Object days}) => 'No activity planned in the ${days} days after this preparation.',
			'planning.preparation.upcoming.selected' => ({required Object selected, required Object total}) => '${selected} / ${total} to prepare',
			'planning.preparation.upcoming.elsewhere' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} already planned elsewhere', other: '${n} already planned elsewhere', ), 
			'planning.preparation.upcoming.alsoIn' => ({required Object names}) => 'Also in: ${names}',
			'planning.preparation.upcoming.noMaterial' => 'No material',
			'planning.preparation.upcoming.showLines' => 'Show the material',
			'planning.preparation.upcoming.hideLines' => 'Hide the material',
			'planning.preparation.upcoming.save' => 'Save',
			'planning.preparation.upcoming.saveFailed' => 'The preparation could not be saved.',
			'planning.status.draft' => 'Draft',
			'planning.status.preparing' => 'Being prepared',
			'planning.status.ready' => 'Ready',
			'planning.dates.weekdays.0' => 'Monday',
			'planning.dates.weekdays.1' => 'Tuesday',
			'planning.dates.weekdays.2' => 'Wednesday',
			'planning.dates.weekdays.3' => 'Thursday',
			'planning.dates.weekdays.4' => 'Friday',
			'planning.dates.weekdays.5' => 'Saturday',
			'planning.dates.weekdays.6' => 'Sunday',
			'planning.dates.months.0' => 'January',
			'planning.dates.months.1' => 'February',
			'planning.dates.months.2' => 'March',
			'planning.dates.months.3' => 'April',
			'planning.dates.months.4' => 'May',
			'planning.dates.months.5' => 'June',
			'planning.dates.months.6' => 'July',
			'planning.dates.months.7' => 'August',
			'planning.dates.months.8' => 'September',
			'planning.dates.months.9' => 'October',
			'planning.dates.months.10' => 'November',
			'planning.dates.months.11' => 'December',
			'planning.dates.day' => ({required Object month, required Object day}) => '${month} ${day}',
			'planning.dates.fullDay' => ({required Object weekday, required Object month, required Object day}) => '${weekday}, ${month} ${day}',
			'planning.dates.dayRange' => ({required Object month, required Object from, required Object to}) => '${month} ${from}–${to}',
			'planning.dates.range' => ({required Object from, required Object to}) => '${from} – ${to}',
			'planning.dates.withYear' => ({required Object date, required Object year}) => '${date}, ${year}',
			'planning.dates.hour' => ({required Object hours}) => '${hours}:00',
			'planning.dates.time' => ({required Object hours, required Object minutes}) => '${hours}:${minutes}',
			'planning.dates.times' => ({required Object from, required Object to}) => '${from}–${to}',
			'planning.dates.weekdaysShort.0' => 'Mon',
			'planning.dates.weekdaysShort.1' => 'Tue',
			'planning.dates.weekdaysShort.2' => 'Wed',
			'planning.dates.weekdaysShort.3' => 'Thu',
			'planning.dates.weekdaysShort.4' => 'Fri',
			'planning.dates.weekdaysShort.5' => 'Sat',
			'planning.dates.weekdaysShort.6' => 'Sun',
			'planning.dates.monthYear' => ({required Object month, required Object year}) => '${month} ${year}',
			'planning.dates.at' => ({required Object date, required Object time}) => '${date}, ${time}',
			'resources.screens.list' => 'Resources',
			'resources.screens.resource' => 'Resource',
			'reviews.screens.review' => 'Review',
			'reviews.screens.report' => 'Report',
			'sharing.screens.dossier' => 'Dossier contents',
			'sharing.screens.preview' => 'Dossier preview',
			'sharing.screens.link' => 'Share a link',
			'structures.screens.settings' => 'Settings',
			'structures.screens.structures' => 'Structures',
			'structures.screens.permissions' => 'Permissions',
			'tasks.screens.preparation' => 'Preparation',
			'tasks.screens.task' => 'My task',
			'threads.screens.list' => 'Guiding threads',
			'threads.screens.thread' => 'Guiding thread',
			'ui.actions.save' => 'Save',
			'ui.actions.cancel' => 'Cancel',
			'ui.actions.back' => 'Back',
			'ui.actions.close' => 'Close',
			'ui.actions.retry' => 'Try again',
			'ui.actions.apply' => 'Apply',
			'ui.actions.reset' => 'Reset',
			'ui.actions.confirm' => 'Confirm',
			'ui.actions.add' => 'Add',
			'ui.actions.replace' => 'Replace',
			'ui.actions.results.saved' => 'Saved',
			'ui.comingSoon.title' => 'Coming soon',
			'ui.comingSoon.body' => 'This screen is not built yet.',
			'ui.comingSoon.wireframe' => ({required Object id}) => 'Wireframe ${id}',
			'ui.errors.generic' => 'Something went wrong.',
			'ui.search' => 'Search',
			'ui.range.any' => 'Any',
			'ui.range.from' => ({required Object min}) => '${min} and more',
			'ui.range.upTo' => ({required Object max}) => 'Up to ${max}',
			'ui.range.between' => ({required Object min, required Object max}) => 'From ${min} to ${max}',
			'ui.range.exactly' => ({required Object min}) => '${min}',
			'user.login.title' => 'Sign in',
			'user.login.email' => 'Email',
			'user.login.emailMissing' => 'Enter your email.',
			'user.login.or' => 'or',
			'user.login.code' => 'Sign-in code',
			'user.login.sendCode' => 'Send me a code by email',
			'user.login.codeSentTo' => ({required Object email}) => 'A sign-in code was sent to ${email}. It is valid for 10 minutes.',
			'user.login.emailNotVerified' => 'Your email is not verified yet. Type the code to confirm it.',
			'user.login.changeEmail' => 'Change email',
			'user.login.codeNotSent' => 'The code could not be sent.',
			'user.login.codeRejected' => 'Invalid or expired code.',
			'user.login.password' => 'Password',
			'user.login.passwordRejected' => 'Wrong email or password.',
			'user.login.forgotPassword' => 'Forgot your password?',
			'user.login.resetSent' => 'If an account exists for this email, a link to choose a new password was just sent to it.',
			'user.login.resetNotSent' => 'The link could not be sent.',
			'user.login.toSignUp' => 'No account yet? Create one',
			'user.signUp.title' => 'Create an account',
			'user.signUp.name' => 'Name',
			'user.signUp.password' => 'Password',
			'user.signUp.passwordConfirm' => 'Confirm the password',
			'user.signUp.passwordTooShort' => 'At least 8 characters.',
			'user.signUp.passwordsDiffer' => 'The passwords do not match.',
			'user.signUp.submit' => 'Create my account',
			'user.signUp.accountNotCreated' => 'The account could not be created. Check the email.',
			'user.signUp.toLogin' => 'I already have an account',
			'user.onboarding.title' => 'Welcome!',
			'user.onboarding.intro' => 'Pick the catalogue\'s default filters. You can change them at any time in your preferences.',
			'user.onboarding.later' => 'Later',
			'user.filterDefaults.title' => 'Default filters',
			'user.filterDefaults.help' => 'What the catalogue filters on first.',
			'user.filterDefaults.age' => 'Age (years)',
			'user.filterDefaults.participants' => 'Number of children',
			'user.filterDefaults.locations' => 'Places',
			'user.location.park' => 'Playground',
			'user.location.house' => 'House',
			'user.location.balcony' => 'Balcony',
			'user.location.car' => 'Car',
			'user.location.city' => 'City',
			'user.location.campaign' => 'Countryside',
			'user.location.forest' => 'Forest',
			'user.location.mountain' => 'Mountain',
			'user.location.pool' => 'Swimming pool',
			'user.location.lake' => 'Lake',
			'user.location.river' => 'River',
			'user.location.bath' => 'Bath',
			'user.location.meal' => 'Meal',
			'user.menu.title' => 'My space',
			'user.menu.contents' => 'My content',
			'user.menu.preferences' => 'My preferences',
			'user.menu.account' => 'My account',
			'user.menu.settings' => 'Settings',
			'user.menu.notifications' => 'Notifications',
			'user.menu.open' => 'Open my space',
			'user.preferences.title' => 'My preferences',
			'user.preferences.language' => 'Language',
			'user.preferences.theme' => 'Theme',
			'user.preferences.saved' => 'Preferences saved',
			'user.preferences.languages.device' => 'Device language',
			'user.preferences.languages.fr' => 'Français',
			'user.preferences.languages.en' => 'English',
			'user.preferences.themes.auto' => 'Automatic',
			'user.preferences.themes.light' => 'Light',
			'user.preferences.themes.dark' => 'Dark',
			'user.account.title' => 'My account',
			'user.account.name' => 'Name',
			'user.account.email' => 'Email address',
			'user.account.logout' => 'Sign out',
			'user.account.logoutConfirm' => 'Do you really want to sign out?',
			'user.contents.title' => 'My content',
			'validations.screens.event' => 'Validate the event',
			'validations.screens.adjust' => 'Ask for a change',
			_ => null,
		};
	}
}
