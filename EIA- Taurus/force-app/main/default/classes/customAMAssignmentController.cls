public class customAMAssignmentController {
    
    @AuraEnabled
    public static Boolean getType(String accId){
        Account acc = [SELECT Id, Name, Type FROM Account WHERE Id = :accId];
        return acc.Type == 'Client' ? true : false;
    }
    
    @AuraEnabled
    public static void updateAcc(String accId){
        Account acc = [SELECT AM_Assignment_components_met__c, Tier_Level__c, Proffesional_Account_Manager__c FROM Account WHERE Id = :accId];
        User usr = [SELECT Id FROM User WHERE Name = 'Marketing Operations'];
        if(acc.Tier_Level__c == null){
            acc.AM_Assignment_components_met__c = true;
            acc.Proffesional_Account_Manager__c = usr.Id;
            acc.Tier_Level__c = 'Tier 4';
            update acc;
        } else {
            acc.AM_Assignment_components_met__c = true;
            acc.Proffesional_Account_Manager__c = usr.Id;
            update acc;
        }
    }
    
}