public class quoteTierCreationController {
    @AuraEnabled
    public static List<SBQQ__QuoteLine__c> getQuoteLineRecords(String quoteId){
        Set<String> removeProductFromList = New Set<String>{'Business Travel Insurance','Mandatory Office Space, Monthly','Annual Tax Filing Fee','One-Time Pension Plan Setup','One-time Transition Admin Fee','Tax Filing Fee, Annual','Wiring Fee','Worker\'s Compensation, On Hire and Annually'};
        
        system.debug(quoteId);
        Map<Id,SBQQ__QuoteLine__c> quoteLineMap=new Map<Id,SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c> quoteLineList=[Select Id,SBQQ__Product__c,  SBQQ__Product__r.Name,SBQQ__Quote__c
                                                    from
                                                    SBQQ__QuoteLine__c
                                                    where SBQQ__Quote__c =: quoteId AND SBQQ__Product__c !=Null
                                               		AND SBQQ__Product__r.Name !=: removeProductFromList];
        for(SBQQ__QuoteLine__c sbq:quoteLineList){
            if(sbq.SBQQ__Product__c !=Null){
            quoteLineMap.put(sbq.SBQQ__Product__c,sbq);
            }
        }
        system.debug(quoteLineMap.keyset());
        return quoteLineMap.values();
    }
    @AuraEnabled
    public static String getProductName(String quoteLineId){
        system.debug(quoteLineId);
        SBQQ__QuoteLine__c quoteLine=[Select Id,SBQQ__Product__c,  SBQQ__Product__r.Name,SBQQ__Quote__c
                                                    from
                                                    SBQQ__QuoteLine__c
                                                    where Id =:quoteLineId Limit 1];
        return quoteLine.SBQQ__Product__r.Name;
    }
    @AuraEnabled
    public static void saveQuoteTier(List<Quote_Line_Tiers__c> ListQuoteTier){
        Insert ListQuoteTier;
        system.debug('records Inserted'+ListQuoteTier);
    }
    

}