public class BatchProductAdder implements Database.Batchable<ProductModel>, Database.Stateful, Database.AllowsCallouts{
    String quoteJSON = '';
    QuoteModel quoteWithProducts;
    QuoteModel quote;
    List<ProductModel> products;
    Integer groupKey;
    Id quoteId;

    public BatchProductAdder(QuoteModel q, List<ProductModel> prds, Integer gk, Id qId){
        quote = q;
        products = prds;
        groupKey = gk;
        quoteId = qId;
    }
    public Iterable<ProductModel> start(Database.BatchableContext bc){
        return products;
    }
    public void execute(Database.BatchableContext bc, List<ProductModel> products){
        AddProductsContext ctx = new AddProductsContext(quote, products, groupKey);
        quoteJSON += SBQQ.ServiceRouter.load('SBQQ.QuoteAPI.QuoteProductAdder', null, JSON.serialize(ctx));
    }
    public void finish(Database.BatchableContext bc){
		quoteWithProducts = (QuoteModel) JSON.deserialize(quoteJSON, QuoteModel.class);
        QuoteSaver saver = new QuoteSaver();
       	QuoteModel savedQuote = saver.save(quoteWithProducts);
        AsyncApexJob apexJob = [SELECT Id ,Status,CompletedDate,ExtendedStatus, 
                                NumberOfErrors,JobItemsProcessed,TotalJobItems,CreatedBy.Email 
                                FROM AsyncApexJob 
                                WHERE Id = :bc.getJobId()];

        //if the job is completed
        if(apexJob.Status == 'Completed'){
            SBQQ__Quote__c quoteRecord = [SELECT Id, Trigger_Calculate__c, Calculation_In_Progress__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
            quoteRecord.Trigger_Calculate__c = !quoteRecord.Trigger_Calculate__c;
            quoteRecord.Calculation_In_Progress__c = false;
            update quoteRecord;
                
            List<Quote_Summary__c> summaryList = [SELECT Id FROM Quote_Summary__c WHERE CPQ_Quote__c = :quoteId LIMIT 1];
            if(!summaryList.isEmpty()){
                Quote_Summary__c quoteSummary = summaryList[0];
                    
                PQT_CPQBundleService.updateQuoteSummaryResults(quoteSummary.Id, quoteId);
                    
                SBQQ__Quote__c finalQuote = [SELECT SBQQ__NetAmount__c FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
                    
                Quote_Calculation_Complete__e calcEvent = new Quote_Calculation_Complete__e(
                    Success__c = true,
                    Quote_Summary_Id__c = quoteSummary.Id,
                    CPQ_Quote_Id__c = quoteId,
                    Total_Amount__c = finalQuote.SBQQ__NetAmount__c,
                    User_Id__c = UserInfo.getUserId()  // CHANGE THIS - use current user
                );
                    
                Database.SaveResult sr = EventBus.publish(calcEvent);
                System.debug('>>> EVENT PUBLISHED: ' + sr.isSuccess());
                System.debug('>>> Event User ID: ' + UserInfo.getUserId());
                System.debug('>>> Event Quote Summary ID: ' + quoteSummary.Id);
                    
                if(!sr.isSuccess()) {
                    System.debug('>>> EVENT PUBLISH FAILED: ' + sr.getErrors());
                }
            }

        CPQBundleCreationEvent__e bundleEvent = new CPQBundleCreationEvent__e(
            Message__c = 'Lines have been created...Calculation In Progress', 
            Source__c = 'BatchProductAdder', 
            Status__c = 'Completed'
        );
        EventBus.publish(bundleEvent);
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
        private ProductModel[] products;
        private Integer groupKey;
        private final Boolean ignoreCalculate = true; //Must be hardcoded to true
    
        private AddProductsContext(QuoteModel quote, ProductModel[] products, Integer groupKey) {
            this.quote = quote;
            this.products = products;
            this.groupKey = groupKey;
        }
    }
}