// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get animal_edit_code => 'Code *';

  @override
  String get animal_take_photo => 'Take photo';

  @override
  String get animal_upload_photo => 'Upload photo';

  @override
  String get animal_generate => 'Generate code';

  @override
  String get animal_generation_unavailable =>
      'Automatic code generation is only available during registration.';

  @override
  String animal_preserved_farm(String p1) {
    return 'Farm: $p1. Kept when editing.';
  }

  @override
  String get animal_code_unique =>
      'The code must be unique within your inventory.';

  @override
  String get animal_save_changes => 'Save changes';

  @override
  String get animal_reload => 'Reload and review';

  @override
  String get animal_conflict =>
      'This animal changed. Reload and review the data before editing again. The change was not overwritten.';

  @override
  String get animal_mutation_uncertain =>
      'The result could not be confirmed. Reload the data before deciding to try again; nothing will be resent automatically.';

  @override
  String get animal_deactivated =>
      'Animal deactivated. Its history is preserved.';

  @override
  String animal_deactivate_title(String p1) {
    return 'Deactivate $p1';
  }

  @override
  String get animal_deactivate_explanation =>
      'The animal will leave the active inventory. Its history, care records and observations will be preserved and can be consulted at any time.';

  @override
  String get animal_form_hint => 'Complete the animal details';

  @override
  String get animal_preview => 'Reference image';

  @override
  String get animal_choose_species => 'Select a species';

  @override
  String get animal_choose_date => 'Choose birth date';

  @override
  String get animal_more => 'More options';

  @override
  String get animal_edit => 'Edit details';

  @override
  String get animal_deactivate => 'Deactivate';

  @override
  String get animal_not_available => 'Unavailable\nComing soon';

  @override
  String get animal_breed_label => 'Breed';

  @override
  String get animal_birth_label => 'Birth date';

  @override
  String get animal_title => 'Register animal';

  @override
  String get animal_detail => 'Animal profile';

  @override
  String get animal_back => 'Back';

  @override
  String get animal_farm => 'Farm';

  @override
  String get animal_species => 'Species';

  @override
  String get animal_sex => 'Sex';

  @override
  String get animal_select => 'Select';

  @override
  String get animal_code => 'Code (optional)';

  @override
  String get animal_auto => 'Leave blank: the server generates the code';

  @override
  String get animal_name => 'Name (optional)';

  @override
  String get animal_breed => 'Breed (optional)';

  @override
  String get animal_birth => 'Birth date (optional)';

  @override
  String get animal_date => 'YYYY-MM-DD';

  @override
  String get animal_save => 'Save animal';

  @override
  String get animal_invalid => 'Check this field.';

  @override
  String get animal_general => 'General information';

  @override
  String get animal_unknown => 'Not provided';

  @override
  String get animal_male => 'Male';

  @override
  String get animal_female => 'Female';

  @override
  String get animal_unspecified => 'Unknown';

  @override
  String get animal_duplicate =>
      'This code is already reserved. Use another one.';

  @override
  String get animal_limit => 'No inventory slots available for a new animal.';

  @override
  String get animal_validation => 'Check the form fields.';

  @override
  String get animal_forbidden =>
      'You do not have permission for this resource.';

  @override
  String get animal_missing => 'The animal is not available.';

  @override
  String get animal_network => 'Could not connect. Retry the query.';

  @override
  String get animal_uncertain =>
      'Registration is unconfirmed. Check inventory before starting another registration. It will not be resent automatically.';

  @override
  String get animal_error => 'Could not complete the operation.';

  @override
  String get animal_capacity => 'Capacity will be checked again before saving.';

  @override
  String get animal_photo =>
      'Placeholder image. Image upload is not available.';

  @override
  String get animal_pending =>
      'Clinical and editing actions are not available in this batch.';

  @override
  String get animal_acknowledge =>
      'I checked inventory - Allow a new manual attempt';

  @override
  String get care_latest => 'Latest attention';

  @override
  String get care_unavailable => 'The latest attention could not be loaded.';

  @override
  String get care_empty => 'No attentions have been recorded.';

  @override
  String get care_date => 'Date *';

  @override
  String get care_reason => 'Reason *';

  @override
  String get care_description => 'Description *';

  @override
  String get care_form_sub => 'Save the care record and its instructions';

  @override
  String get care_save => 'Save attention';

  @override
  String get care_uncertain =>
      'The result could not be confirmed. Do not submit again: return to the animal and check with the person responsible before another attempt.';

  @override
  String get care_detail => 'Attention details';

  @override
  String get care_summary => 'Attention summary';

  @override
  String get care_related => 'Related attention';

  @override
  String get care_date_read => 'Date';

  @override
  String get care_history => 'Care history';

  @override
  String get care_view_all => 'View all';

  @override
  String care_animal_context(String p1, String p2) {
    return '$p1 · $p2';
  }

  @override
  String care_byline(String p1, String p2) {
    return '$p1 · $p2';
  }

  @override
  String get care_vet => 'Attending veterinarian';

  @override
  String get care_treatments => 'Treatments provided';

  @override
  String get care_no_treatments =>
      'No treatments were recorded for this visit.';

  @override
  String get care_vaccinations => 'Vaccinations administered';

  @override
  String get care_no_vaccinations =>
      'No vaccinations were recorded for this visit.';

  @override
  String get care_instructions => 'Care instructions';

  @override
  String get care_no_instructions =>
      'No care instructions were recorded for this visit.';

  @override
  String care_view_all_count(int p1) {
    return 'View all ($p1)';
  }

  @override
  String get lk_all_farms => 'All farms';

  @override
  String get lk_filter_farm => 'Farm';

  @override
  String get care_animal => 'Animal *';

  @override
  String get care_description_hint => 'Describe the care provided';

  @override
  String get care_farmer => 'Farmer *';

  @override
  String get care_no_farmers => 'There are no linked farmers.';

  @override
  String get care_reason_hint => 'E.g. General checkup';

  @override
  String get care_select_animal => 'Select animal';

  @override
  String get care_select_farmer => 'Select farmer';

  @override
  String get care_target_required => 'Select the farmer and animal.';

  @override
  String get fv_subtitle => 'Scheduled visits for your farms';

  @override
  String get fv_empty => 'Your upcoming visits will appear here';

  @override
  String get fv_type => 'Activity type';

  @override
  String get fv_control => 'Follow-up';

  @override
  String get lk_my_day => 'MY DAY';

  @override
  String get lk_home_sub => 'Your links, all in one place';

  @override
  String get lk_linked_farmers => 'linked farmers';

  @override
  String get lk_review_invites => 'Review them to start collaborating';

  @override
  String get lk_shortcuts => 'Quick access';

  @override
  String get lk_upcoming_empty => 'Your upcoming visits will appear here';

  @override
  String get lk_agenda_soon => 'Agenda coming soon';

  @override
  String get lk_veterinarian_role => 'Veterinarian';

  @override
  String get lk_farmer_role => 'Farmer';

  @override
  String get acct_sub => 'Details and preferences';

  @override
  String get acct_account => 'Account';

  @override
  String get acct_plan => 'My subscription';

  @override
  String get acct_plan_sub => 'Review your plan and subscription status.';

  @override
  String get acct_edit => 'Edit profile';

  @override
  String get acct_edit_sub => 'Update your photo and personal details.';

  @override
  String get acct_preferences => 'Preferences';

  @override
  String get acct_notifications => 'Notifications';

  @override
  String get acct_notifications_sub =>
      'Choose the notifications you want to receive.';

  @override
  String get acct_legal => 'Help and legal';

  @override
  String get acct_help => 'Help and contact';

  @override
  String get acct_help_sub => 'Find answers or contact us.';

  @override
  String get acct_terms => 'Terms and conditions';

  @override
  String get acct_terms_sub => 'Read the ANITEC terms of use.';

  @override
  String get acct_privacy => 'Privacy policy';

  @override
  String get acct_privacy_sub =>
      'Learn how your information is used and protected.';

  @override
  String get acct_edit_photo => 'Edit photo';

  @override
  String get acct_more => 'View more';

  @override
  String get lk_visits_today => 'visits today';

  @override
  String get lk_agenda_today => 'Today’s agenda';

  @override
  String get lk_view_agenda => 'View agenda';

  @override
  String get lk_today_empty => 'Today’s visits will appear here';

  @override
  String get lk_visit => 'Visit';

  @override
  String get lk_visit_completed => 'Completed';

  @override
  String get lk_visit_cancelled => 'Cancelled';

  @override
  String get lk_visit_scheduled => 'Scheduled';

  @override
  String get lk_action_soon => 'Coming soon';

  @override
  String get lk_care_history => 'Care history';

  @override
  String get lk_care_unavailable => 'Care history is not available yet.';

  @override
  String get lk_schedule => 'Schedule visit';

  @override
  String get lk_record_care => 'Record care';

  @override
  String get lk_vets => 'Veterinarians';

  @override
  String get lk_vets_sub => 'Manage who can care for your livestock';

  @override
  String get lk_invite => 'Invite veterinarian';

  @override
  String get lk_invite_sub => 'The link becomes active once accepted';

  @override
  String get lk_email => 'Email address';

  @override
  String get lk_email_hint => 'veterinarian@email.com';

  @override
  String get lk_email_error => 'Enter a valid email of up to 150 characters.';

  @override
  String get lk_safety =>
      'Sending an invitation does not grant access. You can revoke access after acceptance.';

  @override
  String get lk_send => 'Send invitation';

  @override
  String get lk_linked => 'Linked';

  @override
  String get lk_remove => 'Remove';

  @override
  String get lk_invitations => 'Invitations';

  @override
  String get lk_requests => 'Linking requests';

  @override
  String get lk_accept => 'Accept';

  @override
  String get lk_reject => 'Reject';

  @override
  String get lk_farmers => 'Farmers';

  @override
  String get lk_search => 'Search farmers';

  @override
  String get lk_active => 'Active link';

  @override
  String get lk_pending => 'Pending invitations';

  @override
  String get lk_all => 'View all';

  @override
  String get lk_no_links => 'There are no active links yet.';

  @override
  String get lk_no_requests => 'There are no pending invitations.';

  @override
  String get lk_farmer_sub => 'Linked farmer';

  @override
  String lk_counts(int p1, int p2) {
    return '$p1 animals · $p2 farms';
  }

  @override
  String lk_farm_animals(int p1) {
    return '$p1 animals';
  }

  @override
  String get lk_farms => 'Farms';

  @override
  String lk_since(String p1) {
    return 'Since $p1';
  }

  @override
  String lk_date(String p1) {
    return 'Invited on $p1';
  }

  @override
  String get lk_request_detail =>
      'Invites you to help care for their livestock.';

  @override
  String lk_capacity(int p1, int p2) {
    return '$p1 / $p2 linked farmers';
  }

  @override
  String get lk_loading => 'Loading…';

  @override
  String get lk_reload => 'Refresh';

  @override
  String get lk_cancel => 'Cancel';

  @override
  String get lk_remove_title => 'Remove veterinarian access?';

  @override
  String get lk_remove_info =>
      'They will lose access to your livestock. Existing history is preserved.';

  @override
  String get lk_sent => 'Invitation saved. The link is awaiting acceptance.';

  @override
  String get lk_unconfirmed =>
      'Invitation saved; email delivery could not be confirmed. The link is not active yet.';

  @override
  String get lk_accepted => 'Invitation accepted. Refreshing links.';

  @override
  String get lk_rejected => 'Invitation rejected.';

  @override
  String get lk_revoked => 'Access revoked.';

  @override
  String get lk_network => 'Could not connect. Check your connection.';

  @override
  String get lk_denied => 'You do not have access to this operation.';

  @override
  String get lk_session => 'Your session is unavailable. Sign in again.';

  @override
  String get lk_duplicate =>
      'A pending invitation or active link already exists. Refresh before continuing.';

  @override
  String get lk_limit => 'The plan linking limit has been reached.';

  @override
  String get lk_recipient =>
      'This recipient cannot be invited. Check the email with the veterinarian.';

  @override
  String get lk_conflict =>
      'The invitation changed or expired. Refresh to check its status.';

  @override
  String get lk_not_found =>
      'This resource is no longer available. Refresh the list.';

  @override
  String get lk_retry_after => 'Too many requests. Wait before trying again.';

  @override
  String get lk_error =>
      'The operation could not be completed. Refresh to check its status.';

  @override
  String get lk_uncertain =>
      'The result could not be confirmed. Check its status before another operation; it will not be repeated automatically.';

  @override
  String get lk_ack => 'I checked the status; allow another operation';

  @override
  String get lk_no_match => 'No matches found.';

  @override
  String get lk_no_farms => 'No farms are available in this response.';

  @override
  String get lk_detail_lost =>
      'This farmer is no longer in the available links.';

  @override
  String get lk_new_invite => 'Prepare another invitation';

  @override
  String get lk_home => 'Home';

  @override
  String get lk_profile => 'My account';

  @override
  String get lk_agenda => 'Schedule';

  @override
  String get lk_clinical_later =>
      'Clinical care will be available in a later phase.';

  @override
  String get lk_sent_receipt => 'Last invitation confirmed in this session';

  @override
  String get lk_pending_status => 'Status when sent: pending';

  @override
  String get lk_logout => 'Sign out';

  @override
  String get lk_outgoing_unavailable =>
      'Sent invitations cannot be retrieved from this screen.';

  @override
  String lk_capacity_label(int p1, int p2) {
    return 'Plan capacity: $p1 / $p2 farmers';
  }

  @override
  String get lk_access_active => 'Active access';

  @override
  String get lk_establishment => 'Farm or establishment';

  @override
  String get lk_view_animals => 'View animals';

  @override
  String get lk_their_animals => 'Their animals';

  @override
  String get lk_no_animals => 'No animals match this query.';

  @override
  String get lk_all_species => 'All';

  @override
  String lk_animals(int p1) {
    final intl.NumberFormat p1NumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String p1String = p1NumberFormat.format(p1);

    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1String animals',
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
      other: '$p1String farms',
      one: '$p1String farm',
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
      other: '$p1String linked',
      one: '$p1String linked',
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
      other: '$p1String pending invitations',
      one: '$p1String pending invitation',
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
      other: '$p1String active animals - All farms',
      one: '$p1String active animal - All farms',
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
      other: '$p1String active animals - This farm',
      one: '$p1String active animal - This farm',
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
      other: '$p1String results',
      one: '$p1String result',
    );
    return '$_temp0';
  }

  @override
  String get ls_inventory => 'My livestock';

  @override
  String get ls_future =>
      'Clinical and linking features are not integrated yet.';

  @override
  String get ls_pending => 'Coming later';

  @override
  String ls_capacity(int p1, int p2, int p3) {
    return 'Active: $p1 / $p2 - Available slots: $p3';
  }

  @override
  String get ls_error => 'Could not update. Try refreshing.';

  @override
  String get ls_stale => 'Previous data; update not confirmed.';

  @override
  String get ls_all => 'All statuses';

  @override
  String get ls_active => 'Active';

  @override
  String get ls_inactive => 'Inactive';

  @override
  String get ls_sold => 'Sold';

  @override
  String get ls_dead => 'Deceased';

  @override
  String get ls_refresh => 'Refresh';

  @override
  String get ls_search => 'Search by code or name';

  @override
  String get ls_all_farms => 'All my farms';

  @override
  String get ls_all_species => 'All species';

  @override
  String get ls_farms => 'My farms';

  @override
  String get ls_no_farms => 'No farms yet. Add a farm.';

  @override
  String get ls_no_location => 'Location not recorded';

  @override
  String get ls_no_species => 'The species catalog is empty.';

  @override
  String get ls_no_results => 'No results';

  @override
  String get ls_no_animals => 'No active animals yet';

  @override
  String get ls_animals_pending =>
      'Animal registration and details are planned for a later batch.';

  @override
  String get ls_add_farm => 'Add farm';

  @override
  String get ls_close => 'Close';

  @override
  String get ls_name => 'Name';

  @override
  String get ls_location => 'Location';

  @override
  String get ls_uncertain =>
      'Result unconfirmed. Close and refresh farms before trying again.';

  @override
  String get ls_form_error => 'Could not save. Check the fields and try again.';

  @override
  String get ls_save => 'Save';

  @override
  String get ls_cancel => 'Cancel';

  @override
  String get ls_selected_farm => 'Selected farm';

  @override
  String get ls_my_farm => 'MY FARM';

  @override
  String ls_greeting(String p1) {
    return 'Hello, $p1';
  }

  @override
  String get ls_subtitle => 'Check your livestock updates';

  @override
  String get ls_avatar => 'Profile placeholder image';

  @override
  String get ls_tab_home => 'Home';

  @override
  String get ls_tab_cattle => 'Livestock';

  @override
  String get ls_tab_vets => 'Veterinarians';

  @override
  String get ls_tab_profile => 'My account';

  @override
  String get ls_register_animal => 'Register animal';

  @override
  String get ls_loading => 'Loading data…';

  @override
  String get ls_loading_inventory => 'Loading inventory…';

  @override
  String get ls_saving => 'Saving farm…';

  @override
  String ls_capacity_compact(int p1, int p2, int p3) {
    return 'Global capacity $p1/$p2 - Available slots: $p3';
  }

  @override
  String get ls_metric_active => 'active animals';

  @override
  String get ls_metric_remaining => 'available slots';

  @override
  String get ls_quick_actions => 'Quick actions';

  @override
  String get ls_open_inventory => 'View inventory';

  @override
  String get ls_empty_search_hint => 'Try another code, name or filter.';

  @override
  String get ls_empty_inventory_hint =>
      'Animals in this scope will appear here.';

  @override
  String get ls_clear_filters => 'Clear filters';

  @override
  String get ls_farm_hint =>
      'Organize your inventory by farm. Location is optional.';

  @override
  String get ls_name_help => 'Required - Maximum 150 characters';

  @override
  String get ls_location_help => 'Optional - Maximum 255 characters';

  @override
  String get ls_name_error => 'Enter a name with 1 to 150 characters.';

  @override
  String get ls_location_error => 'Location allows up to 255 characters.';

  @override
  String get ls_badge_active => 'Active';

  @override
  String get ls_badge_inactive => 'Inactive';

  @override
  String get ls_badge_sold => 'Sold';

  @override
  String get ls_badge_dead => 'Deceased';

  @override
  String get ls_register_short => 'Register animal';

  @override
  String get ls_coming_soon => 'Coming soon';

  @override
  String get ls_partial_error => 'Some information could not be updated.';

  @override
  String get ls_capacity_error => 'Capacity not updated.';

  @override
  String get ls_farms_error => 'Farm list not updated.';

  @override
  String get ls_species_error => 'Species not updated.';

  @override
  String get ls_farm_error => 'Farm details not updated.';

  @override
  String get ls_inventory_error => 'Inventory not updated.';

  @override
  String get ls_retry => 'Retry';

  @override
  String get ls_invite_vet => 'Invite veterinarian';

  @override
  String get ls_upcoming_visits => 'Upcoming visits';

  @override
  String get ls_view_visits => 'View visits';

  @override
  String get ls_visits_neutral =>
      'Upcoming visits are not yet available for ranchers.';

  @override
  String get ls_recent_indications => 'Recent instructions';

  @override
  String get ls_indications_neutral => 'Your instructions will appear here';

  @override
  String get ls_available_later => 'Available soon.';

  @override
  String get obs_title => 'Observations';

  @override
  String get obs_add => 'Add observation';

  @override
  String obs_all(int p1) {
    return 'View all ($p1)';
  }

  @override
  String get obs_hint => 'Note changes in the animal’s behaviour or condition';

  @override
  String get obs_info =>
      'Describe what you have noticed about your animal. This note will remain in its profile.';

  @override
  String get obs_label => 'Observation *';

  @override
  String get obs_invalid => 'Enter an observation with content.';

  @override
  String get obs_save => 'Save observation';

  @override
  String get obs_empty => 'There are no observations yet.';

  @override
  String get obs_read_error => 'Could not load observations.';

  @override
  String get obs_save_error => 'Could not save the observation.';

  @override
  String get obs_uncertain =>
      'Registration is unconfirmed. Check observations before deciding on another attempt. It will not be resent automatically.';

  @override
  String get obs_check => 'Check observations';

  @override
  String get obs_allow => 'I checked the list: allow a new manual attempt';

  @override
  String get obs_saving => 'Saving observation&#8230;';

  @override
  String get obs_placeholder => 'Write your observation here&#8230;';

  @override
  String get obs_all_unknown => 'View all';

  @override
  String get reg_password_bytes =>
      'A new password must use at most 72 UTF-8 bytes. It is never truncated.';

  @override
  String get reg_password_complexity =>
      'Use at least 8 characters, an uppercase letter, a lowercase letter, a number and a symbol.';

  @override
  String get reg_confirmation_error => 'Passwords do not match.';

  @override
  String get reg_terms_error => 'Accept the terms to continue.';

  @override
  String get reg_otp_error => 'Enter exactly six digits from 0 to 9.';

  @override
  String get reg_context_error =>
      'Check the password (maximum 256 characters).';

  @override
  String get reg_fields_error =>
      'Check the name, last name, email and indicated fields.';

  @override
  String get reg_existing =>
      'An account with this email already exists. Sign in or continue verification from sign in.';

  @override
  String get reg_expired => 'The code expired. Request another when available.';

  @override
  String get reg_attempts =>
      'This code is no longer usable. Request another when available.';

  @override
  String get reg_invalid_code =>
      'Could not verify the code. Check all six digits.';

  @override
  String get reg_wait => 'Wait a moment before trying again.';

  @override
  String get reg_not_pending =>
      'Could not continue verification. You can return to sign in.';

  @override
  String get reg_unavailable =>
      'Could not prepare the email request. The operation is not confirmed.';

  @override
  String get reg_uncertain =>
      'The result could not be confirmed. Do not retry automatically; you can continue from sign in.';

  @override
  String get reg_error => 'Could not complete the request.';

  @override
  String get reg_pending => 'Email delivery is unconfirmed.';

  @override
  String get reg_generic_resend =>
      'Request received; a new code is not confirmed.';

  @override
  String get reg_authorized_resend =>
      'Resend requested. Delivery is unconfirmed.';

  @override
  String get reg_change_notice =>
      'Use another email for a new registration. The previous account is not changed or deleted.';

  @override
  String reg_remaining(int p1) {
    return 'Remaining resends reported by the server: $p1';
  }

  @override
  String reg_wait_seconds(int p1) {
    return 'Resend in $p1 s';
  }

  @override
  String get reg_names => 'First name';

  @override
  String get reg_last_names => 'Last name';

  @override
  String get reg_email => 'Email';

  @override
  String get reg_password => 'Password';

  @override
  String get reg_confirmation => 'Confirm password';

  @override
  String get reg_terms => 'Terms and conditions';

  @override
  String get reg_create => 'Create account';

  @override
  String get reg_login => 'Sign in';

  @override
  String get reg_login_prompt => 'Already have an account? ';

  @override
  String get reg_rancher => 'Rancher';

  @override
  String get reg_vet => 'Veterinarian';

  @override
  String get reg_code_prompt => 'Enter the verification code for';

  @override
  String get reg_expiry => 'Valid for 10 minutes from issuance.';

  @override
  String get reg_verify_title => 'Verify your\nemail';

  @override
  String get reg_verify => 'Verify email';

  @override
  String get reg_no_code => 'Did not receive a code? ';

  @override
  String get reg_resend => 'Resend code';

  @override
  String get reg_change => 'Use another email';

  @override
  String get reg_illustration => 'Hand holding a key';

  @override
  String get welcome_heading => 'Manage your animals’ well-being';

  @override
  String get welcome_description =>
      'Manage your livestock, connections and veterinary care in one place.';

  @override
  String get welcome_sign_in => 'Sign in';

  @override
  String get welcome_register => 'Sign up';

  @override
  String get reg_verified => 'Email verified. Sign in to continue.';

  @override
  String get reg_continue => 'Continue verification';

  @override
  String get reg_title => 'Join\nANITEC!';

  @override
  String get reg_otp_label => 'Verification code, six digits';

  @override
  String get reg_resend_dialog_title => 'Confirm resend';

  @override
  String get reg_resend_dialog_copy =>
      'Enter this account password to request another code.';

  @override
  String get reg_cancel => 'Cancel';

  @override
  String get auth_title => 'Sign\nin';

  @override
  String get auth_illustration => 'Hand holding a phone';

  @override
  String get auth_email => 'Email';

  @override
  String get auth_email_hint => 'you@example.com';

  @override
  String get auth_password => 'Password';

  @override
  String get auth_toggle_password => 'Show or hide password';

  @override
  String get auth_forgot => 'Forgot password';

  @override
  String get auth_remember => 'Keep me signed in';

  @override
  String get auth_access => 'Sign in';

  @override
  String get auth_loading => 'Connecting…';

  @override
  String get auth_signup_prompt => '\"Need an account? \"';

  @override
  String get auth_signup => 'Register';

  @override
  String get auth_credentials =>
      'Incorrect email or password, or account unavailable.';

  @override
  String get auth_relogin => 'Your session is no longer valid. Sign in again.';

  @override
  String get auth_forbidden => 'You are not authorized for this operation.';

  @override
  String get auth_network =>
      'Could not connect. Authorization has not been confirmed. You can retry.';

  @override
  String get auth_storage =>
      'Could not secure or clear the session. Check device storage.';

  @override
  String get auth_invalid_response => 'Invalid authentication response.';

  @override
  String get auth_server => 'Service unavailable. Try again later.';

  @override
  String get auth_demo => 'Business features: demo without integration.';

  @override
  String get auth_demo_register =>
      'Registration and verification are demos. Sign in with an enabled account.';

  @override
  String get auth_recovery => 'Password recovery is unavailable in this phase.';

  @override
  String get auth_logout_ok => 'Signed out. Server revocation confirmed.';

  @override
  String get auth_logout_failed =>
      'Signed out locally; remote revocation could not be confirmed.';

  @override
  String get auth_restore => 'Retry session restoration';

  @override
  String get auth_logout_incomplete =>
      'Could not complete sign out. Retry before closing the app.';

  @override
  String get auth_logout_remote_only =>
      'Server sign out confirmed; local cleanup incomplete. Retry.';

  @override
  String get auth_retry_logout => 'Retry sign out';

  @override
  String get cl_treatment_title => 'Treatment Performed';

  @override
  String get cl_vaccine_title => 'Vaccine Administered';

  @override
  String get cl_care_title => 'Add Care Instruction';

  @override
  String get cl_add_treatment => 'Add treatment';

  @override
  String get cl_add_vaccine => 'Add vaccine';

  @override
  String get cl_add_care => 'Add care instruction';

  @override
  String get cl_draft_heading => 'Describe the care the farmer should provide';

  @override
  String get cl_form_notice => 'Always explain the case clearly to the farmer.';

  @override
  String get cl_treatment_name => 'Treatment or procedure name';

  @override
  String get cl_treatment_hint => 'E.g. Wound cleaning';

  @override
  String get cl_treatment_date => 'Date performed';

  @override
  String get cl_treatment_detail => 'Treatment details';

  @override
  String get cl_treatment_detail_hint =>
      'Describe what was done during the treatment';

  @override
  String get cl_vaccine_name => 'Vaccine name';

  @override
  String get cl_vaccine_hint => 'E.g. Rabies vaccine';

  @override
  String get cl_vaccine_date => 'Date administered';

  @override
  String get cl_vaccine_notes => 'Notes (optional)';

  @override
  String get cl_vaccine_notes_hint => 'Add details about the vaccination';

  @override
  String get cl_care_content => 'Care instruction';

  @override
  String get cl_care_hint => 'Write a specific instruction for the farmer';

  @override
  String get cl_date_hint => 'Select a date';

  @override
  String get cl_treatment_detail_error => 'Describe the treatment performed.';

  @override
  String get cl_care_content_error =>
      'Enter an instruction of up to 4,000 characters.';

  @override
  String cl_care_limit(int p1) {
    return 'You can add up to $p1 care instructions per visit record.';
  }

  @override
  String get cl_edit => 'Edit';

  @override
  String get cl_remove => 'Remove';

  @override
  String get cl_add => 'Add';

  @override
  String get cl_plus_add => '+ Add';

  @override
  String get cl_save => 'Save';

  @override
  String get cl_view_items => 'View care instructions';

  @override
  String get cl_care_list => 'Recommended care';

  @override
  String get cl_read_only =>
      'These instructions were recorded by the veterinarian. You can read them here.';

  @override
  String get cl_staging_unavailable =>
      'Treatments, vaccinations, and care instructions are not available in this environment yet. You can still record basic care.';

  @override
  String get cl_item_uncertain =>
      'Saving could not be confirmed. Check the updated list before trying again.';

  @override
  String get cl_reconcile => 'Check the animal’s medical history';

  @override
  String get calendar_previous => 'Previous month';

  @override
  String get calendar_next => 'Next month';

  @override
  String get calendar_today => 'Today';

  @override
  String care_date_help(String p1) {
    return 'Select $p1 or an earlier date.';
  }

  @override
  String get care_date_required => 'Select the date of care.';

  @override
  String get care_date_invalid => 'The date of care is invalid.';

  @override
  String get care_date_future => 'The date of care cannot be in the future.';

  @override
  String get care_title_required => 'A reason is required.';

  @override
  String get care_title_limit => 'The reason can be up to 150 characters.';

  @override
  String get care_title_rejected => 'Check the reason for care.';

  @override
  String get care_description_required => 'A description is required.';

  @override
  String get care_server_date =>
      'The server rejected a clinical date. Check the dates of care, treatments and vaccinations.';

  @override
  String get care_server_validation =>
      'The server rejected some details. Check the fields before saving.';

  @override
  String get care_save_network => 'The connection was lost while saving.';

  @override
  String get cl_name_required => 'A name is required.';

  @override
  String get cl_treatment_date_error =>
      'The treatment date is invalid. Choose an allowed date.';

  @override
  String get cl_vaccine_date_error =>
      'The vaccination date is invalid. Choose an allowed date.';

  @override
  String get cl_component_rejected => 'Check the details for this item.';

  @override
  String cl_text_rejected(int p1) {
    return 'The change exceeds the $p1-character limit. Your previous text was kept.';
  }

  @override
  String cl_text_over_limit(int p1) {
    return 'Shorten the text to $p1 characters to save.';
  }

  @override
  String get cl_text_interface_limit => 'App limit';

  @override
  String cl_text_count(int p1, int p2) {
    return '$p1/$p2';
  }

  @override
  String cl_text_count_accessible(int p1, int p2) {
    return '$p1 of $p2 characters';
  }

  @override
  String get cl_text_adjust => 'Shorten the text to the displayed limit.';

  @override
  String get cl_care_content_required => 'A care instruction is required.';

  @override
  String get clinical_more => 'Load more';

  @override
  String get clinical_recent_empty => 'There are no care instructions yet.';

  @override
  String get cl_visit_duplicate =>
      'This visit already has a care record. Check the animal profile.';

  @override
  String get cl_visit_unavailable =>
      'This visit is no longer available for recording care.';

  @override
  String get cl_edit_attention => 'Edit care record';

  @override
  String get cl_edit_sub => 'Update the date, reason and description';

  @override
  String get cl_edit_existing => 'Recorded components · read only';

  @override
  String get cl_edit_conflict =>
      'The care record changed since you opened it. Open the current version before editing again.';

  @override
  String get cl_edit_reload => 'Open current version';

  @override
  String get vis_pending => 'Pending';

  @override
  String get vis_overdue => 'Overdue';

  @override
  String get vis_status_unavailable => 'Status unavailable';

  @override
  String get vis_agenda => 'My agenda';

  @override
  String get vis_agenda_sub => 'Organize your visits';

  @override
  String get vis_detail => 'Visit details';

  @override
  String get vis_information => 'Information';

  @override
  String get vis_farmer => 'Farmer';

  @override
  String get vis_animal => 'Animal';

  @override
  String get vis_reason => 'Reason for the visit';

  @override
  String get vis_reason_hint => 'E.g. General check-up';

  @override
  String get vis_date => 'Date';

  @override
  String get vis_time => 'Time';

  @override
  String get vis_hour => 'Hour (0–23)';

  @override
  String get vis_minute => 'Minutes';

  @override
  String get vis_date_hint => 'dd/mm/yyyy';

  @override
  String get vis_select => 'Select';

  @override
  String get vis_access_only => 'Only farmers with active access';

  @override
  String get vis_private_agenda =>
      'The visit will be saved in your veterinary agenda.';

  @override
  String get vis_save => 'Save visit';

  @override
  String get vis_save_short => 'Save';

  @override
  String get vis_reschedule => 'Reschedule visit';

  @override
  String get vis_reschedule_uncertain =>
      'The new time could not be confirmed. Check the agenda before trying again.';

  @override
  String get vis_reschedule_conflict =>
      'The visit changed or the new time could not be confirmed. The agenda was refreshed.';

  @override
  String get vis_view_attention => 'View care record';

  @override
  String get vis_saving => 'Saving visit…';

  @override
  String get vis_saved => 'Visit scheduled.';

  @override
  String get vis_read_error => 'Could not load visits. Retry when connected.';

  @override
  String get vis_missing =>
      'The visit is no longer available in your authorized agenda.';

  @override
  String get vis_invalid =>
      'Select an authorized farmer and animal, enter a reason of 1 to 255 characters, and choose a valid future date and time.';

  @override
  String get vis_uncertain =>
      'Could not confirm whether the visit was saved. Check the agenda before another operation. It will not be retried automatically.';

  @override
  String get vis_check => 'Check the day’s agenda';

  @override
  String get vis_ack => 'I reviewed the agenda; allow another operation';

  @override
  String get vis_choose => 'Choose';

  @override
  String get vis_previous => 'Previous dates';

  @override
  String get vis_next => 'Next dates';

  @override
  String get startup_title => 'Getting ANITEC ready';

  @override
  String get startup_connecting => 'We are connecting to our server.';

  @override
  String get startup_cold_hint =>
      'If the server was idle, connecting may take about a minute.';

  @override
  String get startup_thanks => 'Thank you for your patience.';

  @override
  String get startup_footer => 'ANITEC · We care for what matters';

  @override
  String get startup_error_title => 'Could not connect to ANITEC';

  @override
  String get startup_network_error =>
      'The connection could not be completed. Check your internet connection and try again.';

  @override
  String get startup_server_error =>
      'The server is temporarily unavailable. Try again in a moment.';

  @override
  String get care_schedule_followup => 'Schedule follow-up';
}
