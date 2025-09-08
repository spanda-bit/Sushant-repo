public class PQT_CPQLineCreation_Queueable implements Queueable {
    private Id quoteId;
    private Id quoteSummaryId;
    private Map<String, PQT_DataWrappers.OptionPropertiesWrapper> pqtMap;
    private Id eorServiceId;
    private Id profId;
    private Id profOptionId;

    public PQT_CPQLineCreation_Queueable(Id qId, Id qsId, Map<String, PQT_DataWrappers.OptionPropertiesWrapper> amap, Id eorId, Id pId, Id pOptId) {
        this.quoteId = qId;
        this.quoteSummaryId = qsId;
        this.pqtMap = amap;
        this.eorServiceId = eorId;
        this.profId = pId;
        this.profOptionId = pOptId;
    }

    public void execute(QueueableContext context) {
        QuoteReader qReader = new QuoteReader();
        QuoteModel quoteModel = qReader.read(this.quoteId);
        
        quoteModel = enrichQuoteModel(quoteModel);
        
        PQT_CPQBundleService bundleService = new PQT_CPQBundleService();
        List<ProductModel> preparedProducts = bundleService.createQuoteLines(
            quoteModel, this.pqtMap, this.eorServiceId, this.profId, this.profOptionId
        );

        if (preparedProducts != null && !preparedProducts.isEmpty()) {
            AddProductsContext ctx = new AddProductsContext(quoteModel, preparedProducts);
            String payloadJSON = JSON.serialize(ctx);
            String resultJSON = SBQQ.ServiceRouter.load('SBQQ.QuoteAPI.QuoteProductAdder', null, payloadJSON);

            if (String.isNotBlank(resultJSON)) {
                SBQQ.ServiceRouter.save('SBQQ.QuoteAPI.QuoteSaver', resultJSON);
            }
        }
    }

    private static QuoteModel enrichQuoteModel(QuoteModel quoteModel) {
        if (quoteModel == null || quoteModel.record == null || quoteModel.record.Id == null) {
            return quoteModel;
        }
        Id quoteId = quoteModel.record.Id;
        List<SBQQ__Quote__c> fullQuoteList = [
            SELECT Id, SBQQ__Account__r.Id, SBQQ__Account__r.Name, 
                   SBQQ__Opportunity2__r.Id, SBQQ__Opportunity2__r.Name, 
                   SBQQ__Pricebook__r.Id, SBQQ__Pricebook__r.Name 
            FROM SBQQ__Quote__c 
            WHERE Id = :quoteId LIMIT 1
        ];
        if (!fullQuoteList.isEmpty()) {
            SBQQ__Quote__c fullQuoteSObject = fullQuoteList[0];
            quoteModel.record.putSObject('SBQQ__Account__r', fullQuoteSObject.SBQQ__Account__r);
            quoteModel.record.putSObject('SBQQ__Opportunity2__r', fullQuoteSObject.SBQQ__Opportunity2__r);
            quoteModel.record.putSObject('SBQQ__Pricebook__r', fullQuoteSObject.SBQQ__Pricebook__r);
        }
        return quoteModel;
    }

    private class AddProductsContext {
        private QuoteModel quote;
        private List<ProductModel> products;
        private AddProductsContext(QuoteModel quote, List<ProductModel> products) {
            this.quote = quote;
            this.products = products;
        }
    }

}