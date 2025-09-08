@isTest
public class quoteTierCreationControllerTestClass {
    
    static testMethod void createRecords(){

        Country__c country = TestDataFactory.createCountry(True);
        
        cadence__c playbook=new cadence__c(Name='CNA Playbook');
        insert playbook;
        //Need to create Price Book before Opp
        Pricebook2 priceBook = TestDataFactory.createPriceBook('USD Price Book',True);

        Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Core',True);
        Contact con = TestDataFactory.createContact(acc.Id, True);
        String mainRecordTypeId = ''+Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity('Test Opp', mainRecordTypeId, acc.Id, priceBook.id, con,True);
        
        Id pricebookId = Test.getStandardPricebookId();
        
        Pricebook2 pbk1 = new Pricebook2 (Name='Test Pricebook Entry 1',Description='Test Pricebook Entry 1', 
                                          isActive=true);
    	insert pbk1;
        
        Product2 prod = new Product2(Name='Product 1',Family='Fam 1', IsActive=true);
    	insert prod;
        
        PricebookEntry pbe1 = new PricebookEntry (Product2Id=prod.id, Pricebook2ID=pricebookId,
                                                 UnitPrice=50, isActive=true);
        insert pbe1;
        
        PricebookEntry pbe = new PricebookEntry (Product2Id=prod.id, Pricebook2ID=pbk1.Id,
                                                 UnitPrice=50, isActive=true);
    	insert pbe;


        SBQQ__Quote__c quote1 = TestDataFactory.createRandomQuote(opp.Id,  'USD',  'Wire', 'Meridian Core', True);
        quote1.Approval_Status__c = 'Approved';
        update quote1;

                
        SBQQ__QuoteLine__c qtln1 = new SBQQ__QuoteLine__c();
        qtln1.SBQQ__Quote__c = quote1.Id;
        qtln1.SBQQ__PricebookEntryId__c = pbe.Id;
        qtln1.SBQQ__Product__c = prod.Id;
        qtln1.SBQQ__Quantity__c = 4;
        qtln1.SBQQ__UnitCost__c = 50;
        insert qtln1;
        
        Quote_Line_Tiers__c quoteLineTier = new Quote_Line_Tiers__c ();
        quoteLineTier.Name = 'Test Record';
        quoteLineTier.Quote_Line__c = qtln1.Id;
        quoteLineTier.Lower_Bound__c = 23.00;
        quoteLineTier.Upper_Bound__c = 50.00;
        
        List<Quote_Line_Tiers__c> quoteLineTierList = new List<Quote_Line_Tiers__c>();
        quoteLineTierList.add(quoteLineTier);
        
        
        List<SBQQ__QuoteLine__c> listQuoteLine = new List<SBQQ__QuoteLine__c>();
        
        Test.startTest();
        
        listQuoteLine = quoteTierCreationController.getQuoteLineRecords(quote1.Id);
        try{
        quoteTierCreationController.getProductName(quote1.Id);    
        }
        catch(Exception ex){}
        quoteTierCreationController.saveQuoteTier(quoteLineTierList);
        
        Test.stopTest();
        
        System.assertEquals(qtln1.Id, listQuoteLine[0].Id);
        
    }
}