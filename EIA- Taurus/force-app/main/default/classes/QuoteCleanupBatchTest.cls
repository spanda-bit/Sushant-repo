@isTest
private class QuoteCleanupBatchTest {
    private static Id qsToArchiveId;
    private static Id qsToDeleteId;
    private static Id cpqQuoteToDeleteId;
    private static Id qlToDeleteId;
    private static Id oppIdToDelete;
    private class TestResellerConfigWrapper extends ResellerConfigWrapper  {
        public override Integer getMonthsUntilArchived(){return 3;}//archive at 3 months old
        public override Integer getMonthsUntilDeleted(){return 12;}
        public override Integer getMonthsUntilPartnerQuotesDeleted(){return 12;}
    }
    @isTest
    static void testQuoteCleanupBatch()
    {
        // prepare data
        Country__c ct = new Country__c(Name='United States');
        insert ct;
        Account acc = new Account(Name = 'Test Account',Client_Legal_Entity_Name__c='Test Entity',Top_Level_Industry__c='Biotechnology', BillingCountry = 'United States',BillingCity='West Palm Beach',BillingState='Florida',BillingStreet='4026 Holt Street',BillingPostalCode='33401');
        insert acc;
        Opportunity opp = new Opportunity(Name = 'Test Opportunity', AccountId = acc.Id,Type='New Business' ,StageName = 'Prospecting', Contracting_Country__c='United States',Contracting_Currency__c='USD',CloseDate = System.today());
        insert opp;
        oppIdToDelete = opp.Id;
        Quote_Summary__c qsToArchive = new Quote_Summary__c(Name = 'Archive Test', Last_Calculation_Date__c = System.today().addMonths(-4), Status__c = 'Active');
        insert qsToArchive;
        qsToArchiveId = qsToArchive.Id;
       
        Quote_Summary__c qsToDelete = new Quote_Summary__c(Name='Delete test', Last_Calculation_Date__c = System.today().addMonths(-13),Status__c = 'Active');
        insert qsToDelete;

        qsToDeleteId = qsToDelete.Id;
        
        Pricebook2 pb2 = new Pricebook2(Name='Universal Price Book', IsActive=true,Default_Price_Book__c=true);
        insert pb2;
        Product2 pd = new Product2(IsActive=true,Name='Test Product',Family='EOR Services');
        insert pd;
        SBQQ__Quote__c cpqQuoteToDelete = new SBQQ__Quote__c(Client_Legal_Entity__c='Test Entity',SBQQ__StartDate__c= System.today().addMonths(-5),SBQQ__Primary__c = true, SBQQ__Opportunity2__c = opp.Id, Quote_Summary__c = qsToDelete.Id,Sub_Type__c='Meridian Quote',Contracting_Country__c='United States',Contracting_Currency__c='USD',SBQQ__PricebookId__c=pb2.Id);
        insert cpqQuoteToDelete;       
        qsToDelete.Status__c = 'Archived';
        qsToDelete.CPQ_Quote__c = cpqQuoteToDelete.Id;
        update qsToDelete;
        cpqQuoteToDeleteId = cpqQuoteToDelete.Id;
        SBQQ__Quote__c cpqQuoteToDelete2 = new SBQQ__Quote__c(Client_Legal_Entity__c='Test Entity',SBQQ__StartDate__c= System.today().addMonths(-13),SBQQ__Primary__c = true, SBQQ__Opportunity2__c = opp.Id, Quote_Summary__c = qsToDelete.Id,Sub_Type__c='Meridian Quote',Contracting_Country__c='United States',Contracting_Currency__c='USD',SBQQ__PricebookId__c=pb2.Id);
        insert cpqQuoteToDelete2;
        SBQQ__QuoteLine__c qlToDelete = new SBQQ__QuoteLine__c(SBQQ__Quote__c = cpqQuoteToDelete.Id,SBQQ__Product__c=pd.Id,ProductPriceModel__c='Meridian Prime',Base__c=10,Variable__c=0);
        insert qlToDelete;
        qlToDeleteId = qlToDelete.Id;
    	//prepare data end
    	//test logics
        Test.startTest();
        QuoteCleanupBatch quoteCleanupBatch = new QuoteCleanupBatch(new TestResellerConfigWrapper(),3);
        Database.executeBatch(quoteCleanupBatch);
        Test.stopTest();
        Quote_Summary__c qsresult = [SELECT Id, Status__c FROM Quote_Summary__c WHERE Id =: qsToArchive.Id];// Id=: qsToArchiveId
		System.assertEquals('Archived', qsresult.Status__c);
        
        Integer qsDeleteCount =[Select count() FROM Quote_Summary__c where Id =: qsToDelete.Id];//Id=: qsToDeleteId
        
        System.assertEquals(0, qsDeleteCount);
        Integer cpqQuoteDeleteCount = [Select count() FROM SBQQ__Quote__c where Id =: cpqQuoteToDelete.Id];//Id=: cpqQuoteToDeleteId
        System.assertEquals(0, cpqQuoteDeleteCount);
        
        Integer qlDeleteCount = [Select count() FROM SBQQ__QuoteLine__c where Id =: qlToDelete.Id];//Id=: qlToDeleteId
        System.assertEquals(0, qlDeleteCount);
        
        Integer oppDeleteCount = [Select count() FROM Opportunity where Id =: opp.Id];//Id=: oppIdToDelete
        System.assertEquals(0, oppDeleteCount);
        //test logics end
    }
}