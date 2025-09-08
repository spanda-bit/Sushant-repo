public class customAccountDBDetailsController {
    
    @AuraEnabled
    public static String getDBRecordId(String accId){
      /*  List<Account> dbId = [SELECT DNBoptimizer__DnBCompanyRecord__c FROM Account WHERE Id = :accId];
        
        return dbId.size() > 0 ? dbId[0].DNBoptimizer__DnBCompanyRecord__c : null;*/
        return null;
    }
    
}