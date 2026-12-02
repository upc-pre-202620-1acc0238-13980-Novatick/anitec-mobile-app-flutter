// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get animal_edit_code => 'Código *';

  @override
  String get animal_take_photo => 'Tomar foto';

  @override
  String get animal_upload_photo => 'Subir foto';

  @override
  String get animal_generate => 'Generar código';

  @override
  String get animal_generation_unavailable =>
      'La generación automática solo está disponible al registrar.';

  @override
  String animal_preserved_farm(String p1) {
    return 'Finca: $p1. Se conserva al editar.';
  }

  @override
  String get animal_code_unique =>
      'El código debe ser único dentro de tu inventario.';

  @override
  String get animal_save_changes => 'Guardar cambios';

  @override
  String get animal_reload => 'Recargar datos y revisar';

  @override
  String get animal_conflict =>
      'El animal cambió. Recarga y revisa los datos antes de volver a editar. No se sobrescribió el cambio.';

  @override
  String get animal_mutation_uncertain =>
      'No se pudo confirmar el resultado. Recarga los datos antes de decidir un nuevo intento; no se reenviará automáticamente.';

  @override
  String get animal_deactivated =>
      'Animal dado de baja. Se conserva su historial.';

  @override
  String animal_deactivate_title(String p1) {
    return 'Dar de baja a $p1';
  }

  @override
  String get animal_deactivate_explanation =>
      'El animal saldrá del inventario activo. Su historial, atenciones y observaciones se conservarán y podrán consultarse en cualquier momento.';

  @override
  String get animal_form_hint => 'Completa los datos del animal';

  @override
  String get animal_preview => 'Imagen de referencia';

  @override
  String get animal_choose_species => 'Selecciona una especie';

  @override
  String get animal_choose_date => 'Elegir fecha de nacimiento';

  @override
  String get animal_more => 'Más opciones';

  @override
  String get animal_edit => 'Editar datos';

  @override
  String get animal_deactivate => 'Dar de baja';

  @override
  String get animal_not_available => 'No disponible\nPróximamente';

  @override
  String get animal_breed_label => 'Raza';

  @override
  String get animal_birth_label => 'Nacimiento';

  @override
  String get animal_title => 'Registrar animal';

  @override
  String get animal_detail => 'Ficha del animal';

  @override
  String get animal_back => 'Volver';

  @override
  String get animal_farm => 'Finca';

  @override
  String get animal_species => 'Especie';

  @override
  String get animal_sex => 'Sexo';

  @override
  String get animal_select => 'Seleccionar';

  @override
  String get animal_code => 'Código (opcional)';

  @override
  String get animal_auto => 'Vacío: el servidor genera el código';

  @override
  String get animal_name => 'Nombre (opcional)';

  @override
  String get animal_breed => 'Raza (opcional)';

  @override
  String get animal_birth => 'Nacimiento (opcional)';

  @override
  String get animal_date => 'AAAA-MM-DD';

  @override
  String get animal_save => 'Guardar animal';

  @override
  String get animal_invalid => 'Revisa este campo.';

  @override
  String get animal_general => 'Datos generales';

  @override
  String get animal_unknown => 'Sin información';

  @override
  String get animal_male => 'Macho';

  @override
  String get animal_female => 'Hembra';

  @override
  String get animal_unspecified => 'Desconocido';

  @override
  String get animal_duplicate => 'El código ya está reservado. Utiliza otro.';

  @override
  String get animal_limit =>
      'No hay cupos disponibles para registrar animales.';

  @override
  String get animal_validation => 'Revisa los campos del formulario.';

  @override
  String get animal_forbidden => 'No tienes autorización para este recurso.';

  @override
  String get animal_missing => 'El animal no está disponible.';

  @override
  String get animal_network => 'No se pudo conectar. Reintenta la consulta.';

  @override
  String get animal_uncertain =>
      'El registro quedó sin confirmar. Revisa el inventario antes de iniciar otro registro. No se reenviará automáticamente.';

  @override
  String get animal_error => 'No se pudo completar la operación.';

  @override
  String get animal_capacity =>
      'La capacidad se comprobará nuevamente al guardar.';

  @override
  String get animal_photo =>
      'Foto de referencia. La carga de imágenes no está disponible.';

  @override
  String get animal_pending =>
      'Las acciones clínicas y de edición no están disponibles en este lote.';

  @override
  String get animal_acknowledge =>
      'Ya revisé el inventario - Permitir un nuevo intento manual';

  @override
  String get care_latest => 'Última atención';

  @override
  String get care_unavailable => 'No se pudo consultar la última atención.';

  @override
  String get care_empty => 'No hay atenciones registradas.';

  @override
  String get care_date => 'Fecha *';

  @override
  String get care_reason => 'Motivo *';

  @override
  String get care_description => 'Descripción *';

  @override
  String get care_form_sub => 'Guarda la atención y sus indicaciones';

  @override
  String get care_save => 'Guardar atención';

  @override
  String get care_uncertain =>
      'No se confirmó el resultado. No repitas el registro: vuelve a la ficha y consulta al responsable antes de un nuevo intento.';

  @override
  String get care_detail => 'Detalle de atención';

  @override
  String get care_summary => 'Resumen de la atención';

  @override
  String get care_related => 'Atención relacionada';

  @override
  String get care_date_read => 'Fecha';

  @override
  String get care_history => 'Historial de atenciones';

  @override
  String get care_view_all => 'Ver todas';

  @override
  String care_animal_context(String p1, String p2) {
    return '$p1 · $p2';
  }

  @override
  String care_byline(String p1, String p2) {
    return '$p1 · $p2';
  }

  @override
  String get care_vet => 'Veterinario responsable';

  @override
  String get care_treatments => 'Tratamientos realizados';

  @override
  String get care_no_treatments =>
      'No se registraron tratamientos en esta atención.';

  @override
  String get care_vaccinations => 'Vacunas aplicadas';

  @override
  String get care_no_vaccinations =>
      'No se registraron vacunas en esta atención.';

  @override
  String get care_instructions => 'Indicaciones de cuidado';

  @override
  String get care_no_instructions =>
      'No se registraron indicaciones en esta atención.';

  @override
  String care_view_all_count(int p1) {
    return 'Ver todas ($p1)';
  }

  @override
  String get lk_all_farms => 'Todas las fincas';

  @override
  String get lk_filter_farm => 'Finca';

  @override
  String get care_animal => 'Animal *';

  @override
  String get care_description_hint => 'Describe la atención realizada';

  @override
  String get care_farmer => 'Ganadero *';

  @override
  String get care_no_farmers => 'No hay ganaderos vinculados.';

  @override
  String get care_reason_hint => 'Ej. Control general';

  @override
  String get care_select_animal => 'Seleccionar animal';

  @override
  String get care_select_farmer => 'Seleccionar ganadero';

  @override
  String get care_target_required => 'Selecciona el ganadero y el animal.';

  @override
  String get fv_subtitle => 'Visitas programadas para tus fincas';

  @override
  String get fv_empty => 'Tus próximas visitas aparecerán aquí';

  @override
  String get fv_type => 'Tipo de actividad';

  @override
  String get fv_control => 'Control';

  @override
  String get lk_my_day => 'MI JORNADA';

  @override
  String get lk_home_sub => 'Tus vínculos, en un solo lugar';

  @override
  String get lk_linked_farmers => 'ganaderos vinculados';

  @override
  String get lk_review_invites => 'Revísalas para empezar a colaborar';

  @override
  String get lk_shortcuts => 'Accesos rápidos';

  @override
  String get lk_upcoming_empty => 'Aquí aparecerán tus próximas visitas';

  @override
  String get lk_agenda_soon => 'Agenda disponible próximamente';

  @override
  String get lk_veterinarian_role => 'Veterinario';

  @override
  String get lk_farmer_role => 'Ganadero';

  @override
  String get acct_sub => 'Datos y preferencias';

  @override
  String get acct_account => 'Cuenta';

  @override
  String get acct_plan => 'Mi suscripción';

  @override
  String get acct_plan_sub => 'Revisa tu plan y el estado de tu suscripción.';

  @override
  String get acct_edit => 'Editar perfil';

  @override
  String get acct_edit_sub => 'Actualiza tu foto y tus datos personales.';

  @override
  String get acct_preferences => 'Preferencias';

  @override
  String get acct_notifications => 'Notificaciones';

  @override
  String get acct_notifications_sub =>
      'Configura los avisos que quieres recibir.';

  @override
  String get acct_legal => 'Ayuda y legal';

  @override
  String get acct_help => 'Ayuda y contacto';

  @override
  String get acct_help_sub => 'Encuentra respuestas o comunícate con nosotros.';

  @override
  String get acct_terms => 'Términos y condiciones';

  @override
  String get acct_terms_sub => 'Consulta las condiciones de uso de ANITEC.';

  @override
  String get acct_privacy => 'Política de privacidad';

  @override
  String get acct_privacy_sub =>
      'Conoce cómo se utiliza y protege tu información.';

  @override
  String get acct_edit_photo => 'Editar foto';

  @override
  String get acct_more => 'Ver más';

  @override
  String get lk_visits_today => 'visitas hoy';

  @override
  String get lk_agenda_today => 'Agenda de hoy';

  @override
  String get lk_view_agenda => 'Ver agenda';

  @override
  String get lk_today_empty => 'Tus visitas de hoy aparecerán aquí';

  @override
  String get lk_visit => 'Visita';

  @override
  String get lk_visit_completed => 'Completada';

  @override
  String get lk_visit_cancelled => 'Cancelada';

  @override
  String get lk_visit_scheduled => 'Programada';

  @override
  String get lk_action_soon => 'Próximamente';

  @override
  String get lk_care_history => 'Historial de atenciones';

  @override
  String get lk_care_unavailable =>
      'La consulta del historial de atenciones aún no está disponible.';

  @override
  String get lk_schedule => 'Programar visita';

  @override
  String get lk_record_care => 'Registrar atención';

  @override
  String get lk_vets => 'Veterinarios';

  @override
  String get lk_vets_sub => 'Gestiona quién puede atender tu ganado';

  @override
  String get lk_invite => 'Invitar veterinario';

  @override
  String get lk_invite_sub => 'La vinculación se activará cuando sea aceptada';

  @override
  String get lk_email => 'Correo electrónico';

  @override
  String get lk_email_hint => 'veterinario@email.com';

  @override
  String get lk_email_error =>
      'Introduce un correo válido de hasta 150 caracteres.';

  @override
  String get lk_safety =>
      'Enviar una invitación no concede acceso. Podrás revocarlo después de su aceptación.';

  @override
  String get lk_send => 'Enviar invitación';

  @override
  String get lk_linked => 'Vinculados';

  @override
  String get lk_remove => 'Quitar';

  @override
  String get lk_invitations => 'Invitaciones';

  @override
  String get lk_requests => 'Solicitudes de vinculación';

  @override
  String get lk_accept => 'Aceptar';

  @override
  String get lk_reject => 'Rechazar';

  @override
  String get lk_farmers => 'Ganaderos';

  @override
  String get lk_search => 'Buscar ganadero';

  @override
  String get lk_active => 'Vinculación activa';

  @override
  String get lk_pending => 'Invitaciones pendientes';

  @override
  String get lk_all => 'Ver todas';

  @override
  String get lk_no_links => 'Aún no hay vinculaciones activas.';

  @override
  String get lk_no_requests => 'No hay invitaciones pendientes.';

  @override
  String get lk_farmer_sub => 'Ganadero vinculado';

  @override
  String lk_counts(int p1, int p2) {
    return '$p1 animales · $p2 fincas';
  }

  @override
  String lk_farm_animals(int p1) {
    return '$p1 animales';
  }

  @override
  String get lk_farms => 'Fincas';

  @override
  String lk_since(String p1) {
    return 'Desde $p1';
  }

  @override
  String lk_date(String p1) {
    return 'Invitación del $p1';
  }

  @override
  String get lk_request_detail =>
      'Te invita a colaborar en la atención de su ganado.';

  @override
  String lk_capacity(int p1, int p2) {
    return '$p1 / $p2 ganaderos vinculados';
  }

  @override
  String get lk_loading => 'Cargando…';

  @override
  String get lk_reload => 'Actualizar';

  @override
  String get lk_cancel => 'Cancelar';

  @override
  String get lk_remove_title => '¿Quitar acceso al veterinario?';

  @override
  String get lk_remove_info =>
      'Perderá acceso a tu ganado. El historial se conserva.';

  @override
  String get lk_sent =>
      'Invitación registrada. La vinculación está pendiente de aceptación.';

  @override
  String get lk_unconfirmed =>
      'Invitación registrada; el envío del correo no pudo confirmarse. La vinculación aún no está activa.';

  @override
  String get lk_accepted => 'Invitación aceptada. Actualizando vinculaciones.';

  @override
  String get lk_rejected => 'Invitación rechazada.';

  @override
  String get lk_revoked => 'Acceso revocado.';

  @override
  String get lk_network => 'No se pudo conectar. Comprueba tu conexión.';

  @override
  String get lk_denied => 'No tienes acceso a esta operación.';

  @override
  String get lk_session =>
      'La sesión no está disponible. Vuelve a iniciar sesión.';

  @override
  String get lk_duplicate =>
      'Ya existe una invitación pendiente o una vinculación activa. Actualiza antes de continuar.';

  @override
  String get lk_limit => 'Se alcanzó el límite de vinculaciones del plan.';

  @override
  String get lk_recipient =>
      'No se puede invitar al destinatario indicado. Comprueba el correo con el veterinario.';

  @override
  String get lk_conflict =>
      'La invitación cambió o venció. Actualiza para consultar su estado.';

  @override
  String get lk_not_found =>
      'El recurso ya no está disponible. Actualiza la lista.';

  @override
  String get lk_retry_after =>
      'Demasiadas solicitudes. Espera antes de volver a intentarlo.';

  @override
  String get lk_error =>
      'No se pudo completar la operación. Actualiza para comprobar el estado.';

  @override
  String get lk_uncertain =>
      'No se pudo confirmar el resultado. Consulta el estado antes de otra operación; no se repetirá automáticamente.';

  @override
  String get lk_ack => 'Ya consulté el estado; permitir otra operación';

  @override
  String get lk_no_match => 'No hay coincidencias.';

  @override
  String get lk_no_farms => 'No hay fincas disponibles en esta consulta.';

  @override
  String get lk_detail_lost =>
      'El ganadero ya no figura en las vinculaciones disponibles.';

  @override
  String get lk_new_invite => 'Preparar otra invitación';

  @override
  String get lk_home => 'Inicio';

  @override
  String get lk_profile => 'Mi cuenta';

  @override
  String get lk_agenda => 'Agenda';

  @override
  String get lk_clinical_later =>
      'La atención clínica estará disponible en una siguiente fase.';

  @override
  String get lk_sent_receipt => 'Última invitación confirmada en esta sesión';

  @override
  String get lk_pending_status => 'Pendiente de aceptación';

  @override
  String get lk_logout => 'Cerrar sesión';

  @override
  String get lk_outgoing_unavailable =>
      'Las invitaciones enviadas no se pueden consultar desde esta pantalla.';

  @override
  String lk_capacity_label(int p1, int p2) {
    return 'Capacidad del plan: $p1 / $p2 ganaderos';
  }

  @override
  String get lk_access_active => 'Acceso activo';

  @override
  String get lk_establishment => 'Predio o establecimiento';

  @override
  String get lk_view_animals => 'Ver animales';

  @override
  String get lk_their_animals => 'Sus animales';

  @override
  String get lk_no_animals =>
      'No hay animales que coincidan con esta consulta.';

  @override
  String get lk_all_species => 'Todos';

  @override
  String lk_animals(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String animales',
      one: '$p1String animal',
    );
    return '$_temp0';
  }

  @override
  String lk_farm_count(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String fincas',
      one: '$p1String finca',
    );
    return '$_temp0';
  }

  @override
  String lk_link_count(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String vinculados',
      one: '$p1String vinculado',
    );
    return '$_temp0';
  }

  @override
  String lk_pending_count(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String invitaciones pendientes',
      one: '$p1String invitación pendiente',
    );
    return '$_temp0';
  }

  @override
  String ls_active_global_count(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String animales activos - Todas las fincas',
      one: '$p1String animal activo - Todas las fincas',
    );
    return '$_temp0';
  }

  @override
  String ls_active_farm_count(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String animales activos - Esta finca',
      one: '$p1String animal activo - Esta finca',
    );
    return '$_temp0';
  }

  @override
  String ls_result_count(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String resultados',
      one: '$p1String resultado',
    );
    return '$_temp0';
  }

  @override
  String get ls_inventory => 'Mi ganado';

  @override
  String get ls_future =>
      'Funciones clínicas y vínculos pendientes de integración.';

  @override
  String get ls_pending => 'Próximamente';

  @override
  String ls_capacity(int p1, int p2, int p3) {
    return 'Activos: $p1 / $p2 - Cupos disponibles: $p3';
  }

  @override
  String get ls_error => 'No se pudo actualizar. Intenta recargar.';

  @override
  String get ls_stale => 'Datos anteriores; actualización sin confirmar.';

  @override
  String get ls_all => 'Todos los estados';

  @override
  String get ls_active => 'Activos';

  @override
  String get ls_inactive => 'Inactivos';

  @override
  String get ls_sold => 'Vendidos';

  @override
  String get ls_dead => 'Fallecidos';

  @override
  String get ls_refresh => 'Recargar';

  @override
  String get ls_search => 'Buscar por código o nombre';

  @override
  String get ls_all_farms => 'Todas mis fincas';

  @override
  String get ls_all_species => 'Todas las especies';

  @override
  String get ls_farms => 'Mis fincas';

  @override
  String get ls_no_farms => 'Todavía no tienes fincas. Agrega una finca.';

  @override
  String get ls_no_location => 'Ubicación no registrada';

  @override
  String get ls_no_species => 'El catálogo de especies está vacío.';

  @override
  String get ls_no_results => 'Sin resultados';

  @override
  String get ls_no_animals => 'Aún no hay animales activos';

  @override
  String get ls_animals_pending =>
      'Registro y ficha de animales disponibles en un lote posterior.';

  @override
  String get ls_add_farm => 'Agregar finca';

  @override
  String get ls_close => 'Cerrar';

  @override
  String get ls_name => 'Nombre';

  @override
  String get ls_location => 'Ubicación';

  @override
  String get ls_uncertain =>
      'Resultado sin confirmar. Cierra y recarga las fincas antes de intentar de nuevo.';

  @override
  String get ls_form_error =>
      'No se pudo guardar. Revisa los campos y vuelve a intentarlo.';

  @override
  String get ls_save => 'Guardar';

  @override
  String get ls_cancel => 'Cancelar';

  @override
  String get ls_selected_farm => 'Finca seleccionada';

  @override
  String get ls_my_farm => 'MI FINCA';

  @override
  String ls_greeting(String p1) {
    return 'Hola, $p1';
  }

  @override
  String get ls_subtitle => 'Revisa las novedades de tu ganado';

  @override
  String get ls_avatar => 'Imagen de perfil de referencia';

  @override
  String get ls_tab_home => 'Inicio';

  @override
  String get ls_tab_cattle => 'Ganado';

  @override
  String get ls_tab_vets => 'Veterinarios';

  @override
  String get ls_tab_profile => 'Mi cuenta';

  @override
  String get ls_register_animal => 'Registrar animal';

  @override
  String get ls_loading => 'Consultando datos…';

  @override
  String get ls_loading_inventory => 'Consultando inventario…';

  @override
  String get ls_saving => 'Guardando finca…';

  @override
  String ls_capacity_compact(int p1, int p2, int p3) {
    return 'Capacidad global $p1/$p2 - Cupos libres: $p3';
  }

  @override
  String get ls_metric_active => 'animales activos';

  @override
  String get ls_metric_remaining => 'cupos disponibles';

  @override
  String get ls_quick_actions => 'Accesos rápidos';

  @override
  String get ls_open_inventory => 'Ver inventario';

  @override
  String get ls_empty_search_hint => 'Prueba con otro código, nombre o filtro.';

  @override
  String get ls_empty_inventory_hint =>
      'Aquí verás los animales de este ámbito.';

  @override
  String get ls_clear_filters => 'Limpiar filtros';

  @override
  String get ls_farm_hint =>
      'Organiza tu inventario por finca. La ubicación es opcional.';

  @override
  String get ls_name_help => 'Obligatorio - Máximo 150 caracteres';

  @override
  String get ls_location_help => 'Opcional - Máximo 255 caracteres';

  @override
  String get ls_name_error => 'Escribe un nombre de 1 a 150 caracteres.';

  @override
  String get ls_location_error => 'La ubicación admite hasta 255 caracteres.';

  @override
  String get ls_badge_active => 'Activo';

  @override
  String get ls_badge_inactive => 'Inactivo';

  @override
  String get ls_badge_sold => 'Vendido';

  @override
  String get ls_badge_dead => 'Fallecido';

  @override
  String get ls_register_short => 'Registrar animal';

  @override
  String get ls_coming_soon => 'Próximamente';

  @override
  String get ls_partial_error =>
      'No se pudo actualizar parte de la información.';

  @override
  String get ls_capacity_error => 'Capacidad sin actualizar.';

  @override
  String get ls_farms_error => 'Lista de fincas sin actualizar.';

  @override
  String get ls_species_error => 'Especies sin actualizar.';

  @override
  String get ls_farm_error => 'Detalle de la finca sin actualizar.';

  @override
  String get ls_inventory_error => 'Inventario sin actualizar.';

  @override
  String get ls_retry => 'Reintentar';

  @override
  String get ls_invite_vet => 'Invitar veterinario';

  @override
  String get ls_upcoming_visits => 'Próximas visitas';

  @override
  String get ls_view_visits => 'Ver visitas';

  @override
  String get ls_visits_neutral =>
      'Las visitas para ganaderos aún no están disponibles.';

  @override
  String get ls_recent_indications => 'Indicaciones recientes';

  @override
  String get ls_indications_neutral => 'Tus indicaciones aparecerán aquí';

  @override
  String get ls_available_later => 'Disponible próximamente.';

  @override
  String get obs_title => 'Observaciones';

  @override
  String get obs_add => 'Agregar observación';

  @override
  String obs_all(int p1) {
    return 'Ver todas ($p1)';
  }

  @override
  String get obs_hint =>
      'Anota cambios que notes en el comportamiento o estado del animal';

  @override
  String get obs_info =>
      'Describe lo que has notado en tu animal. Esta nota quedará en su ficha.';

  @override
  String get obs_label => 'Observación *';

  @override
  String get obs_invalid => 'Escribe una observación con contenido.';

  @override
  String get obs_save => 'Guardar observación';

  @override
  String get obs_empty => 'Todavía no hay observaciones.';

  @override
  String get obs_read_error => 'No se pudieron cargar las observaciones.';

  @override
  String get obs_save_error => 'No se pudo guardar la observación.';

  @override
  String get obs_uncertain =>
      'Registro sin confirmar. Consulta las observaciones antes de decidir otro intento. No se reenviará automáticamente.';

  @override
  String get obs_check => 'Consultar observaciones';

  @override
  String get obs_allow =>
      'Ya revisé la lista: permitir un nuevo intento manual';

  @override
  String get obs_saving => 'Guardando observación&#8230;';

  @override
  String get obs_placeholder => 'Escribe aquí tu observación&#8230;';

  @override
  String get obs_all_unknown => 'Ver todas';

  @override
  String get reg_password_bytes =>
      'La contraseña nueva debe ocupar como máximo 72 bytes UTF-8. No se recorta.';

  @override
  String get reg_password_complexity =>
      'Usa al menos 8 caracteres, mayúscula, minúscula, número y símbolo.';

  @override
  String get reg_confirmation_error => 'Las contraseñas no coinciden.';

  @override
  String get reg_terms_error => 'Debes aceptar los términos para continuar.';

  @override
  String get reg_otp_error => 'Introduce exactamente seis dígitos del 0 al 9.';

  @override
  String get reg_context_error =>
      'Revisa la contraseña (máximo 256 caracteres).';

  @override
  String get reg_fields_error =>
      'Revisa nombre, apellidos, correo y campos indicados.';

  @override
  String get reg_existing =>
      'Ya existe una cuenta con ese correo. Usa login o continúa la verificación desde login.';

  @override
  String get reg_expired =>
      'El código venció. Solicita otro cuando esté disponible.';

  @override
  String get reg_attempts =>
      'Este código ya no es utilizable. Solicita otro cuando esté disponible.';

  @override
  String get reg_invalid_code =>
      'No se pudo verificar el código. Comprueba los seis dígitos.';

  @override
  String get reg_wait => 'Espera un momento para volver a intentarlo.';

  @override
  String get reg_not_pending =>
      'No se pudo continuar la verificación. Puedes volver a login.';

  @override
  String get reg_unavailable =>
      'No se pudo preparar la solicitud de correo. No se confirmó la operación.';

  @override
  String get reg_uncertain =>
      'No se pudo confirmar el resultado. No reintentes automáticamente; puedes continuar desde login.';

  @override
  String get reg_error => 'No se pudo completar la solicitud.';

  @override
  String get reg_pending => 'Entrega del correo sin confirmar.';

  @override
  String get reg_generic_resend =>
      'Solicitud recibida; no se confirmó un código nuevo.';

  @override
  String get reg_authorized_resend =>
      'Reenvío solicitado. Entrega sin confirmar.';

  @override
  String get reg_change_notice =>
      'Usa otro correo para un nuevo registro. La cuenta anterior no se modifica ni se elimina.';

  @override
  String reg_remaining(int p1) {
    return 'Reenvíos disponibles según el servidor: $p1';
  }

  @override
  String reg_wait_seconds(int p1) {
    return 'Reenviar en $p1 s';
  }

  @override
  String get reg_names => 'Nombres';

  @override
  String get reg_last_names => 'Apellidos';

  @override
  String get reg_email => 'Correo electrónico';

  @override
  String get reg_password => 'Contraseña';

  @override
  String get reg_confirmation => 'Confirmar contraseña';

  @override
  String get reg_terms => 'Términos y condiciones';

  @override
  String get reg_create => 'Crear cuenta';

  @override
  String get reg_login => 'Inicia sesión';

  @override
  String get reg_login_prompt => '¿Ya tienes una cuenta? ';

  @override
  String get reg_rancher => 'Ganadero';

  @override
  String get reg_vet => 'Veterinario';

  @override
  String get reg_code_prompt => 'Introduce el código de verificación para';

  @override
  String get reg_expiry => 'Válido 10 minutos desde la emisión.';

  @override
  String get reg_verify_title => 'Verifica tu\ncorreo';

  @override
  String get reg_verify => 'Verificar correo';

  @override
  String get reg_no_code => '¿No recibiste el código? ';

  @override
  String get reg_resend => 'Reenviar código';

  @override
  String get reg_change => 'Usar otro correo';

  @override
  String get reg_illustration => 'Mano sosteniendo una llave';

  @override
  String get welcome_heading => 'Gestiona el bienestar de tus animales';

  @override
  String get welcome_description =>
      'Organiza tu ganado, vinculaciones y atenciones veterinarias desde un solo lugar.';

  @override
  String get welcome_sign_in => 'Iniciar Sesión';

  @override
  String get welcome_register => 'Regístrate';

  @override
  String get reg_verified => 'Correo verificado. Inicia sesión para continuar.';

  @override
  String get reg_continue => 'Continuar verificación';

  @override
  String get reg_title => '¡Únete a\nANITEC!';

  @override
  String get reg_otp_label => 'Código de verificación, seis dígitos';

  @override
  String get reg_resend_dialog_title => 'Confirmar reenvío';

  @override
  String get reg_resend_dialog_copy =>
      'Introduce la contraseña de esta cuenta para solicitar otro código.';

  @override
  String get reg_cancel => 'Cancelar';

  @override
  String get auth_title => 'Iniciar\nSesión';

  @override
  String get auth_illustration => 'Mano sosteniendo celular';

  @override
  String get auth_email => 'Email';

  @override
  String get auth_email_hint => 'tucorreo@ejemplo.com';

  @override
  String get auth_password => 'Contraseña';

  @override
  String get auth_toggle_password => 'Mostrar u ocultar contraseña';

  @override
  String get auth_forgot => 'Olvidé mi contraseña';

  @override
  String get auth_remember => 'Mantener mi sesión iniciada';

  @override
  String get auth_access => 'Acceder';

  @override
  String get auth_loading => 'Conectando…';

  @override
  String get auth_signup_prompt => '\"¿No tienes una cuenta? \"';

  @override
  String get auth_signup => 'Regístrate';

  @override
  String get auth_credentials =>
      'Correo o contraseña incorrectos, o cuenta no habilitada.';

  @override
  String get auth_relogin =>
      'La sesión ya no es válida. Inicia sesión nuevamente.';

  @override
  String get auth_forbidden => 'No tienes autorización para esta operación.';

  @override
  String get auth_network =>
      'No se pudo conectar. No se ha confirmado la autorización. Puedes reintentar.';

  @override
  String get auth_storage =>
      'No se pudo proteger o limpiar la sesión. Revisa el almacenamiento del dispositivo.';

  @override
  String get auth_invalid_response => 'Respuesta de autenticación inválida.';

  @override
  String get auth_server =>
      'El servicio no está disponible. Intenta más tarde.';

  @override
  String get auth_demo => 'Funciones de negocio: demostración sin integración.';

  @override
  String get auth_demo_register =>
      'Registro y verificación son demostraciones. Debes iniciar sesión con una cuenta habilitada.';

  @override
  String get auth_recovery => 'Recuperación no disponible en esta fase.';

  @override
  String get auth_logout_ok => 'Sesión cerrada y revocada en el servidor.';

  @override
  String get auth_logout_failed =>
      'Sesión cerrada localmente; no se pudo confirmar la revocación remota.';

  @override
  String get auth_restore => 'Reintentar restauración';

  @override
  String get auth_logout_incomplete =>
      'No pudimos completar el cierre de sesión. Reintenta antes de cerrar la aplicación.';

  @override
  String get auth_logout_remote_only =>
      'Cierre confirmado en servidor; limpieza local incompleta. Reintenta.';

  @override
  String get auth_retry_logout => 'Reintentar cierre de sesión';

  @override
  String get cl_treatment_title => 'Tratamiento Realizado';

  @override
  String get cl_vaccine_title => 'Vacuna Aplicada';

  @override
  String get cl_care_title => 'Agregar Cuidado';

  @override
  String get cl_add_treatment => 'Agregar tratamiento';

  @override
  String get cl_add_vaccine => 'Agregar vacuna';

  @override
  String get cl_add_care => 'Agregar cuidado';

  @override
  String get cl_draft_heading =>
      'Describe los cuidados que deberá seguir el ganadero';

  @override
  String get cl_form_notice =>
      'Siempre es importante detallar el caso a los ganaderos.';

  @override
  String get cl_treatment_name => 'Nombre del tratamiento o procedimiento';

  @override
  String get cl_treatment_hint => 'Ej. Limpieza de la herida';

  @override
  String get cl_treatment_date => 'Fecha de realización';

  @override
  String get cl_treatment_detail => 'Detalle de lo realizado';

  @override
  String get cl_treatment_detail_hint =>
      'Describe qué se hizo durante el tratamiento';

  @override
  String get cl_vaccine_name => 'Nombre de la vacuna';

  @override
  String get cl_vaccine_hint => 'Ej. Vacuna antirrábica';

  @override
  String get cl_vaccine_date => 'Fecha de aplicación';

  @override
  String get cl_vaccine_notes => 'Observaciones (opcional)';

  @override
  String get cl_vaccine_notes_hint => 'Añade detalles sobre la aplicación';

  @override
  String get cl_care_content => 'Indicación de cuidado';

  @override
  String get cl_care_hint => 'Escribe una indicación concreta para el ganadero';

  @override
  String get cl_date_hint => 'Seleccionar fecha';

  @override
  String get cl_treatment_detail_error => 'Describe el tratamiento realizado.';

  @override
  String get cl_care_content_error =>
      'Escribe una indicación de hasta 4000 caracteres.';

  @override
  String cl_care_limit(int p1) {
    return 'Puedes añadir hasta $p1 cuidados por atención.';
  }

  @override
  String get cl_edit => 'Editar';

  @override
  String get cl_remove => 'Quitar';

  @override
  String get cl_add => 'Agregar';

  @override
  String get cl_plus_add => '+ Agregar';

  @override
  String get cl_save => 'Guardar';

  @override
  String get cl_view_items => 'Ver indicaciones de cuidado';

  @override
  String get cl_care_list => 'Cuidados indicados';

  @override
  String get cl_read_only =>
      'Indicaciones registradas por el profesional veterinario. Puedes consultarlas aquí.';

  @override
  String get cl_staging_unavailable =>
      'Tratamientos, vacunas y cuidados aún no están disponibles en este entorno. Puedes registrar la atención básica.';

  @override
  String get cl_item_uncertain =>
      'No se pudo confirmar el guardado. Consulta la lista actualizada antes de realizar otro intento.';

  @override
  String get cl_reconcile => 'Consultar historial del animal';

  @override
  String get calendar_previous => 'Mes anterior';

  @override
  String get calendar_next => 'Mes siguiente';

  @override
  String get calendar_today => 'Hoy';

  @override
  String care_date_help(String p1) {
    return 'Selecciona el $p1 o una fecha anterior.';
  }

  @override
  String get care_date_required => 'Selecciona la fecha de atención.';

  @override
  String get care_date_invalid => 'La fecha de atención no es válida.';

  @override
  String get care_date_future => 'La fecha de atención no puede ser futura.';

  @override
  String get care_title_required => 'El motivo es obligatorio.';

  @override
  String get care_title_limit => 'El motivo admite hasta 150 caracteres.';

  @override
  String get care_title_rejected => 'Revisa el motivo de la atención.';

  @override
  String get care_description_required => 'La descripción es obligatoria.';

  @override
  String get care_server_date =>
      'El servidor rechazó una fecha clínica. Revisa las fechas de la atención, tratamientos y vacunas.';

  @override
  String get care_server_validation =>
      'El servidor rechazó algunos datos de la atención. Revisa los campos antes de guardar.';

  @override
  String get care_save_network => 'Se perdió la conexión al intentar guardar.';

  @override
  String get cl_name_required => 'El nombre es obligatorio.';

  @override
  String get cl_treatment_date_error =>
      'La fecha del tratamiento no es válida. Elige una fecha permitida.';

  @override
  String get cl_vaccine_date_error =>
      'La fecha de aplicación de la vacuna no es válida. Elige una fecha permitida.';

  @override
  String get cl_component_rejected => 'Revisa los datos de este elemento.';

  @override
  String cl_text_rejected(int p1) {
    return 'El cambio supera el máximo de $p1 caracteres. Se conservó el texto anterior.';
  }

  @override
  String cl_text_over_limit(int p1) {
    return 'Reduce el texto a $p1 caracteres para guardar.';
  }

  @override
  String get cl_text_interface_limit => 'Límite de la app';

  @override
  String cl_text_count(int p1, int p2) {
    return '$p1/$p2';
  }

  @override
  String cl_text_count_accessible(int p1, int p2) {
    return '$p1 de $p2 caracteres';
  }

  @override
  String get cl_text_adjust => 'Reduce el texto al límite indicado.';

  @override
  String get cl_care_content_required =>
      'La indicación de cuidado es obligatoria.';

  @override
  String get clinical_more => 'Cargar más';

  @override
  String get clinical_recent_empty => 'Todavía no hay indicaciones de cuidado.';

  @override
  String get cl_visit_duplicate =>
      'Ya existe una atención para esta visita. Consulta la ficha del animal.';

  @override
  String get cl_visit_unavailable =>
      'La visita ya no está disponible para registrar una atención.';

  @override
  String get cl_edit_attention => 'Editar atención';

  @override
  String get cl_edit_sub => 'Actualiza la fecha, el motivo y la descripción';

  @override
  String get cl_edit_existing => 'Componentes registrados · solo lectura';

  @override
  String get cl_edit_conflict =>
      'La atención cambió desde que la abriste. Abre la versión actual antes de volver a editar.';

  @override
  String get cl_edit_reload => 'Abrir versión actual';

  @override
  String get vis_pending => 'Pendiente';

  @override
  String get vis_overdue => 'Atrasada';

  @override
  String get vis_status_unavailable => 'Estado no disponible';

  @override
  String get vis_agenda => 'Mi agenda';

  @override
  String get vis_agenda_sub => 'Organiza tus visitas';

  @override
  String get vis_detail => 'Detalle de visita';

  @override
  String get vis_information => 'Información';

  @override
  String get vis_farmer => 'Ganadero';

  @override
  String get vis_animal => 'Animal';

  @override
  String get vis_reason => 'Motivo de la visita';

  @override
  String get vis_reason_hint => 'Ej. Control general';

  @override
  String get vis_date => 'Fecha';

  @override
  String get vis_time => 'Hora';

  @override
  String get vis_hour => 'Hora (0–23)';

  @override
  String get vis_minute => 'Minutos';

  @override
  String get vis_date_hint => 'dd/mm/aaaa';

  @override
  String get vis_select => 'Seleccionar';

  @override
  String get vis_access_only => 'Solo ganaderos con acceso activo';

  @override
  String get vis_private_agenda =>
      'La visita se guardará en tu agenda veterinaria.';

  @override
  String get vis_save => 'Guardar visita';

  @override
  String get vis_save_short => 'Guardar';

  @override
  String get vis_reschedule => 'Reprogramar visita';

  @override
  String get vis_reschedule_uncertain =>
      'No se pudo confirmar el nuevo horario. Consulta la agenda antes de volver a intentarlo.';

  @override
  String get vis_reschedule_conflict =>
      'La cita cambió o el nuevo horario no quedó confirmado. Se consultó la agenda.';

  @override
  String get vis_view_attention => 'Ver atención';

  @override
  String get vis_saving => 'Guardando visita…';

  @override
  String get vis_saved => 'Visita programada.';

  @override
  String get vis_read_error =>
      'No se pudieron consultar las visitas. Reintenta cuando tengas conexión.';

  @override
  String get vis_missing =>
      'La visita ya no está disponible en tu agenda autorizada.';

  @override
  String get vis_invalid =>
      'Selecciona un ganadero y animal autorizados, escribe un motivo de 1 a 255 caracteres y elige una fecha y hora futuras válidas.';

  @override
  String get vis_uncertain =>
      'No se pudo confirmar si la visita se guardó. Consulta la agenda antes de realizar otra operación. No se repetirá automáticamente.';

  @override
  String get vis_check => 'Consultar la agenda del día';

  @override
  String get vis_ack => 'Ya revisé la agenda; permitir otra operación';

  @override
  String get vis_choose => 'Elegir';

  @override
  String get vis_previous => 'Fechas anteriores';

  @override
  String get vis_next => 'Fechas siguientes';

  @override
  String get startup_title => 'Preparando ANITEC';

  @override
  String get startup_connecting =>
      'Estamos estableciendo la conexión con nuestro servidor.';

  @override
  String get startup_cold_hint =>
      'Si el servidor estaba en reposo, la conexión puede tardar alrededor de un minuto.';

  @override
  String get startup_thanks => 'Gracias por tu paciencia.';

  @override
  String get startup_footer => 'ANITEC · Cuidamos lo que importa';

  @override
  String get startup_error_title => 'No pudimos conectar con ANITEC';

  @override
  String get startup_network_error =>
      'No se pudo completar la conexión. Comprueba tu acceso a Internet y vuelve a intentarlo.';

  @override
  String get startup_server_error =>
      'El servidor no está disponible en este momento. Vuelve a intentarlo en unos instantes.';

  @override
  String get care_schedule_followup => 'Programar control';
}
