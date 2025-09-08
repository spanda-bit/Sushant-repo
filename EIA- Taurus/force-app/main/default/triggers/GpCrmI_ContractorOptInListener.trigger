trigger GpCrmI_ContractorOptInListener on CPQ2_Contractor_OptIn__e (after insert) {
    List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>();
    for(CPQ2_Contractor_OptIn__e event : Trigger.New){    
        logs.add(GpCrmI_Logger.info('Contractor opt in platform event received', event.Account_Id__c , 'CPQ2_Contractor_OptIn__e', 'Contractor opt in', false));
    }
    insert logs;
}