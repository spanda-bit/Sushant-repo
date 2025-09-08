/**
 * @last modified on  : 11-20-2024
 * @last modified by  : Maciej Konczal
 **/
trigger AccountTrigger on Account(
  before insert,
  before update,
  after insert,
  after update
) {
  if (!AccountTriggerHandler.ACCOUNT_TRIGGER_ENABLED) {
    return;
  }

  if (Trigger.isBefore) {
    if (Trigger.isInsert) {
      
    } else if (Trigger.isUpdate) {
      //AccountTriggerHandler.validateAddress(Trigger.new, Trigger.oldMap);
      //AccountTriggerHandler.validateAddress(AccountTriggerHandler.filterRecordsOnUpdateValidateAddress((List<Account>) Trigger.new, (Map<Id, Account>) Trigger.oldMap), true);
    }
  } else if (Trigger.isAfter) {
    if (Trigger.isInsert) {
      AccountTriggerHandler.newChildAccount(Trigger.new);
      AccountTriggerHandler.validateAddress(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isUpdate) {
        AccountTriggerHandler.validateAddress(Trigger.new, Trigger.oldMap);
      for (Account ac : Trigger.new) {
        if (ac.ParentId != Trigger.oldMap.get(ac.id).ParentId) {
          AccountTriggerHandler.updateChildAccount(Trigger.new, Trigger.oldMap);
        }
      }
    }
  }
}