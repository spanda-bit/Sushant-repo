public class PQT_BatchProductAdder implements Database.Batchable<ProductModel>, Database.Stateful, Database.AllowsCallouts{
    QuoteModel quote;
    List<ProductModel> products;
    Integer groupKey;
    Id quoteId;

    public PQT_BatchProductAdder(QuoteModel q, List<ProductModel> prds, Integer gk, Id qId){
        quote = q;
        products = prds;
        groupKey = gk;
        quoteId = qId;
    }

    public Iterable<ProductModel> start(Database.BatchableContext bc){
        return products;
    }

    public void execute(Database.BatchableContext bc, List<ProductModel> productsChunk) {
        if (this.quote != null && this.quote.record != null) {
            List<SBQQ__Quote__c> fullQuoteList = [
                SELECT 
                    Id, 
                    SBQQ__Account__r.Id, SBQQ__Account__r.Name, 
                    SBQQ__Opportunity2__r.Id, SBQQ__Opportunity2__r.Name, 
                    SBQQ__Pricebook__r.Id, SBQQ__Pricebook__r.Name
                FROM SBQQ__Quote__c 
                WHERE Id = :this.quote.record.Id 
                LIMIT 1
            ];

            if (!fullQuoteList.isEmpty()) {
                SBQQ__Quote__c fullQuoteSObject = fullQuoteList[0];
                
                // ===================================================================
                // CORRECCIÓN: Se añaden comprobaciones de nulos antes de inyectar.
                // ===================================================================
                if (fullQuoteSObject.SBQQ__Account__r != null) {
                    this.quote.record.putSObject('SBQQ__Account__r', fullQuoteSObject.SBQQ__Account__r);
                }
                if (fullQuoteSObject.SBQQ__Opportunity2__r != null) {
                    this.quote.record.putSObject('SBQQ__Opportunity2__r', fullQuoteSObject.SBQQ__Opportunity2__r);
                }
                if (fullQuoteSObject.SBQQ__Pricebook__r != null) {
                    this.quote.record.putSObject('SBQQ__Pricebook__r', fullQuoteSObject.SBQQ__Pricebook__r);
                }
            }
        }
    
        AddProductsContext ctx = new AddProductsContext(this.quote, productsChunk, this.groupKey);
        
        String resultJSON = SBQQ.ServiceRouter.load('SBQQ.QuoteAPI.QuoteProductAdder', null, JSON.serialize(ctx));
        this.quote = (QuoteModel) JSON.deserialize(resultJSON, QuoteModel.class);
    }

    public void finish(Database.BatchableContext bc){
        QuoteSaver saver = new QuoteSaver();
        QuoteModel savedQuote = saver.save(quote);
        AsyncApexJob apexJob = [SELECT Id ,Status,CompletedDate,ExtendedStatus, 
                                NumberOfErrors,JobItemsProcessed,TotalJobItems,CreatedBy.Email 
                                FROM AsyncApexJob 
                                WHERE Id = :bc.getJobId()];

        //if the job is completed
        if(apexJob.Status == 'Completed'){
            SBQQ__Quote__c quoteRecord = [SELECT Id, Trigger_Calculate__c, Calculation_In_Progress__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
            //to trigger calculation on Quote
            quoteRecord.Trigger_Calculate__c = !quoteRecord.Trigger_Calculate__c;
            quoteRecord.Calculation_In_Progress__c = false;
            update quoteRecord;
            CPQBundleCreationEvent__e bundleCreationSuccessEvent = new CPQBundleCreationEvent__e(Message__c = 'Lines have been created...Calculation In Progress', 
                                                                   Source__c='BatchProductAdder', Status__c = 'Completed');
            EventBus.publish(bundleCreationSuccessEvent);
        }
        //if the job is failed or aborted
        else if(apexJob.Status == 'Failed' || apexJob.Status == 'Aborted'){
            SBQQ__Quote__c quoteRecord = [SELECT Id, Calculation_In_Progress__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
            //to trigger calculation on Quote
            quoteRecord.Calculation_In_Progress__c = false;
            update quoteRecord;
            CPQBundleCreationEvent__e bundleCreationFailedEvent = new CPQBundleCreationEvent__e(Message__c = apexJob.ExtendedStatus,
                                                                  Status__c = 'Failed', Source__c = 'BatchProductAdder');
            EventBus.publish(bundleCreationFailedEvent);
        }
    }
    
    private class AddProductsContext {
        private QuoteModel quote;
        private List<ProductModel> products;
        private Integer groupKey;
        private final Boolean ignoreCalculate = true;
    
        private AddProductsContext(QuoteModel quote, List<ProductModel> products, Integer groupKey) {
            this.quote = quote;
            this.products = products;
            this.groupKey = groupKey;
        }
    }
}