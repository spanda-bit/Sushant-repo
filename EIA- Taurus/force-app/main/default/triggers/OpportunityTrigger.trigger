/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-05-2024
 * @last modified by  : Maciej Konczal
 **/
trigger OpportunityTrigger on Opportunity(after update) {
    if (!OpportunityTriggerService.OPPORTUNITY_TRIGGER_ENABLED) {
        return;
    }

    List<String> accIds = new List<String>();
    List<String> quoteIds = new List<String>();
    List<String> renegAccIds = new List<String>();
    List<String> renegQuoteIds = new List<String>();
    List<Opportunity> renegOpp = new List<Opportunity>();

    List<Opportunity> closedWonOpps = new List<Opportunity>();

    for (Opportunity opp : Trigger.new) {
        //processes opp records on which the SBQQ__CreateContractedPrices__c has been changed from FALSE TO TRUE
        if (
            opp.SBQQ__CreateContractedPrices__c &&
            opp.SBQQ__CreateContractedPrices__c != Trigger.oldMap.get(opp.Id).SBQQ__CreateContractedPrices__c
        ) {
            accIds.add(opp.AccountId);
            quoteIds.add(opp.SBQQ__PrimaryQuote__c);
        }

        if (
            Consts.OPPORTUNITY.STAGE.CLOSED_WON.equals(opp.StageName) &&
            !Consts.OPPORTUNITY.STAGE.CLOSED_WON.equals(Trigger.oldMap.get(opp.Id).StageName)
        ) {
            closedWonOpps.add(opp);
        }
    }

    if (!(accIds.isEmpty() || quoteIds.isEmpty())) {
        OpportunityTriggerHelper.createMissingContractedPrices(accIds, quoteIds, 'new');
    }

    if (!closedWonOpps.isEmpty()) {
        Map<Id, Id> accountOppMap = new Map<Id, Id>();
        for (Opportunity opp : closedWonOpps) {
            accountOppMap.put(opp.AccountId, opp.Id);
        }
        OpportunityTriggerService.calculateAccountSegmentation(accountOppMap);
    }
}