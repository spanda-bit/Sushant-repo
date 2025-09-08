trigger SBQQQuoteLine on SBQQ__QuoteLine__c (after insert) {
    If(Trigger.isAfter && Trigger.isInsert) {
            //SBQQQuoteLineTriggerHandler.updateQuoteLineBasedOnProduct(Trigger.new);
    }
}
//Deprecated/disabled by Tony Clinton as part of CPQ 2.0 deploymnet as it relates to retired "Quote Line Tier" functionality built by Appluent