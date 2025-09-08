public without sharing class GpCrmI_SyncUpStatusController {
    
    @AuraEnabled
    public static Profile getUserInfo(String userId){
        List<Profile> profileType = [SELECT Name FROM profile
                                     WHERE Id IN (SELECT profileId FROM user WHERE Id = :userId)];
        return profileType[0]; 
    } 
    
    @AuraEnabled 
    public static Organization getOrgInfo(){
        return [SELECT IsSandbox FROM Organization LIMIT 1];
    }
    
    
    @AuraEnabled
    public static void reSyncOpportunity(String recordId){
        List<Id> records = new List<Id>();
        records.add(recordId);
        GpCrmI_OpportunityListener.syncUp(records);
    }
    
    @AuraEnabled
    public static void reSyncAccount(String recordId){
        List<Id> records = new List<Id>();
        records.add(recordId);
        GpCrmI_AccountListener.syncUp(records);
    }
    
    @AuraEnabled
    public static Boolean hasAtLeastClosedWonOpportunity(String recordId){
        return GpCrmI_AccountHelper.hasAtLeastClosedWonOpportunity(recordId);
    }
    
    @AuraEnabled
    public static Account getSyncUpStatusAccount(String recordId){
        if(!recordId.startsWith('001')) throw new AuraHandledException('[SFDC2GP] Object not supported for the record id '+recordId);
        try{
            Account acc = [SELECT Id, GPP_Last_Sent_Date__c, GPP_Last_Sync_Up_Date__c, GPP_Client_Id__c, 
                           GPP_Last_Sync_Up_Error_Message__c, GPP_Last_Pricing_Sync_Up_Date__c, 
                           GPP_Last_Pricing_Sync_Up_Error_Message__c, GPP_Sync_Up_Summary_Error_Message__c,
                           GPP_Mig_Renegotiation_Comp_Date__c, Migration_Renegotiation_Status__c 
                           FROM Account 
                           WHERE Id = :recordId];
            if(acc == null){
                throw new AuraHandledException('[SFDC2GP] Account not found by the record id '+recordId);
            }
            return acc;
        }catch(Exception e){
            throw new AuraHandledException('[SFDC2GP] Error getting ggp sync up status '+e.getMessage() + ' record id: '+recordId);
        }
    }
    
    @AuraEnabled
    public static Opportunity getSyncUpStatusOpportunity(String recordId){ 
        if(!recordId.startsWith('006')) throw new AuraHandledException('[SFDC2GP] Object not supported for the record id '+recordId);
        try{
            Opportunity opp = [SELECT Id, GPP_Last_Sent_Date__c, GP_Sync_Up_Error_Message__c, GPP_Last_Sync_Up_Date__c, 
                               Type, StageName, Account.GPP_Client_Id__c, Account.GPP_Last_Sync_Up_Date__c, 
                               Account.GPP_Last_Sent_Date__c, GPP_Last_Pricing_Sync_Up_Date__c,
                               GPP_Last_Pricing_Sync_Up_Error_Message__c, Account.GPP_Last_Pricing_Sync_Up_Date__c,
                               Account.GPP_Last_Pricing_Sync_Up_Error_Message__c, IsWon,
                               Account.GPP_Sync_Up_Summary_Error_Message__c,
                               GPP_Sync_Up_Summary_Error_Message__c, GPP_Last_Documents_Sync_Up_Date__c, 
                               GPP_Documents_Sync_Up_Error_Message__c, RecordType.DeveloperName  
                               FROM Opportunity 
                               WHERE Id = :recordId];
            if(opp == null)throw new AuraHandledException('[SFDC2GP] Opportunity not found by the record id '+recordId);
            return opp;
            
        }catch(Exception e){
            throw new AuraHandledException('[SFDC2GP] Error getting ggp sync up status '+e.getMessage() + ' record id: '+recordId);
        }
    }
    
    @AuraEnabled
    public static Boolean isOpportunityCosedWon(String recordId){
        try{
            if(recordId.startsWith('006')){
                Opportunity opp = [SELECT IsWon  FROM Opportunity WHERE Id = :recordId];
                if(opp == null){
                    throw new AuraHandledException('[SFDC2GP] Opportunity not found by the record id '+recordId);
                }
                return opp.IsWon;
            }
            return false;
            
        }catch(Exception e){
            throw new AuraHandledException('[SFDC2GP] Error getting opportunity info '+e.getMessage() + ' record id: '+recordId);
        }
        
    }
    
}