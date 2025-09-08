public class PlaybookFieldUpdates {
    @InvocableMethod (label='playbook field Updates')
    public static void runFieldUpdates(list<inputVariable> inputVariables){
        string accountId = inputVariables[0].accountId;
        string stepId = inputVariables[0].stepId;
        Account ac = [select id, ownerId, First_Opportunity_Owner__c  from Account where id =:accountId];
        String ownerid = ac.ownerid;
        date theDate = date.today();
        Id firstOpportunityOwnerId=ac.First_Opportunity_Owner__c;
        list<account_field_update__c> fieldUpdates = [select id, field_name__c, field_value__c from account_field_update__c where playbook_step__c =: stepId];
        for(account_Field_update__c acf:fieldUpdates){
            if(acf.field_value__c =='Owner'){
                ac.put(acf.field_name__c, ownerId);
            }
            //added as part CC-27
            else if(acf.field_value__c =='firstOpportunityOwnerId'){
                ac.put(acf.field_name__c,firstOpportunityOwnerId );
            }
            else if(acf.field_value__c =='Date'){
                ac.put(acf.field_name__c, theDate);
            }
            else{
                ac.put(acf.field_name__c, acf.field_Value__c);
            }
            
        }
        update ac;
        
    }
    public class inputVariable{
        @invocableVariable
        public string AccountId;
        @invocableVariable
        public string stepId;
    }
}