import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @animal_edit_code.
  ///
  /// In es, this message translates to:
  /// **'Código *'**
  String get animal_edit_code;

  /// No description provided for @animal_take_photo.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get animal_take_photo;

  /// No description provided for @animal_upload_photo.
  ///
  /// In es, this message translates to:
  /// **'Subir foto'**
  String get animal_upload_photo;

  /// No description provided for @animal_generate.
  ///
  /// In es, this message translates to:
  /// **'Generar código'**
  String get animal_generate;

  /// No description provided for @animal_generation_unavailable.
  ///
  /// In es, this message translates to:
  /// **'La generación automática solo está disponible al registrar.'**
  String get animal_generation_unavailable;

  /// No description provided for @animal_preserved_farm.
  ///
  /// In es, this message translates to:
  /// **'Finca: {p1}. Se conserva al editar.'**
  String animal_preserved_farm(String p1);

  /// No description provided for @animal_code_unique.
  ///
  /// In es, this message translates to:
  /// **'El código debe ser único dentro de tu inventario.'**
  String get animal_code_unique;

  /// No description provided for @animal_save_changes.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get animal_save_changes;

  /// No description provided for @animal_reload.
  ///
  /// In es, this message translates to:
  /// **'Recargar datos y revisar'**
  String get animal_reload;

  /// No description provided for @animal_conflict.
  ///
  /// In es, this message translates to:
  /// **'El animal cambió. Recarga y revisa los datos antes de volver a editar. No se sobrescribió el cambio.'**
  String get animal_conflict;

  /// No description provided for @animal_mutation_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar el resultado. Recarga los datos antes de decidir un nuevo intento; no se reenviará automáticamente.'**
  String get animal_mutation_uncertain;

  /// No description provided for @animal_deactivated.
  ///
  /// In es, this message translates to:
  /// **'Animal dado de baja. Se conserva su historial.'**
  String get animal_deactivated;

  /// No description provided for @animal_deactivate_title.
  ///
  /// In es, this message translates to:
  /// **'Dar de baja a {p1}'**
  String animal_deactivate_title(String p1);

  /// No description provided for @animal_deactivate_explanation.
  ///
  /// In es, this message translates to:
  /// **'El animal saldrá del inventario activo. Su historial, atenciones y observaciones se conservarán y podrán consultarse en cualquier momento.'**
  String get animal_deactivate_explanation;

  /// No description provided for @animal_form_hint.
  ///
  /// In es, this message translates to:
  /// **'Completa los datos del animal'**
  String get animal_form_hint;

  /// No description provided for @animal_preview.
  ///
  /// In es, this message translates to:
  /// **'Imagen de referencia'**
  String get animal_preview;

  /// No description provided for @animal_choose_species.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una especie'**
  String get animal_choose_species;

  /// No description provided for @animal_choose_date.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha de nacimiento'**
  String get animal_choose_date;

  /// No description provided for @animal_more.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get animal_more;

  /// No description provided for @animal_edit.
  ///
  /// In es, this message translates to:
  /// **'Editar datos'**
  String get animal_edit;

  /// No description provided for @animal_deactivate.
  ///
  /// In es, this message translates to:
  /// **'Dar de baja'**
  String get animal_deactivate;

  /// No description provided for @animal_not_available.
  ///
  /// In es, this message translates to:
  /// **'No disponible\nPróximamente'**
  String get animal_not_available;

  /// No description provided for @animal_breed_label.
  ///
  /// In es, this message translates to:
  /// **'Raza'**
  String get animal_breed_label;

  /// No description provided for @animal_birth_label.
  ///
  /// In es, this message translates to:
  /// **'Nacimiento'**
  String get animal_birth_label;

  /// No description provided for @animal_title.
  ///
  /// In es, this message translates to:
  /// **'Registrar animal'**
  String get animal_title;

  /// No description provided for @animal_detail.
  ///
  /// In es, this message translates to:
  /// **'Ficha del animal'**
  String get animal_detail;

  /// No description provided for @animal_back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get animal_back;

  /// No description provided for @animal_farm.
  ///
  /// In es, this message translates to:
  /// **'Finca'**
  String get animal_farm;

  /// No description provided for @animal_species.
  ///
  /// In es, this message translates to:
  /// **'Especie'**
  String get animal_species;

  /// No description provided for @animal_sex.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get animal_sex;

  /// No description provided for @animal_select.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar'**
  String get animal_select;

  /// No description provided for @animal_code.
  ///
  /// In es, this message translates to:
  /// **'Código (opcional)'**
  String get animal_code;

  /// No description provided for @animal_auto.
  ///
  /// In es, this message translates to:
  /// **'Vacío: el servidor genera el código'**
  String get animal_auto;

  /// No description provided for @animal_name.
  ///
  /// In es, this message translates to:
  /// **'Nombre (opcional)'**
  String get animal_name;

  /// No description provided for @animal_breed.
  ///
  /// In es, this message translates to:
  /// **'Raza (opcional)'**
  String get animal_breed;

  /// No description provided for @animal_birth.
  ///
  /// In es, this message translates to:
  /// **'Nacimiento (opcional)'**
  String get animal_birth;

  /// No description provided for @animal_date.
  ///
  /// In es, this message translates to:
  /// **'AAAA-MM-DD'**
  String get animal_date;

  /// No description provided for @animal_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar animal'**
  String get animal_save;

  /// No description provided for @animal_invalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa este campo.'**
  String get animal_invalid;

  /// No description provided for @animal_general.
  ///
  /// In es, this message translates to:
  /// **'Datos generales'**
  String get animal_general;

  /// No description provided for @animal_unknown.
  ///
  /// In es, this message translates to:
  /// **'Sin información'**
  String get animal_unknown;

  /// No description provided for @animal_male.
  ///
  /// In es, this message translates to:
  /// **'Macho'**
  String get animal_male;

  /// No description provided for @animal_female.
  ///
  /// In es, this message translates to:
  /// **'Hembra'**
  String get animal_female;

  /// No description provided for @animal_unspecified.
  ///
  /// In es, this message translates to:
  /// **'Desconocido'**
  String get animal_unspecified;

  /// No description provided for @animal_duplicate.
  ///
  /// In es, this message translates to:
  /// **'El código ya está reservado. Utiliza otro.'**
  String get animal_duplicate;

  /// No description provided for @animal_limit.
  ///
  /// In es, this message translates to:
  /// **'No hay cupos disponibles para registrar animales.'**
  String get animal_limit;

  /// No description provided for @animal_validation.
  ///
  /// In es, this message translates to:
  /// **'Revisa los campos del formulario.'**
  String get animal_validation;

  /// No description provided for @animal_forbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes autorización para este recurso.'**
  String get animal_forbidden;

  /// No description provided for @animal_missing.
  ///
  /// In es, this message translates to:
  /// **'El animal no está disponible.'**
  String get animal_missing;

  /// No description provided for @animal_network.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar. Reintenta la consulta.'**
  String get animal_network;

  /// No description provided for @animal_uncertain.
  ///
  /// In es, this message translates to:
  /// **'El registro quedó sin confirmar. Revisa el inventario antes de iniciar otro registro. No se reenviará automáticamente.'**
  String get animal_uncertain;

  /// No description provided for @animal_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación.'**
  String get animal_error;

  /// No description provided for @animal_capacity.
  ///
  /// In es, this message translates to:
  /// **'La capacidad se comprobará nuevamente al guardar.'**
  String get animal_capacity;

  /// No description provided for @animal_photo.
  ///
  /// In es, this message translates to:
  /// **'Foto de referencia. La carga de imágenes no está disponible.'**
  String get animal_photo;

  /// No description provided for @animal_pending.
  ///
  /// In es, this message translates to:
  /// **'Las acciones clínicas y de edición no están disponibles en este lote.'**
  String get animal_pending;

  /// No description provided for @animal_acknowledge.
  ///
  /// In es, this message translates to:
  /// **'Ya revisé el inventario - Permitir un nuevo intento manual'**
  String get animal_acknowledge;

  /// No description provided for @care_latest.
  ///
  /// In es, this message translates to:
  /// **'Última atención'**
  String get care_latest;

  /// No description provided for @care_unavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar la última atención.'**
  String get care_unavailable;

  /// No description provided for @care_empty.
  ///
  /// In es, this message translates to:
  /// **'No hay atenciones registradas.'**
  String get care_empty;

  /// No description provided for @care_date.
  ///
  /// In es, this message translates to:
  /// **'Fecha *'**
  String get care_date;

  /// No description provided for @care_reason.
  ///
  /// In es, this message translates to:
  /// **'Motivo *'**
  String get care_reason;

  /// No description provided for @care_description.
  ///
  /// In es, this message translates to:
  /// **'Descripción *'**
  String get care_description;

  /// No description provided for @care_form_sub.
  ///
  /// In es, this message translates to:
  /// **'Guarda la atención y sus indicaciones'**
  String get care_form_sub;

  /// No description provided for @care_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar atención'**
  String get care_save;

  /// No description provided for @care_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se confirmó el resultado. No repitas el registro: vuelve a la ficha y consulta al responsable antes de un nuevo intento.'**
  String get care_uncertain;

  /// No description provided for @care_detail.
  ///
  /// In es, this message translates to:
  /// **'Detalle de atención'**
  String get care_detail;

  /// No description provided for @care_summary.
  ///
  /// In es, this message translates to:
  /// **'Resumen de la atención'**
  String get care_summary;

  /// No description provided for @care_related.
  ///
  /// In es, this message translates to:
  /// **'Atención relacionada'**
  String get care_related;

  /// No description provided for @care_date_read.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get care_date_read;

  /// No description provided for @care_history.
  ///
  /// In es, this message translates to:
  /// **'Historial de atenciones'**
  String get care_history;

  /// No description provided for @care_view_all.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get care_view_all;

  /// No description provided for @care_animal_context.
  ///
  /// In es, this message translates to:
  /// **'{p1} · {p2}'**
  String care_animal_context(String p1, String p2);

  /// No description provided for @care_byline.
  ///
  /// In es, this message translates to:
  /// **'{p1} · {p2}'**
  String care_byline(String p1, String p2);

  /// No description provided for @care_vet.
  ///
  /// In es, this message translates to:
  /// **'Veterinario responsable'**
  String get care_vet;

  /// No description provided for @care_treatments.
  ///
  /// In es, this message translates to:
  /// **'Tratamientos realizados'**
  String get care_treatments;

  /// No description provided for @care_no_treatments.
  ///
  /// In es, this message translates to:
  /// **'No se registraron tratamientos en esta atención.'**
  String get care_no_treatments;

  /// No description provided for @care_vaccinations.
  ///
  /// In es, this message translates to:
  /// **'Vacunas aplicadas'**
  String get care_vaccinations;

  /// No description provided for @care_no_vaccinations.
  ///
  /// In es, this message translates to:
  /// **'No se registraron vacunas en esta atención.'**
  String get care_no_vaccinations;

  /// No description provided for @care_instructions.
  ///
  /// In es, this message translates to:
  /// **'Indicaciones de cuidado'**
  String get care_instructions;

  /// No description provided for @care_no_instructions.
  ///
  /// In es, this message translates to:
  /// **'No se registraron indicaciones en esta atención.'**
  String get care_no_instructions;

  /// No description provided for @care_view_all_count.
  ///
  /// In es, this message translates to:
  /// **'Ver todas ({p1})'**
  String care_view_all_count(int p1);

  /// No description provided for @lk_all_farms.
  ///
  /// In es, this message translates to:
  /// **'Todas las fincas'**
  String get lk_all_farms;

  /// No description provided for @lk_filter_farm.
  ///
  /// In es, this message translates to:
  /// **'Finca'**
  String get lk_filter_farm;

  /// No description provided for @care_animal.
  ///
  /// In es, this message translates to:
  /// **'Animal *'**
  String get care_animal;

  /// No description provided for @care_description_hint.
  ///
  /// In es, this message translates to:
  /// **'Describe la atención realizada'**
  String get care_description_hint;

  /// No description provided for @care_farmer.
  ///
  /// In es, this message translates to:
  /// **'Ganadero *'**
  String get care_farmer;

  /// No description provided for @care_no_farmers.
  ///
  /// In es, this message translates to:
  /// **'No hay ganaderos vinculados.'**
  String get care_no_farmers;

  /// No description provided for @care_reason_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Control general'**
  String get care_reason_hint;

  /// No description provided for @care_select_animal.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar animal'**
  String get care_select_animal;

  /// No description provided for @care_select_farmer.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar ganadero'**
  String get care_select_farmer;

  /// No description provided for @care_target_required.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el ganadero y el animal.'**
  String get care_target_required;

  /// No description provided for @fv_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Visitas programadas para tus fincas'**
  String get fv_subtitle;

  /// No description provided for @fv_empty.
  ///
  /// In es, this message translates to:
  /// **'Tus próximas visitas aparecerán aquí'**
  String get fv_empty;

  /// No description provided for @fv_type.
  ///
  /// In es, this message translates to:
  /// **'Tipo de actividad'**
  String get fv_type;

  /// No description provided for @fv_control.
  ///
  /// In es, this message translates to:
  /// **'Control'**
  String get fv_control;

  /// No description provided for @lk_my_day.
  ///
  /// In es, this message translates to:
  /// **'MI JORNADA'**
  String get lk_my_day;

  /// No description provided for @lk_home_sub.
  ///
  /// In es, this message translates to:
  /// **'Tus vínculos, en un solo lugar'**
  String get lk_home_sub;

  /// No description provided for @lk_linked_farmers.
  ///
  /// In es, this message translates to:
  /// **'ganaderos vinculados'**
  String get lk_linked_farmers;

  /// No description provided for @lk_review_invites.
  ///
  /// In es, this message translates to:
  /// **'Revísalas para empezar a colaborar'**
  String get lk_review_invites;

  /// No description provided for @lk_shortcuts.
  ///
  /// In es, this message translates to:
  /// **'Accesos rápidos'**
  String get lk_shortcuts;

  /// No description provided for @lk_upcoming_empty.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerán tus próximas visitas'**
  String get lk_upcoming_empty;

  /// No description provided for @lk_agenda_soon.
  ///
  /// In es, this message translates to:
  /// **'Agenda disponible próximamente'**
  String get lk_agenda_soon;

  /// No description provided for @lk_veterinarian_role.
  ///
  /// In es, this message translates to:
  /// **'Veterinario'**
  String get lk_veterinarian_role;

  /// No description provided for @lk_farmer_role.
  ///
  /// In es, this message translates to:
  /// **'Ganadero'**
  String get lk_farmer_role;

  /// No description provided for @acct_sub.
  ///
  /// In es, this message translates to:
  /// **'Datos y preferencias'**
  String get acct_sub;

  /// No description provided for @acct_account.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get acct_account;

  /// No description provided for @acct_plan.
  ///
  /// In es, this message translates to:
  /// **'Mi suscripción'**
  String get acct_plan;

  /// No description provided for @acct_plan_sub.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu plan y el estado de tu suscripción.'**
  String get acct_plan_sub;

  /// No description provided for @acct_edit.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get acct_edit;

  /// No description provided for @acct_edit_sub.
  ///
  /// In es, this message translates to:
  /// **'Actualiza tu foto y tus datos personales.'**
  String get acct_edit_sub;

  /// No description provided for @acct_preferences.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get acct_preferences;

  /// No description provided for @acct_notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get acct_notifications;

  /// No description provided for @acct_notifications_sub.
  ///
  /// In es, this message translates to:
  /// **'Configura los avisos que quieres recibir.'**
  String get acct_notifications_sub;

  /// No description provided for @acct_legal.
  ///
  /// In es, this message translates to:
  /// **'Ayuda y legal'**
  String get acct_legal;

  /// No description provided for @acct_help.
  ///
  /// In es, this message translates to:
  /// **'Ayuda y contacto'**
  String get acct_help;

  /// No description provided for @acct_help_sub.
  ///
  /// In es, this message translates to:
  /// **'Encuentra respuestas o comunícate con nosotros.'**
  String get acct_help_sub;

  /// No description provided for @acct_terms.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get acct_terms;

  /// No description provided for @acct_terms_sub.
  ///
  /// In es, this message translates to:
  /// **'Consulta las condiciones de uso de ANITEC.'**
  String get acct_terms_sub;

  /// No description provided for @acct_privacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get acct_privacy;

  /// No description provided for @acct_privacy_sub.
  ///
  /// In es, this message translates to:
  /// **'Conoce cómo se utiliza y protege tu información.'**
  String get acct_privacy_sub;

  /// No description provided for @acct_edit_photo.
  ///
  /// In es, this message translates to:
  /// **'Editar foto'**
  String get acct_edit_photo;

  /// No description provided for @acct_more.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get acct_more;

  /// No description provided for @lk_visits_today.
  ///
  /// In es, this message translates to:
  /// **'visitas hoy'**
  String get lk_visits_today;

  /// No description provided for @lk_agenda_today.
  ///
  /// In es, this message translates to:
  /// **'Agenda de hoy'**
  String get lk_agenda_today;

  /// No description provided for @lk_view_agenda.
  ///
  /// In es, this message translates to:
  /// **'Ver agenda'**
  String get lk_view_agenda;

  /// No description provided for @lk_today_empty.
  ///
  /// In es, this message translates to:
  /// **'Tus visitas de hoy aparecerán aquí'**
  String get lk_today_empty;

  /// No description provided for @lk_visit.
  ///
  /// In es, this message translates to:
  /// **'Visita'**
  String get lk_visit;

  /// No description provided for @lk_visit_completed.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get lk_visit_completed;

  /// No description provided for @lk_visit_cancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get lk_visit_cancelled;

  /// No description provided for @lk_visit_scheduled.
  ///
  /// In es, this message translates to:
  /// **'Programada'**
  String get lk_visit_scheduled;

  /// No description provided for @lk_action_soon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get lk_action_soon;

  /// No description provided for @lk_care_history.
  ///
  /// In es, this message translates to:
  /// **'Historial de atenciones'**
  String get lk_care_history;

  /// No description provided for @lk_care_unavailable.
  ///
  /// In es, this message translates to:
  /// **'La consulta del historial de atenciones aún no está disponible.'**
  String get lk_care_unavailable;

  /// No description provided for @lk_schedule.
  ///
  /// In es, this message translates to:
  /// **'Programar visita'**
  String get lk_schedule;

  /// No description provided for @lk_record_care.
  ///
  /// In es, this message translates to:
  /// **'Registrar atención'**
  String get lk_record_care;

  /// No description provided for @lk_vets.
  ///
  /// In es, this message translates to:
  /// **'Veterinarios'**
  String get lk_vets;

  /// No description provided for @lk_vets_sub.
  ///
  /// In es, this message translates to:
  /// **'Gestiona quién puede atender tu ganado'**
  String get lk_vets_sub;

  /// No description provided for @lk_invite.
  ///
  /// In es, this message translates to:
  /// **'Invitar veterinario'**
  String get lk_invite;

  /// No description provided for @lk_invite_sub.
  ///
  /// In es, this message translates to:
  /// **'La vinculación se activará cuando sea aceptada'**
  String get lk_invite_sub;

  /// No description provided for @lk_email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get lk_email;

  /// No description provided for @lk_email_hint.
  ///
  /// In es, this message translates to:
  /// **'veterinario@email.com'**
  String get lk_email_hint;

  /// No description provided for @lk_email_error.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo válido de hasta 150 caracteres.'**
  String get lk_email_error;

  /// No description provided for @lk_safety.
  ///
  /// In es, this message translates to:
  /// **'Enviar una invitación no concede acceso. Podrás revocarlo después de su aceptación.'**
  String get lk_safety;

  /// No description provided for @lk_send.
  ///
  /// In es, this message translates to:
  /// **'Enviar invitación'**
  String get lk_send;

  /// No description provided for @lk_linked.
  ///
  /// In es, this message translates to:
  /// **'Vinculados'**
  String get lk_linked;

  /// No description provided for @lk_remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get lk_remove;

  /// No description provided for @lk_invitations.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones'**
  String get lk_invitations;

  /// No description provided for @lk_requests.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes de vinculación'**
  String get lk_requests;

  /// No description provided for @lk_accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get lk_accept;

  /// No description provided for @lk_reject.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get lk_reject;

  /// No description provided for @lk_farmers.
  ///
  /// In es, this message translates to:
  /// **'Ganaderos'**
  String get lk_farmers;

  /// No description provided for @lk_search.
  ///
  /// In es, this message translates to:
  /// **'Buscar ganadero'**
  String get lk_search;

  /// No description provided for @lk_active.
  ///
  /// In es, this message translates to:
  /// **'Vinculación activa'**
  String get lk_active;

  /// No description provided for @lk_pending.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones pendientes'**
  String get lk_pending;

  /// No description provided for @lk_all.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get lk_all;

  /// No description provided for @lk_no_links.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay vinculaciones activas.'**
  String get lk_no_links;

  /// No description provided for @lk_no_requests.
  ///
  /// In es, this message translates to:
  /// **'No hay invitaciones pendientes.'**
  String get lk_no_requests;

  /// No description provided for @lk_farmer_sub.
  ///
  /// In es, this message translates to:
  /// **'Ganadero vinculado'**
  String get lk_farmer_sub;

  /// No description provided for @lk_counts.
  ///
  /// In es, this message translates to:
  /// **'{p1} animales · {p2} fincas'**
  String lk_counts(int p1, int p2);

  /// No description provided for @lk_farm_animals.
  ///
  /// In es, this message translates to:
  /// **'{p1} animales'**
  String lk_farm_animals(int p1);

  /// No description provided for @lk_farms.
  ///
  /// In es, this message translates to:
  /// **'Fincas'**
  String get lk_farms;

  /// No description provided for @lk_since.
  ///
  /// In es, this message translates to:
  /// **'Desde {p1}'**
  String lk_since(String p1);

  /// No description provided for @lk_date.
  ///
  /// In es, this message translates to:
  /// **'Invitación del {p1}'**
  String lk_date(String p1);

  /// No description provided for @lk_request_detail.
  ///
  /// In es, this message translates to:
  /// **'Te invita a colaborar en la atención de su ganado.'**
  String get lk_request_detail;

  /// No description provided for @lk_capacity.
  ///
  /// In es, this message translates to:
  /// **'{p1} / {p2} ganaderos vinculados'**
  String lk_capacity(int p1, int p2);

  /// No description provided for @lk_loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get lk_loading;

  /// No description provided for @lk_reload.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get lk_reload;

  /// No description provided for @lk_cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get lk_cancel;

  /// No description provided for @lk_remove_title.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar acceso al veterinario?'**
  String get lk_remove_title;

  /// No description provided for @lk_remove_info.
  ///
  /// In es, this message translates to:
  /// **'Perderá acceso a tu ganado. El historial se conserva.'**
  String get lk_remove_info;

  /// No description provided for @lk_sent.
  ///
  /// In es, this message translates to:
  /// **'Invitación registrada. La vinculación está pendiente de aceptación.'**
  String get lk_sent;

  /// No description provided for @lk_unconfirmed.
  ///
  /// In es, this message translates to:
  /// **'Invitación registrada; el envío del correo no pudo confirmarse. La vinculación aún no está activa.'**
  String get lk_unconfirmed;

  /// No description provided for @lk_accepted.
  ///
  /// In es, this message translates to:
  /// **'Invitación aceptada. Actualizando vinculaciones.'**
  String get lk_accepted;

  /// No description provided for @lk_rejected.
  ///
  /// In es, this message translates to:
  /// **'Invitación rechazada.'**
  String get lk_rejected;

  /// No description provided for @lk_revoked.
  ///
  /// In es, this message translates to:
  /// **'Acceso revocado.'**
  String get lk_revoked;

  /// No description provided for @lk_network.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar. Comprueba tu conexión.'**
  String get lk_network;

  /// No description provided for @lk_denied.
  ///
  /// In es, this message translates to:
  /// **'No tienes acceso a esta operación.'**
  String get lk_denied;

  /// No description provided for @lk_session.
  ///
  /// In es, this message translates to:
  /// **'La sesión no está disponible. Vuelve a iniciar sesión.'**
  String get lk_session;

  /// No description provided for @lk_duplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una invitación pendiente o una vinculación activa. Actualiza antes de continuar.'**
  String get lk_duplicate;

  /// No description provided for @lk_limit.
  ///
  /// In es, this message translates to:
  /// **'Se alcanzó el límite de vinculaciones del plan.'**
  String get lk_limit;

  /// No description provided for @lk_recipient.
  ///
  /// In es, this message translates to:
  /// **'No se puede invitar al destinatario indicado. Comprueba el correo con el veterinario.'**
  String get lk_recipient;

  /// No description provided for @lk_conflict.
  ///
  /// In es, this message translates to:
  /// **'La invitación cambió o venció. Actualiza para consultar su estado.'**
  String get lk_conflict;

  /// No description provided for @lk_not_found.
  ///
  /// In es, this message translates to:
  /// **'El recurso ya no está disponible. Actualiza la lista.'**
  String get lk_not_found;

  /// No description provided for @lk_retry_after.
  ///
  /// In es, this message translates to:
  /// **'Demasiadas solicitudes. Espera antes de volver a intentarlo.'**
  String get lk_retry_after;

  /// No description provided for @lk_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación. Actualiza para comprobar el estado.'**
  String get lk_error;

  /// No description provided for @lk_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar el resultado. Consulta el estado antes de otra operación; no se repetirá automáticamente.'**
  String get lk_uncertain;

  /// No description provided for @lk_ack.
  ///
  /// In es, this message translates to:
  /// **'Ya consulté el estado; permitir otra operación'**
  String get lk_ack;

  /// No description provided for @lk_no_match.
  ///
  /// In es, this message translates to:
  /// **'No hay coincidencias.'**
  String get lk_no_match;

  /// No description provided for @lk_no_farms.
  ///
  /// In es, this message translates to:
  /// **'No hay fincas disponibles en esta consulta.'**
  String get lk_no_farms;

  /// No description provided for @lk_detail_lost.
  ///
  /// In es, this message translates to:
  /// **'El ganadero ya no figura en las vinculaciones disponibles.'**
  String get lk_detail_lost;

  /// No description provided for @lk_new_invite.
  ///
  /// In es, this message translates to:
  /// **'Preparar otra invitación'**
  String get lk_new_invite;

  /// No description provided for @lk_home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get lk_home;

  /// No description provided for @lk_profile.
  ///
  /// In es, this message translates to:
  /// **'Mi cuenta'**
  String get lk_profile;

  /// No description provided for @lk_agenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get lk_agenda;

  /// No description provided for @lk_clinical_later.
  ///
  /// In es, this message translates to:
  /// **'La atención clínica estará disponible en una siguiente fase.'**
  String get lk_clinical_later;

  /// No description provided for @lk_sent_receipt.
  ///
  /// In es, this message translates to:
  /// **'Última invitación confirmada en esta sesión'**
  String get lk_sent_receipt;

  /// No description provided for @lk_pending_status.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aceptación'**
  String get lk_pending_status;

  /// No description provided for @lk_logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get lk_logout;

  /// No description provided for @lk_outgoing_unavailable.
  ///
  /// In es, this message translates to:
  /// **'Las invitaciones enviadas no se pueden consultar desde esta pantalla.'**
  String get lk_outgoing_unavailable;

  /// No description provided for @lk_capacity_label.
  ///
  /// In es, this message translates to:
  /// **'Capacidad del plan: {p1} / {p2} ganaderos'**
  String lk_capacity_label(int p1, int p2);

  /// No description provided for @lk_access_active.
  ///
  /// In es, this message translates to:
  /// **'Acceso activo'**
  String get lk_access_active;

  /// No description provided for @lk_establishment.
  ///
  /// In es, this message translates to:
  /// **'Predio o establecimiento'**
  String get lk_establishment;

  /// No description provided for @lk_view_animals.
  ///
  /// In es, this message translates to:
  /// **'Ver animales'**
  String get lk_view_animals;

  /// No description provided for @lk_their_animals.
  ///
  /// In es, this message translates to:
  /// **'Sus animales'**
  String get lk_their_animals;

  /// No description provided for @lk_no_animals.
  ///
  /// In es, this message translates to:
  /// **'No hay animales que coincidan con esta consulta.'**
  String get lk_no_animals;

  /// No description provided for @lk_all_species.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get lk_all_species;

  /// No description provided for @lk_animals.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} animal} other{{p1} animales}}'**
  String lk_animals(int p1);

  /// No description provided for @lk_farm_count.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} finca} other{{p1} fincas}}'**
  String lk_farm_count(int p1);

  /// No description provided for @lk_link_count.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} vinculado} other{{p1} vinculados}}'**
  String lk_link_count(int p1);

  /// No description provided for @lk_pending_count.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} invitación pendiente} other{{p1} invitaciones pendientes}}'**
  String lk_pending_count(int p1);

  /// No description provided for @ls_active_global_count.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} animal activo - Todas las fincas} other{{p1} animales activos - Todas las fincas}}'**
  String ls_active_global_count(int p1);

  /// No description provided for @ls_active_farm_count.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} animal activo - Esta finca} other{{p1} animales activos - Esta finca}}'**
  String ls_active_farm_count(int p1);

  /// No description provided for @ls_result_count.
  ///
  /// In es, this message translates to:
  /// **'{p1, plural, one{{p1} resultado} other{{p1} resultados}}'**
  String ls_result_count(int p1);

  /// No description provided for @ls_inventory.
  ///
  /// In es, this message translates to:
  /// **'Mi ganado'**
  String get ls_inventory;

  /// No description provided for @ls_future.
  ///
  /// In es, this message translates to:
  /// **'Funciones clínicas y vínculos pendientes de integración.'**
  String get ls_future;

  /// No description provided for @ls_pending.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get ls_pending;

  /// No description provided for @ls_capacity.
  ///
  /// In es, this message translates to:
  /// **'Activos: {p1} / {p2} - Cupos disponibles: {p3}'**
  String ls_capacity(int p1, int p2, int p3);

  /// No description provided for @ls_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar. Intenta recargar.'**
  String get ls_error;

  /// No description provided for @ls_stale.
  ///
  /// In es, this message translates to:
  /// **'Datos anteriores; actualización sin confirmar.'**
  String get ls_stale;

  /// No description provided for @ls_all.
  ///
  /// In es, this message translates to:
  /// **'Todos los estados'**
  String get ls_all;

  /// No description provided for @ls_active.
  ///
  /// In es, this message translates to:
  /// **'Activos'**
  String get ls_active;

  /// No description provided for @ls_inactive.
  ///
  /// In es, this message translates to:
  /// **'Inactivos'**
  String get ls_inactive;

  /// No description provided for @ls_sold.
  ///
  /// In es, this message translates to:
  /// **'Vendidos'**
  String get ls_sold;

  /// No description provided for @ls_dead.
  ///
  /// In es, this message translates to:
  /// **'Fallecidos'**
  String get ls_dead;

  /// No description provided for @ls_refresh.
  ///
  /// In es, this message translates to:
  /// **'Recargar'**
  String get ls_refresh;

  /// No description provided for @ls_search.
  ///
  /// In es, this message translates to:
  /// **'Buscar por código o nombre'**
  String get ls_search;

  /// No description provided for @ls_all_farms.
  ///
  /// In es, this message translates to:
  /// **'Todas mis fincas'**
  String get ls_all_farms;

  /// No description provided for @ls_all_species.
  ///
  /// In es, this message translates to:
  /// **'Todas las especies'**
  String get ls_all_species;

  /// No description provided for @ls_farms.
  ///
  /// In es, this message translates to:
  /// **'Mis fincas'**
  String get ls_farms;

  /// No description provided for @ls_no_farms.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes fincas. Agrega una finca.'**
  String get ls_no_farms;

  /// No description provided for @ls_no_location.
  ///
  /// In es, this message translates to:
  /// **'Ubicación no registrada'**
  String get ls_no_location;

  /// No description provided for @ls_no_species.
  ///
  /// In es, this message translates to:
  /// **'El catálogo de especies está vacío.'**
  String get ls_no_species;

  /// No description provided for @ls_no_results.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get ls_no_results;

  /// No description provided for @ls_no_animals.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay animales activos'**
  String get ls_no_animals;

  /// No description provided for @ls_animals_pending.
  ///
  /// In es, this message translates to:
  /// **'Registro y ficha de animales disponibles en un lote posterior.'**
  String get ls_animals_pending;

  /// No description provided for @ls_add_farm.
  ///
  /// In es, this message translates to:
  /// **'Agregar finca'**
  String get ls_add_farm;

  /// No description provided for @ls_close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get ls_close;

  /// No description provided for @ls_name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get ls_name;

  /// No description provided for @ls_location.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get ls_location;

  /// No description provided for @ls_uncertain.
  ///
  /// In es, this message translates to:
  /// **'Resultado sin confirmar. Cierra y recarga las fincas antes de intentar de nuevo.'**
  String get ls_uncertain;

  /// No description provided for @ls_form_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar. Revisa los campos y vuelve a intentarlo.'**
  String get ls_form_error;

  /// No description provided for @ls_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get ls_save;

  /// No description provided for @ls_cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get ls_cancel;

  /// No description provided for @ls_selected_farm.
  ///
  /// In es, this message translates to:
  /// **'Finca seleccionada'**
  String get ls_selected_farm;

  /// No description provided for @ls_my_farm.
  ///
  /// In es, this message translates to:
  /// **'MI FINCA'**
  String get ls_my_farm;

  /// No description provided for @ls_greeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {p1}'**
  String ls_greeting(String p1);

  /// No description provided for @ls_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa las novedades de tu ganado'**
  String get ls_subtitle;

  /// No description provided for @ls_avatar.
  ///
  /// In es, this message translates to:
  /// **'Imagen de perfil de referencia'**
  String get ls_avatar;

  /// No description provided for @ls_tab_home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get ls_tab_home;

  /// No description provided for @ls_tab_cattle.
  ///
  /// In es, this message translates to:
  /// **'Ganado'**
  String get ls_tab_cattle;

  /// No description provided for @ls_tab_vets.
  ///
  /// In es, this message translates to:
  /// **'Veterinarios'**
  String get ls_tab_vets;

  /// No description provided for @ls_tab_profile.
  ///
  /// In es, this message translates to:
  /// **'Mi cuenta'**
  String get ls_tab_profile;

  /// No description provided for @ls_register_animal.
  ///
  /// In es, this message translates to:
  /// **'Registrar animal'**
  String get ls_register_animal;

  /// No description provided for @ls_loading.
  ///
  /// In es, this message translates to:
  /// **'Consultando datos…'**
  String get ls_loading;

  /// No description provided for @ls_loading_inventory.
  ///
  /// In es, this message translates to:
  /// **'Consultando inventario…'**
  String get ls_loading_inventory;

  /// No description provided for @ls_saving.
  ///
  /// In es, this message translates to:
  /// **'Guardando finca…'**
  String get ls_saving;

  /// No description provided for @ls_capacity_compact.
  ///
  /// In es, this message translates to:
  /// **'Capacidad global {p1}/{p2} - Cupos libres: {p3}'**
  String ls_capacity_compact(int p1, int p2, int p3);

  /// No description provided for @ls_metric_active.
  ///
  /// In es, this message translates to:
  /// **'animales activos'**
  String get ls_metric_active;

  /// No description provided for @ls_metric_remaining.
  ///
  /// In es, this message translates to:
  /// **'cupos disponibles'**
  String get ls_metric_remaining;

  /// No description provided for @ls_quick_actions.
  ///
  /// In es, this message translates to:
  /// **'Accesos rápidos'**
  String get ls_quick_actions;

  /// No description provided for @ls_open_inventory.
  ///
  /// In es, this message translates to:
  /// **'Ver inventario'**
  String get ls_open_inventory;

  /// No description provided for @ls_empty_search_hint.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otro código, nombre o filtro.'**
  String get ls_empty_search_hint;

  /// No description provided for @ls_empty_inventory_hint.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás los animales de este ámbito.'**
  String get ls_empty_inventory_hint;

  /// No description provided for @ls_clear_filters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get ls_clear_filters;

  /// No description provided for @ls_farm_hint.
  ///
  /// In es, this message translates to:
  /// **'Organiza tu inventario por finca. La ubicación es opcional.'**
  String get ls_farm_hint;

  /// No description provided for @ls_name_help.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio - Máximo 150 caracteres'**
  String get ls_name_help;

  /// No description provided for @ls_location_help.
  ///
  /// In es, this message translates to:
  /// **'Opcional - Máximo 255 caracteres'**
  String get ls_location_help;

  /// No description provided for @ls_name_error.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre de 1 a 150 caracteres.'**
  String get ls_name_error;

  /// No description provided for @ls_location_error.
  ///
  /// In es, this message translates to:
  /// **'La ubicación admite hasta 255 caracteres.'**
  String get ls_location_error;

  /// No description provided for @ls_badge_active.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get ls_badge_active;

  /// No description provided for @ls_badge_inactive.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get ls_badge_inactive;

  /// No description provided for @ls_badge_sold.
  ///
  /// In es, this message translates to:
  /// **'Vendido'**
  String get ls_badge_sold;

  /// No description provided for @ls_badge_dead.
  ///
  /// In es, this message translates to:
  /// **'Fallecido'**
  String get ls_badge_dead;

  /// No description provided for @ls_register_short.
  ///
  /// In es, this message translates to:
  /// **'Registrar animal'**
  String get ls_register_short;

  /// No description provided for @ls_coming_soon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get ls_coming_soon;

  /// No description provided for @ls_partial_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar parte de la información.'**
  String get ls_partial_error;

  /// No description provided for @ls_capacity_error.
  ///
  /// In es, this message translates to:
  /// **'Capacidad sin actualizar.'**
  String get ls_capacity_error;

  /// No description provided for @ls_farms_error.
  ///
  /// In es, this message translates to:
  /// **'Lista de fincas sin actualizar.'**
  String get ls_farms_error;

  /// No description provided for @ls_species_error.
  ///
  /// In es, this message translates to:
  /// **'Especies sin actualizar.'**
  String get ls_species_error;

  /// No description provided for @ls_farm_error.
  ///
  /// In es, this message translates to:
  /// **'Detalle de la finca sin actualizar.'**
  String get ls_farm_error;

  /// No description provided for @ls_inventory_error.
  ///
  /// In es, this message translates to:
  /// **'Inventario sin actualizar.'**
  String get ls_inventory_error;

  /// No description provided for @ls_retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get ls_retry;

  /// No description provided for @ls_invite_vet.
  ///
  /// In es, this message translates to:
  /// **'Invitar veterinario'**
  String get ls_invite_vet;

  /// No description provided for @ls_upcoming_visits.
  ///
  /// In es, this message translates to:
  /// **'Próximas visitas'**
  String get ls_upcoming_visits;

  /// No description provided for @ls_view_visits.
  ///
  /// In es, this message translates to:
  /// **'Ver visitas'**
  String get ls_view_visits;

  /// No description provided for @ls_visits_neutral.
  ///
  /// In es, this message translates to:
  /// **'Las visitas para ganaderos aún no están disponibles.'**
  String get ls_visits_neutral;

  /// No description provided for @ls_recent_indications.
  ///
  /// In es, this message translates to:
  /// **'Indicaciones recientes'**
  String get ls_recent_indications;

  /// No description provided for @ls_indications_neutral.
  ///
  /// In es, this message translates to:
  /// **'Tus indicaciones aparecerán aquí'**
  String get ls_indications_neutral;

  /// No description provided for @ls_available_later.
  ///
  /// In es, this message translates to:
  /// **'Disponible próximamente.'**
  String get ls_available_later;

  /// No description provided for @obs_title.
  ///
  /// In es, this message translates to:
  /// **'Observaciones'**
  String get obs_title;

  /// No description provided for @obs_add.
  ///
  /// In es, this message translates to:
  /// **'Agregar observación'**
  String get obs_add;

  /// No description provided for @obs_all.
  ///
  /// In es, this message translates to:
  /// **'Ver todas ({p1})'**
  String obs_all(int p1);

  /// No description provided for @obs_hint.
  ///
  /// In es, this message translates to:
  /// **'Anota cambios que notes en el comportamiento o estado del animal'**
  String get obs_hint;

  /// No description provided for @obs_info.
  ///
  /// In es, this message translates to:
  /// **'Describe lo que has notado en tu animal. Esta nota quedará en su ficha.'**
  String get obs_info;

  /// No description provided for @obs_label.
  ///
  /// In es, this message translates to:
  /// **'Observación *'**
  String get obs_label;

  /// No description provided for @obs_invalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe una observación con contenido.'**
  String get obs_invalid;

  /// No description provided for @obs_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar observación'**
  String get obs_save;

  /// No description provided for @obs_empty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay observaciones.'**
  String get obs_empty;

  /// No description provided for @obs_read_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las observaciones.'**
  String get obs_read_error;

  /// No description provided for @obs_save_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la observación.'**
  String get obs_save_error;

  /// No description provided for @obs_uncertain.
  ///
  /// In es, this message translates to:
  /// **'Registro sin confirmar. Consulta las observaciones antes de decidir otro intento. No se reenviará automáticamente.'**
  String get obs_uncertain;

  /// No description provided for @obs_check.
  ///
  /// In es, this message translates to:
  /// **'Consultar observaciones'**
  String get obs_check;

  /// No description provided for @obs_allow.
  ///
  /// In es, this message translates to:
  /// **'Ya revisé la lista: permitir un nuevo intento manual'**
  String get obs_allow;

  /// No description provided for @obs_saving.
  ///
  /// In es, this message translates to:
  /// **'Guardando observación&#8230;'**
  String get obs_saving;

  /// No description provided for @obs_placeholder.
  ///
  /// In es, this message translates to:
  /// **'Escribe aquí tu observación&#8230;'**
  String get obs_placeholder;

  /// No description provided for @obs_all_unknown.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get obs_all_unknown;

  /// No description provided for @reg_password_bytes.
  ///
  /// In es, this message translates to:
  /// **'La contraseña nueva debe ocupar como máximo 72 bytes UTF-8. No se recorta.'**
  String get reg_password_bytes;

  /// No description provided for @reg_password_complexity.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres, mayúscula, minúscula, número y símbolo.'**
  String get reg_password_complexity;

  /// No description provided for @reg_confirmation_error.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get reg_confirmation_error;

  /// No description provided for @reg_terms_error.
  ///
  /// In es, this message translates to:
  /// **'Debes aceptar los términos para continuar.'**
  String get reg_terms_error;

  /// No description provided for @reg_otp_error.
  ///
  /// In es, this message translates to:
  /// **'Introduce exactamente seis dígitos del 0 al 9.'**
  String get reg_otp_error;

  /// No description provided for @reg_context_error.
  ///
  /// In es, this message translates to:
  /// **'Revisa la contraseña (máximo 256 caracteres).'**
  String get reg_context_error;

  /// No description provided for @reg_fields_error.
  ///
  /// In es, this message translates to:
  /// **'Revisa nombre, apellidos, correo y campos indicados.'**
  String get reg_fields_error;

  /// No description provided for @reg_existing.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese correo. Usa login o continúa la verificación desde login.'**
  String get reg_existing;

  /// No description provided for @reg_expired.
  ///
  /// In es, this message translates to:
  /// **'El código venció. Solicita otro cuando esté disponible.'**
  String get reg_expired;

  /// No description provided for @reg_attempts.
  ///
  /// In es, this message translates to:
  /// **'Este código ya no es utilizable. Solicita otro cuando esté disponible.'**
  String get reg_attempts;

  /// No description provided for @reg_invalid_code.
  ///
  /// In es, this message translates to:
  /// **'No se pudo verificar el código. Comprueba los seis dígitos.'**
  String get reg_invalid_code;

  /// No description provided for @reg_wait.
  ///
  /// In es, this message translates to:
  /// **'Espera un momento para volver a intentarlo.'**
  String get reg_wait;

  /// No description provided for @reg_not_pending.
  ///
  /// In es, this message translates to:
  /// **'No se pudo continuar la verificación. Puedes volver a login.'**
  String get reg_not_pending;

  /// No description provided for @reg_unavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar la solicitud de correo. No se confirmó la operación.'**
  String get reg_unavailable;

  /// No description provided for @reg_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar el resultado. No reintentes automáticamente; puedes continuar desde login.'**
  String get reg_uncertain;

  /// No description provided for @reg_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la solicitud.'**
  String get reg_error;

  /// No description provided for @reg_pending.
  ///
  /// In es, this message translates to:
  /// **'Entrega del correo sin confirmar.'**
  String get reg_pending;

  /// No description provided for @reg_generic_resend.
  ///
  /// In es, this message translates to:
  /// **'Solicitud recibida; no se confirmó un código nuevo.'**
  String get reg_generic_resend;

  /// No description provided for @reg_authorized_resend.
  ///
  /// In es, this message translates to:
  /// **'Reenvío solicitado. Entrega sin confirmar.'**
  String get reg_authorized_resend;

  /// No description provided for @reg_change_notice.
  ///
  /// In es, this message translates to:
  /// **'Usa otro correo para un nuevo registro. La cuenta anterior no se modifica ni se elimina.'**
  String get reg_change_notice;

  /// No description provided for @reg_remaining.
  ///
  /// In es, this message translates to:
  /// **'Reenvíos disponibles según el servidor: {p1}'**
  String reg_remaining(int p1);

  /// No description provided for @reg_wait_seconds.
  ///
  /// In es, this message translates to:
  /// **'Reenviar en {p1} s'**
  String reg_wait_seconds(int p1);

  /// No description provided for @reg_names.
  ///
  /// In es, this message translates to:
  /// **'Nombres'**
  String get reg_names;

  /// No description provided for @reg_last_names.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get reg_last_names;

  /// No description provided for @reg_email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get reg_email;

  /// No description provided for @reg_password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get reg_password;

  /// No description provided for @reg_confirmation.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get reg_confirmation;

  /// No description provided for @reg_terms.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get reg_terms;

  /// No description provided for @reg_create.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get reg_create;

  /// No description provided for @reg_login.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get reg_login;

  /// No description provided for @reg_login_prompt.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes una cuenta? '**
  String get reg_login_prompt;

  /// No description provided for @reg_rancher.
  ///
  /// In es, this message translates to:
  /// **'Ganadero'**
  String get reg_rancher;

  /// No description provided for @reg_vet.
  ///
  /// In es, this message translates to:
  /// **'Veterinario'**
  String get reg_vet;

  /// No description provided for @reg_code_prompt.
  ///
  /// In es, this message translates to:
  /// **'Introduce el código de verificación para'**
  String get reg_code_prompt;

  /// No description provided for @reg_expiry.
  ///
  /// In es, this message translates to:
  /// **'Válido 10 minutos desde la emisión.'**
  String get reg_expiry;

  /// No description provided for @reg_verify_title.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu\ncorreo'**
  String get reg_verify_title;

  /// No description provided for @reg_verify.
  ///
  /// In es, this message translates to:
  /// **'Verificar correo'**
  String get reg_verify;

  /// No description provided for @reg_no_code.
  ///
  /// In es, this message translates to:
  /// **'¿No recibiste el código? '**
  String get reg_no_code;

  /// No description provided for @reg_resend.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código'**
  String get reg_resend;

  /// No description provided for @reg_change.
  ///
  /// In es, this message translates to:
  /// **'Usar otro correo'**
  String get reg_change;

  /// No description provided for @reg_illustration.
  ///
  /// In es, this message translates to:
  /// **'Mano sosteniendo una llave'**
  String get reg_illustration;

  /// No description provided for @welcome_heading.
  ///
  /// In es, this message translates to:
  /// **'Gestiona el bienestar de tus animales'**
  String get welcome_heading;

  /// No description provided for @welcome_description.
  ///
  /// In es, this message translates to:
  /// **'Organiza tu ganado, vinculaciones y atenciones veterinarias desde un solo lugar.'**
  String get welcome_description;

  /// No description provided for @welcome_sign_in.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get welcome_sign_in;

  /// No description provided for @welcome_register.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get welcome_register;

  /// No description provided for @reg_verified.
  ///
  /// In es, this message translates to:
  /// **'Correo verificado. Inicia sesión para continuar.'**
  String get reg_verified;

  /// No description provided for @reg_continue.
  ///
  /// In es, this message translates to:
  /// **'Continuar verificación'**
  String get reg_continue;

  /// No description provided for @reg_title.
  ///
  /// In es, this message translates to:
  /// **'¡Únete a\nANITEC!'**
  String get reg_title;

  /// No description provided for @reg_otp_label.
  ///
  /// In es, this message translates to:
  /// **'Código de verificación, seis dígitos'**
  String get reg_otp_label;

  /// No description provided for @reg_resend_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Confirmar reenvío'**
  String get reg_resend_dialog_title;

  /// No description provided for @reg_resend_dialog_copy.
  ///
  /// In es, this message translates to:
  /// **'Introduce la contraseña de esta cuenta para solicitar otro código.'**
  String get reg_resend_dialog_copy;

  /// No description provided for @reg_cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get reg_cancel;

  /// No description provided for @auth_title.
  ///
  /// In es, this message translates to:
  /// **'Iniciar\nSesión'**
  String get auth_title;

  /// No description provided for @auth_illustration.
  ///
  /// In es, this message translates to:
  /// **'Mano sosteniendo celular'**
  String get auth_illustration;

  /// No description provided for @auth_email.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get auth_email;

  /// No description provided for @auth_email_hint.
  ///
  /// In es, this message translates to:
  /// **'tucorreo@ejemplo.com'**
  String get auth_email_hint;

  /// No description provided for @auth_password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get auth_password;

  /// No description provided for @auth_toggle_password.
  ///
  /// In es, this message translates to:
  /// **'Mostrar u ocultar contraseña'**
  String get auth_toggle_password;

  /// No description provided for @auth_forgot.
  ///
  /// In es, this message translates to:
  /// **'Olvidé mi contraseña'**
  String get auth_forgot;

  /// No description provided for @auth_remember.
  ///
  /// In es, this message translates to:
  /// **'Mantener mi sesión iniciada'**
  String get auth_remember;

  /// No description provided for @auth_access.
  ///
  /// In es, this message translates to:
  /// **'Acceder'**
  String get auth_access;

  /// No description provided for @auth_loading.
  ///
  /// In es, this message translates to:
  /// **'Conectando…'**
  String get auth_loading;

  /// No description provided for @auth_signup_prompt.
  ///
  /// In es, this message translates to:
  /// **'\"¿No tienes una cuenta? \"'**
  String get auth_signup_prompt;

  /// No description provided for @auth_signup.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get auth_signup;

  /// No description provided for @auth_credentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos, o cuenta no habilitada.'**
  String get auth_credentials;

  /// No description provided for @auth_relogin.
  ///
  /// In es, this message translates to:
  /// **'La sesión ya no es válida. Inicia sesión nuevamente.'**
  String get auth_relogin;

  /// No description provided for @auth_forbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes autorización para esta operación.'**
  String get auth_forbidden;

  /// No description provided for @auth_network.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar. No se ha confirmado la autorización. Puedes reintentar.'**
  String get auth_network;

  /// No description provided for @auth_storage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo proteger o limpiar la sesión. Revisa el almacenamiento del dispositivo.'**
  String get auth_storage;

  /// No description provided for @auth_invalid_response.
  ///
  /// In es, this message translates to:
  /// **'Respuesta de autenticación inválida.'**
  String get auth_invalid_response;

  /// No description provided for @auth_server.
  ///
  /// In es, this message translates to:
  /// **'El servicio no está disponible. Intenta más tarde.'**
  String get auth_server;

  /// No description provided for @auth_demo.
  ///
  /// In es, this message translates to:
  /// **'Funciones de negocio: demostración sin integración.'**
  String get auth_demo;

  /// No description provided for @auth_demo_register.
  ///
  /// In es, this message translates to:
  /// **'Registro y verificación son demostraciones. Debes iniciar sesión con una cuenta habilitada.'**
  String get auth_demo_register;

  /// No description provided for @auth_recovery.
  ///
  /// In es, this message translates to:
  /// **'Recuperación no disponible en esta fase.'**
  String get auth_recovery;

  /// No description provided for @auth_logout_ok.
  ///
  /// In es, this message translates to:
  /// **'Sesión cerrada y revocada en el servidor.'**
  String get auth_logout_ok;

  /// No description provided for @auth_logout_failed.
  ///
  /// In es, this message translates to:
  /// **'Sesión cerrada localmente; no se pudo confirmar la revocación remota.'**
  String get auth_logout_failed;

  /// No description provided for @auth_restore.
  ///
  /// In es, this message translates to:
  /// **'Reintentar restauración'**
  String get auth_restore;

  /// No description provided for @auth_logout_incomplete.
  ///
  /// In es, this message translates to:
  /// **'No pudimos completar el cierre de sesión. Reintenta antes de cerrar la aplicación.'**
  String get auth_logout_incomplete;

  /// No description provided for @auth_logout_remote_only.
  ///
  /// In es, this message translates to:
  /// **'Cierre confirmado en servidor; limpieza local incompleta. Reintenta.'**
  String get auth_logout_remote_only;

  /// No description provided for @auth_retry_logout.
  ///
  /// In es, this message translates to:
  /// **'Reintentar cierre de sesión'**
  String get auth_retry_logout;

  /// No description provided for @cl_treatment_title.
  ///
  /// In es, this message translates to:
  /// **'Tratamiento Realizado'**
  String get cl_treatment_title;

  /// No description provided for @cl_vaccine_title.
  ///
  /// In es, this message translates to:
  /// **'Vacuna Aplicada'**
  String get cl_vaccine_title;

  /// No description provided for @cl_care_title.
  ///
  /// In es, this message translates to:
  /// **'Agregar Cuidado'**
  String get cl_care_title;

  /// No description provided for @cl_add_treatment.
  ///
  /// In es, this message translates to:
  /// **'Agregar tratamiento'**
  String get cl_add_treatment;

  /// No description provided for @cl_add_vaccine.
  ///
  /// In es, this message translates to:
  /// **'Agregar vacuna'**
  String get cl_add_vaccine;

  /// No description provided for @cl_add_care.
  ///
  /// In es, this message translates to:
  /// **'Agregar cuidado'**
  String get cl_add_care;

  /// No description provided for @cl_draft_heading.
  ///
  /// In es, this message translates to:
  /// **'Describe los cuidados que deberá seguir el ganadero'**
  String get cl_draft_heading;

  /// No description provided for @cl_form_notice.
  ///
  /// In es, this message translates to:
  /// **'Siempre es importante detallar el caso a los ganaderos.'**
  String get cl_form_notice;

  /// No description provided for @cl_treatment_name.
  ///
  /// In es, this message translates to:
  /// **'Nombre del tratamiento o procedimiento'**
  String get cl_treatment_name;

  /// No description provided for @cl_treatment_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Limpieza de la herida'**
  String get cl_treatment_hint;

  /// No description provided for @cl_treatment_date.
  ///
  /// In es, this message translates to:
  /// **'Fecha de realización'**
  String get cl_treatment_date;

  /// No description provided for @cl_treatment_detail.
  ///
  /// In es, this message translates to:
  /// **'Detalle de lo realizado'**
  String get cl_treatment_detail;

  /// No description provided for @cl_treatment_detail_hint.
  ///
  /// In es, this message translates to:
  /// **'Describe qué se hizo durante el tratamiento'**
  String get cl_treatment_detail_hint;

  /// No description provided for @cl_vaccine_name.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la vacuna'**
  String get cl_vaccine_name;

  /// No description provided for @cl_vaccine_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Vacuna antirrábica'**
  String get cl_vaccine_hint;

  /// No description provided for @cl_vaccine_date.
  ///
  /// In es, this message translates to:
  /// **'Fecha de aplicación'**
  String get cl_vaccine_date;

  /// No description provided for @cl_vaccine_notes.
  ///
  /// In es, this message translates to:
  /// **'Observaciones (opcional)'**
  String get cl_vaccine_notes;

  /// No description provided for @cl_vaccine_notes_hint.
  ///
  /// In es, this message translates to:
  /// **'Añade detalles sobre la aplicación'**
  String get cl_vaccine_notes_hint;

  /// No description provided for @cl_care_content.
  ///
  /// In es, this message translates to:
  /// **'Indicación de cuidado'**
  String get cl_care_content;

  /// No description provided for @cl_care_hint.
  ///
  /// In es, this message translates to:
  /// **'Escribe una indicación concreta para el ganadero'**
  String get cl_care_hint;

  /// No description provided for @cl_date_hint.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha'**
  String get cl_date_hint;

  /// No description provided for @cl_treatment_detail_error.
  ///
  /// In es, this message translates to:
  /// **'Describe el tratamiento realizado.'**
  String get cl_treatment_detail_error;

  /// No description provided for @cl_care_content_error.
  ///
  /// In es, this message translates to:
  /// **'Escribe una indicación de hasta 4000 caracteres.'**
  String get cl_care_content_error;

  /// No description provided for @cl_care_limit.
  ///
  /// In es, this message translates to:
  /// **'Puedes añadir hasta {p1} cuidados por atención.'**
  String cl_care_limit(int p1);

  /// No description provided for @cl_edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get cl_edit;

  /// No description provided for @cl_remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get cl_remove;

  /// No description provided for @cl_add.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get cl_add;

  /// No description provided for @cl_plus_add.
  ///
  /// In es, this message translates to:
  /// **'+ Agregar'**
  String get cl_plus_add;

  /// No description provided for @cl_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get cl_save;

  /// No description provided for @cl_view_items.
  ///
  /// In es, this message translates to:
  /// **'Ver indicaciones de cuidado'**
  String get cl_view_items;

  /// No description provided for @cl_care_list.
  ///
  /// In es, this message translates to:
  /// **'Cuidados indicados'**
  String get cl_care_list;

  /// No description provided for @cl_read_only.
  ///
  /// In es, this message translates to:
  /// **'Indicaciones registradas por el profesional veterinario. Puedes consultarlas aquí.'**
  String get cl_read_only;

  /// No description provided for @cl_staging_unavailable.
  ///
  /// In es, this message translates to:
  /// **'Tratamientos, vacunas y cuidados aún no están disponibles en este entorno. Puedes registrar la atención básica.'**
  String get cl_staging_unavailable;

  /// No description provided for @cl_item_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar el guardado. Consulta la lista actualizada antes de realizar otro intento.'**
  String get cl_item_uncertain;

  /// No description provided for @cl_reconcile.
  ///
  /// In es, this message translates to:
  /// **'Consultar historial del animal'**
  String get cl_reconcile;

  /// No description provided for @calendar_previous.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get calendar_previous;

  /// No description provided for @calendar_next.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get calendar_next;

  /// No description provided for @calendar_today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get calendar_today;

  /// No description provided for @care_date_help.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el {p1} o una fecha anterior.'**
  String care_date_help(String p1);

  /// No description provided for @care_date_required.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la fecha de atención.'**
  String get care_date_required;

  /// No description provided for @care_date_invalid.
  ///
  /// In es, this message translates to:
  /// **'La fecha de atención no es válida.'**
  String get care_date_invalid;

  /// No description provided for @care_date_future.
  ///
  /// In es, this message translates to:
  /// **'La fecha de atención no puede ser futura.'**
  String get care_date_future;

  /// No description provided for @care_title_required.
  ///
  /// In es, this message translates to:
  /// **'El motivo es obligatorio.'**
  String get care_title_required;

  /// No description provided for @care_title_limit.
  ///
  /// In es, this message translates to:
  /// **'El motivo admite hasta 150 caracteres.'**
  String get care_title_limit;

  /// No description provided for @care_title_rejected.
  ///
  /// In es, this message translates to:
  /// **'Revisa el motivo de la atención.'**
  String get care_title_rejected;

  /// No description provided for @care_description_required.
  ///
  /// In es, this message translates to:
  /// **'La descripción es obligatoria.'**
  String get care_description_required;

  /// No description provided for @care_server_date.
  ///
  /// In es, this message translates to:
  /// **'El servidor rechazó una fecha clínica. Revisa las fechas de la atención, tratamientos y vacunas.'**
  String get care_server_date;

  /// No description provided for @care_server_validation.
  ///
  /// In es, this message translates to:
  /// **'El servidor rechazó algunos datos de la atención. Revisa los campos antes de guardar.'**
  String get care_server_validation;

  /// No description provided for @care_save_network.
  ///
  /// In es, this message translates to:
  /// **'Se perdió la conexión al intentar guardar.'**
  String get care_save_network;

  /// No description provided for @cl_name_required.
  ///
  /// In es, this message translates to:
  /// **'El nombre es obligatorio.'**
  String get cl_name_required;

  /// No description provided for @cl_treatment_date_error.
  ///
  /// In es, this message translates to:
  /// **'La fecha del tratamiento no es válida. Elige una fecha permitida.'**
  String get cl_treatment_date_error;

  /// No description provided for @cl_vaccine_date_error.
  ///
  /// In es, this message translates to:
  /// **'La fecha de aplicación de la vacuna no es válida. Elige una fecha permitida.'**
  String get cl_vaccine_date_error;

  /// No description provided for @cl_component_rejected.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos de este elemento.'**
  String get cl_component_rejected;

  /// No description provided for @cl_text_rejected.
  ///
  /// In es, this message translates to:
  /// **'El cambio supera el máximo de {p1} caracteres. Se conservó el texto anterior.'**
  String cl_text_rejected(int p1);

  /// No description provided for @cl_text_over_limit.
  ///
  /// In es, this message translates to:
  /// **'Reduce el texto a {p1} caracteres para guardar.'**
  String cl_text_over_limit(int p1);

  /// No description provided for @cl_text_interface_limit.
  ///
  /// In es, this message translates to:
  /// **'Límite de la app'**
  String get cl_text_interface_limit;

  /// No description provided for @cl_text_count.
  ///
  /// In es, this message translates to:
  /// **'{p1}/{p2}'**
  String cl_text_count(int p1, int p2);

  /// No description provided for @cl_text_count_accessible.
  ///
  /// In es, this message translates to:
  /// **'{p1} de {p2} caracteres'**
  String cl_text_count_accessible(int p1, int p2);

  /// No description provided for @cl_text_adjust.
  ///
  /// In es, this message translates to:
  /// **'Reduce el texto al límite indicado.'**
  String get cl_text_adjust;

  /// No description provided for @cl_care_content_required.
  ///
  /// In es, this message translates to:
  /// **'La indicación de cuidado es obligatoria.'**
  String get cl_care_content_required;

  /// No description provided for @clinical_more.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get clinical_more;

  /// No description provided for @clinical_recent_empty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay indicaciones de cuidado.'**
  String get clinical_recent_empty;

  /// No description provided for @cl_visit_duplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una atención para esta visita. Consulta la ficha del animal.'**
  String get cl_visit_duplicate;

  /// No description provided for @cl_visit_unavailable.
  ///
  /// In es, this message translates to:
  /// **'La visita ya no está disponible para registrar una atención.'**
  String get cl_visit_unavailable;

  /// No description provided for @cl_edit_attention.
  ///
  /// In es, this message translates to:
  /// **'Editar atención'**
  String get cl_edit_attention;

  /// No description provided for @cl_edit_sub.
  ///
  /// In es, this message translates to:
  /// **'Actualiza la fecha, el motivo y la descripción'**
  String get cl_edit_sub;

  /// No description provided for @cl_edit_existing.
  ///
  /// In es, this message translates to:
  /// **'Componentes registrados · solo lectura'**
  String get cl_edit_existing;

  /// No description provided for @cl_edit_conflict.
  ///
  /// In es, this message translates to:
  /// **'La atención cambió desde que la abriste. Abre la versión actual antes de volver a editar.'**
  String get cl_edit_conflict;

  /// No description provided for @cl_edit_reload.
  ///
  /// In es, this message translates to:
  /// **'Abrir versión actual'**
  String get cl_edit_reload;

  /// No description provided for @vis_pending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get vis_pending;

  /// No description provided for @vis_overdue.
  ///
  /// In es, this message translates to:
  /// **'Atrasada'**
  String get vis_overdue;

  /// No description provided for @vis_status_unavailable.
  ///
  /// In es, this message translates to:
  /// **'Estado no disponible'**
  String get vis_status_unavailable;

  /// No description provided for @vis_agenda.
  ///
  /// In es, this message translates to:
  /// **'Mi agenda'**
  String get vis_agenda;

  /// No description provided for @vis_agenda_sub.
  ///
  /// In es, this message translates to:
  /// **'Organiza tus visitas'**
  String get vis_agenda_sub;

  /// No description provided for @vis_detail.
  ///
  /// In es, this message translates to:
  /// **'Detalle de visita'**
  String get vis_detail;

  /// No description provided for @vis_information.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get vis_information;

  /// No description provided for @vis_farmer.
  ///
  /// In es, this message translates to:
  /// **'Ganadero'**
  String get vis_farmer;

  /// No description provided for @vis_animal.
  ///
  /// In es, this message translates to:
  /// **'Animal'**
  String get vis_animal;

  /// No description provided for @vis_reason.
  ///
  /// In es, this message translates to:
  /// **'Motivo de la visita'**
  String get vis_reason;

  /// No description provided for @vis_reason_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Control general'**
  String get vis_reason_hint;

  /// No description provided for @vis_date.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get vis_date;

  /// No description provided for @vis_time.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get vis_time;

  /// No description provided for @vis_hour.
  ///
  /// In es, this message translates to:
  /// **'Hora (0–23)'**
  String get vis_hour;

  /// No description provided for @vis_minute.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get vis_minute;

  /// No description provided for @vis_date_hint.
  ///
  /// In es, this message translates to:
  /// **'dd/mm/aaaa'**
  String get vis_date_hint;

  /// No description provided for @vis_select.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar'**
  String get vis_select;

  /// No description provided for @vis_access_only.
  ///
  /// In es, this message translates to:
  /// **'Solo ganaderos con acceso activo'**
  String get vis_access_only;

  /// No description provided for @vis_private_agenda.
  ///
  /// In es, this message translates to:
  /// **'La visita se guardará en tu agenda veterinaria.'**
  String get vis_private_agenda;

  /// No description provided for @vis_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar visita'**
  String get vis_save;

  /// No description provided for @vis_save_short.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get vis_save_short;

  /// No description provided for @vis_reschedule.
  ///
  /// In es, this message translates to:
  /// **'Reprogramar visita'**
  String get vis_reschedule;

  /// No description provided for @vis_reschedule_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar el nuevo horario. Consulta la agenda antes de volver a intentarlo.'**
  String get vis_reschedule_uncertain;

  /// No description provided for @vis_reschedule_conflict.
  ///
  /// In es, this message translates to:
  /// **'La cita cambió o el nuevo horario no quedó confirmado. Se consultó la agenda.'**
  String get vis_reschedule_conflict;

  /// No description provided for @vis_view_attention.
  ///
  /// In es, this message translates to:
  /// **'Ver atención'**
  String get vis_view_attention;

  /// No description provided for @vis_saving.
  ///
  /// In es, this message translates to:
  /// **'Guardando visita…'**
  String get vis_saving;

  /// No description provided for @vis_saved.
  ///
  /// In es, this message translates to:
  /// **'Visita programada.'**
  String get vis_saved;

  /// No description provided for @vis_read_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron consultar las visitas. Reintenta cuando tengas conexión.'**
  String get vis_read_error;

  /// No description provided for @vis_missing.
  ///
  /// In es, this message translates to:
  /// **'La visita ya no está disponible en tu agenda autorizada.'**
  String get vis_missing;

  /// No description provided for @vis_invalid.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un ganadero y animal autorizados, escribe un motivo de 1 a 255 caracteres y elige una fecha y hora futuras válidas.'**
  String get vis_invalid;

  /// No description provided for @vis_uncertain.
  ///
  /// In es, this message translates to:
  /// **'No se pudo confirmar si la visita se guardó. Consulta la agenda antes de realizar otra operación. No se repetirá automáticamente.'**
  String get vis_uncertain;

  /// No description provided for @vis_check.
  ///
  /// In es, this message translates to:
  /// **'Consultar la agenda del día'**
  String get vis_check;

  /// No description provided for @vis_ack.
  ///
  /// In es, this message translates to:
  /// **'Ya revisé la agenda; permitir otra operación'**
  String get vis_ack;

  /// No description provided for @vis_choose.
  ///
  /// In es, this message translates to:
  /// **'Elegir'**
  String get vis_choose;

  /// No description provided for @vis_previous.
  ///
  /// In es, this message translates to:
  /// **'Fechas anteriores'**
  String get vis_previous;

  /// No description provided for @vis_next.
  ///
  /// In es, this message translates to:
  /// **'Fechas siguientes'**
  String get vis_next;

  /// No description provided for @startup_title.
  ///
  /// In es, this message translates to:
  /// **'Preparando ANITEC'**
  String get startup_title;

  /// No description provided for @startup_connecting.
  ///
  /// In es, this message translates to:
  /// **'Estamos estableciendo la conexión con nuestro servidor.'**
  String get startup_connecting;

  /// No description provided for @startup_cold_hint.
  ///
  /// In es, this message translates to:
  /// **'Si el servidor estaba en reposo, la conexión puede tardar alrededor de un minuto.'**
  String get startup_cold_hint;

  /// No description provided for @startup_thanks.
  ///
  /// In es, this message translates to:
  /// **'Gracias por tu paciencia.'**
  String get startup_thanks;

  /// No description provided for @startup_footer.
  ///
  /// In es, this message translates to:
  /// **'ANITEC · Cuidamos lo que importa'**
  String get startup_footer;

  /// No description provided for @startup_error_title.
  ///
  /// In es, this message translates to:
  /// **'No pudimos conectar con ANITEC'**
  String get startup_error_title;

  /// No description provided for @startup_network_error.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la conexión. Comprueba tu acceso a Internet y vuelve a intentarlo.'**
  String get startup_network_error;

  /// No description provided for @startup_server_error.
  ///
  /// In es, this message translates to:
  /// **'El servidor no está disponible en este momento. Vuelve a intentarlo en unos instantes.'**
  String get startup_server_error;

  /// No description provided for @care_schedule_followup.
  ///
  /// In es, this message translates to:
  /// **'Programar control'**
  String get care_schedule_followup;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
