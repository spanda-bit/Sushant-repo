trigger GpCrmI_CountryExpansionListener on CPQ_Revamp__e (after insert) {
    List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>();
    for(CPQ_Revamp__e event : Trigger.New){    
        logs.add(GpCrmI_Logger.info('Country expansion platform event received', event.Account_Id__c , 'CPQ_Revamp__e', 'Country expansion', false));
    }
    insert logs;
}