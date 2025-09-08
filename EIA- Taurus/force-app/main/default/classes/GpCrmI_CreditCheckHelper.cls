public class GpCrmI_CreditCheckHelper {
    public static void syncUpCreditCheck(List<Opportunity> opportunities){
        List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
        for(Opportunity opp: opportunities){
            if(opp.DNBI__DnB_Status__c != null){
                JSONGenerator gen = JSON.createGenerator(false);
                gen.writeStartObject();
                gen.writeStringField('opportunityId', opp.Id);
                gen.writeStringField('opportunityName', opp.Name);
                gen.writeStringField('accountId',opp.AccountId);
                gen.writeStringField('accountName',opp.Account.Name);
                gen.writeStringField('dnbStatus',opp.DNBI__DnB_Status__c);
                gen.writeEndObject();
                
                CrmIntegrationDto__c dto = new CrmIntegrationDto__c(AccountId__c = opp.AccountId, Payload__c=gen.getAsString(), PayloadType__c='creditCheckStatus');
                dtos.add(dto);
            }   
        }
        insert dtos;
    }
}