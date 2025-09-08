public class PQT_QuoteModelUtils {
    public static QuoteModel enrichQuoteModel(QuoteModel quoteModel) {
        if (quoteModel == null || quoteModel.record == null || quoteModel.record.Id == null) {
            return quoteModel;
        }
        Id quoteId = quoteModel.record.Id;
        List<SBQQ__Quote__c> fullQuoteList = [
            SELECT Id, 
                   SBQQ__Account__r.Id, SBQQ__Account__r.Name,
                   SBQQ__Opportunity2__r.Id, SBQQ__Opportunity2__r.Name,
                   SBQQ__Pricebook__r.Id, SBQQ__Pricebook__r.Name
            FROM SBQQ__Quote__c 
            WHERE Id = :quoteId
            LIMIT 1
        ];
        if (!fullQuoteList.isEmpty()) {
            SBQQ__Quote__c fullQuoteSObject = fullQuoteList[0];
            quoteModel.record.putSObject('SBQQ__Account__r', fullQuoteSObject.SBQQ__Account__r);
            quoteModel.record.putSObject('SBQQ__Opportunity2__r', fullQuoteSObject.SBQQ__Opportunity2__r);
            quoteModel.record.putSObject('SBQQ__Pricebook__r', fullQuoteSObject.SBQQ__Pricebook__r);
        }
        return quoteModel;
    }
}