import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:flutter/widgets.dart';

AccountSettingsTextsEntity getAppAccountSettingsTexts(BuildContext context) {
  final l10n = context.l10n;

  return AccountSettingsTextsEntity(
    account: l10n.account,
    guest: l10n.guest,
    youAreNotSignedIn: l10n.you_are_not_signed_in,
    changePassword: l10n.change_password,
    weWillSendALinkToX: l10n.we_will_send_a_link_to_x,
    signOutAndLoseYourData: l10n.sign_out_and_lose_your_data,
    createAnAccountBeforeSigningOut: l10n.create_an_account_before_signing_out,
    cancel: l10n.cancel,
    deleteAccount: l10n.delete_account,
    deleteYourAccount: l10n.delete_your_account,
    yourAccountWillBeDeletedForGood: l10n.your_account_will_be_deleted_for_good,
    name: l10n.name,
    changeName: l10n.change_name,
    nameCannotBeEmpty: l10n.name_cannot_be_empty,
    currentPassword: l10n.current_password,
    save: l10n.save,
  );
}
