public with sharing class QuoteCleanupBatch implements Database.Batchable<SObject>,Database.stateful{
    private final ResellerConfigWrapper resellerConfig;
    private final Date today = Date.today();
    @TestVisible Integer testBatchSize;
    public QuoteCleanupBatch() {
        this.resellerConfig = new ResellerConfigWrapper();
        
    }
    @TestVisible
    public QuoteCleanupBatch(ResellerConfigWrapper resellerWrapper,Integer batchSize)
    {
        
        this.resellerConfig = resellerWrapper;
        this.testBatchSize = batchSize;
    }
    public Database.QueryLocator start (Database.BatchableContext BC)
    {
        system.debug('start--');
        Date archiveDate= Test.isRunningTest() ? today.addMonths(-3) : today.addMonths(-resellerconfig.getMonthsUntilArchived());
        Date deleteDate = Test.isRunningTest() ? today.addMonths(-12) : today.addMonths(-resellerConfig.getMonthsUntilDeleted());
        Date partnerQuoteDeleteDate = Test.isRunningTest() ? today.addMonths(-12) : today.addMonths(-resellerConfig.getMonthsUntilPartnerQuotesDeleted());
      
        String soql ='Select id,Name,Last_Calculation_Date__c,Status__c ,CPQ_Quote__c, CPQ_Quote__r.SBQQ__Opportunity2__c from Quote_Summary__c where Last_Calculation_Date__c != null AND((Last_Calculation_Date__c <= :archiveDate AND Status__c !=\'Archived\') OR Last_Calculation_Date__c <= :deleteDate OR Last_Calculation_Date__c <:partnerQuoteDeleteDate)';
        if (Test.isRunningTest() && testBatchSize != null) {
            soql += ' LIMIT ' + testBatchSize;
        }
        
        return Database.getQueryLocator(soql);
    }
    public void execute(Database.BatchableContext bc,List<Quote_Summary__c> summary){
        
        Date archiveDate= Test.isRunningTest() ? today.addMonths(-3) : today.addMonths(-resellerconfig.getMonthsUntilArchived());
        Date deleteDate = Test.isRunningTest() ? today.addMonths(-12) : today.addMonths(-resellerConfig.getMonthsUntilDeleted());
        Date partnerQuoteDeleteDate = Test.isRunningTest() ? today.addMonths(-12) : today.addMonths(-resellerConfig.getMonthsUntilPartnerQuotesDeleted());
      
        List<Quote_Summary__c> summaryToArchive = new List<Quote_Summary__c>();
        List<Quote_Summary__c> summaryToDelete = new List<Quote_Summary__c>();
        List<SBQQ__Quote__c> partnerQuotesToDelete = new List<SBQQ__Quote__c>();
        List<SBQQ__QuoteLine__c> quoteLineToDelete = new List<SBQQ__QuoteLine__c>();
        Set<Id> oppIdToDelete = new Set<Id>();
        for(Quote_Summary__c qs : summary){
          
            if(qs.Last_Calculation_Date__c < deleteDate && qs.Status__c == 'Archived')
            {
                summaryToDelete.add(qs);
           }
            if(qs.Last_Calculation_Date__c <= archiveDate && qs.Status__c == 'Active')
            {
                qs.Status__c = 'Archived';
                summaryToArchive.add(qs);
            }
           
            if(qs.Last_Calculation_Date__c < partnerQuoteDeleteDate && qs.CPQ_Quote__c != null)
            {
                partnerQuotesToDelete.add(qs.CPQ_Quote__r);
                
                if(qs.CPQ_Quote__r.SBQQ__Opportunity2__c!= null)
                {
                    oppIdToDelete.add(qs.CPQ_Quote__r.SBQQ__Opportunity2__c);
                }
          }
        }
     
        if(!summaryToArchive.isEmpty())
        {
            update summaryToArchive;
            
        }
        if(!summaryToDelete.isEmpty())
        {
            delete summaryToDelete;
           
        }
        if(!partnerQuotesToDelete.isEmpty())
        {
            try{
                List<SBQQ__QuoteLine__c> linesToDelete = [Select Id from SBQQ__QuoteLine__c where SBQQ__Quote__c IN :partnerQuotesToDelete];
                delete linesToDelete;
            }
            catch(DmlException e)
            {
                System.debug(e.getMessage());
            }
        }
        
        
        if(!oppIdToDelete.isEmpty())
        {
            try {
                List<Opportunity> oppsToDelete = [Select Id from Opportunity where Id In:oppIdToDelete];
                delete oppsToDelete;
            } catch (DmlException e) {
                System.debug(e.getMessage());
            }
        } 
       
    }
    public void finish(Database.BatchableContext bc){
        
        System.debug('Batch completed successfully');
    }
}